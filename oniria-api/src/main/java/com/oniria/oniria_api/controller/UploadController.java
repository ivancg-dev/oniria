package com.oniria.oniria_api.controller;

import com.oniria.oniria_api.dto.ApiError;
import com.oniria.oniria_api.dto.UploadResponse;
import com.oniria.oniria_api.model.UploadedImage;
import com.oniria.oniria_api.model.User;
import com.oniria.oniria_api.repository.EntryRepository;
import com.oniria.oniria_api.repository.UploadedImageRepository;
import com.oniria.oniria_api.repository.UserRepository;
import com.oniria.oniria_api.security.AuthenticatedUser;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Iterator;
import java.util.Locale;
import java.util.UUID;

/**
 * Gestiona imagenes subidas por el usuario y protege su lectura por sesion.
 */
@RestController
@RequiredArgsConstructor
public class UploadController {

    private static final long MAX_IMAGE_PIXELS = 25_000_000L;

    private final UserRepository userRepository;
    private final UploadedImageRepository uploadedImageRepository;
    private final EntryRepository entryRepository;

    @Value("${app.upload.dir}")
    private String uploadDir;

    @Value("${app.legacy-upload.dir:uploads}")
    private String legacyUploadDir;

    /**
     * Valida y guarda una imagen JPEG/PNG asociada al usuario autenticado.
     */
    @PostMapping("/api/images")
    public ResponseEntity<?> uploadImage(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @RequestParam("file") MultipartFile file
    ) throws IOException {
        if (file.isEmpty()) {
            return ResponseEntity.badRequest().body(new ApiError("Image file is empty"));
        }

        byte[] bytes = file.getBytes();
        ImageMetadata metadata = readImageMetadata(bytes);

        if (metadata == null) {
            return ResponseEntity.badRequest().body(new ApiError("Only valid JPEG and PNG images are allowed"));
        }

        if ((long) metadata.width() * metadata.height() > MAX_IMAGE_PIXELS) {
            return ResponseEntity.badRequest().body(new ApiError("Image dimensions are too large"));
        }

        User user = userRepository.findById(authenticatedUser.id()).orElse(null);

        if (user == null) {
            return ResponseEntity.status(401).body(new ApiError("Authenticated user not found"));
        }

        String imageId = UUID.randomUUID().toString();
        String fileName = imageId + metadata.extension();
        Path uploadPath = Path.of(uploadDir).toAbsolutePath().normalize();
        Files.createDirectories(uploadPath);
        Files.write(uploadPath.resolve(fileName), bytes);

        uploadedImageRepository.save(
                UploadedImage.builder()
                        .id(imageId)
                        .fileName(fileName)
                        .contentType(metadata.contentType())
                        .user(user)
                        .build()
        );

        return ResponseEntity.ok(new UploadResponse("/api/images/" + imageId));
    }

    /**
     * Sirve una imagen moderna solo si pertenece al usuario autenticado.
     */
    @GetMapping("/api/images/{imageId}")
    public ResponseEntity<Resource> getImage(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable String imageId
    ) {
        return uploadedImageRepository.findByIdAndUserId(imageId, authenticatedUser.id())
                .map(image -> buildImageResponse(
                        Path.of(uploadDir).toAbsolutePath().normalize().resolve(image.getFileName()),
                        image.getContentType()
                ))
                .orElse(ResponseEntity.notFound().build());
    }

    /**
     * Borra una imagen si no esta referenciada por ninguna entrada.
     */
    @DeleteMapping("/api/images/{imageId}")
    public ResponseEntity<Void> deleteImage(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable String imageId
    ) {
        UploadedImage image = uploadedImageRepository
                .findByIdAndUserId(imageId, authenticatedUser.id())
                .orElse(null);

        if (image == null) {
            return ResponseEntity.notFound().build();
        }

        String imageUrl = "/api/images/" + imageId;
        if (entryRepository.existsByUserIdAndImageUrl(authenticatedUser.id(), imageUrl)) {
            return ResponseEntity.status(409).build();
        }

        Path filePath = Path.of(uploadDir)
                .toAbsolutePath()
                .normalize()
                .resolve(image.getFileName());

        try {
            Files.deleteIfExists(filePath);
        } catch (IOException exception) {
            return ResponseEntity.internalServerError().build();
        }

        uploadedImageRepository.delete(image);
        return ResponseEntity.noContent().build();
    }

    /**
     * Sirve imagenes antiguas guardadas bajo `/uploads` con comprobacion de uso.
     */
    @GetMapping("/uploads/{fileName:.+}")
    public ResponseEntity<Resource> getLegacyImage(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable String fileName
    ) {
        String imageUrl = "/uploads/" + fileName;

        if (!entryRepository.existsByUserIdAndImageUrl(authenticatedUser.id(), imageUrl)) {
            return ResponseEntity.notFound().build();
        }

        Path basePath = Path.of(legacyUploadDir).toAbsolutePath().normalize();
        Path filePath = basePath.resolve(fileName).normalize();

        if (!filePath.startsWith(basePath)) {
            return ResponseEntity.notFound().build();
        }

        String contentType;
        try {
            contentType = Files.probeContentType(filePath);
        } catch (IOException exception) {
            return ResponseEntity.notFound().build();
        }

        return buildImageResponse(filePath, contentType);
    }

    private ResponseEntity<Resource> buildImageResponse(Path filePath, String contentType) {
        if (!Files.isRegularFile(filePath)) {
            return ResponseEntity.notFound().build();
        }

        MediaType mediaType;
        try {
            mediaType = MediaType.parseMediaType(
                    contentType == null ? MediaType.APPLICATION_OCTET_STREAM_VALUE : contentType
            );
        } catch (IllegalArgumentException exception) {
            mediaType = MediaType.APPLICATION_OCTET_STREAM;
        }

        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .contentType(mediaType)
                .body(new FileSystemResource(filePath));
    }

    private ImageMetadata readImageMetadata(byte[] bytes) throws IOException {
        try (ImageInputStream input = ImageIO.createImageInputStream(new ByteArrayInputStream(bytes))) {
            if (input == null) {
                return null;
            }

            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);

            if (!readers.hasNext()) {
                return null;
            }

            ImageReader reader = readers.next();

            try {
                reader.setInput(input, true, true);
                String format = reader.getFormatName().toLowerCase(Locale.ROOT);

                return switch (format) {
                    case "jpeg", "jpg" -> new ImageMetadata(
                            reader.getWidth(0),
                            reader.getHeight(0),
                            ".jpg",
                            MediaType.IMAGE_JPEG_VALUE
                    );
                    case "png" -> new ImageMetadata(
                            reader.getWidth(0),
                            reader.getHeight(0),
                            ".png",
                            MediaType.IMAGE_PNG_VALUE
                    );
                    default -> null;
                };
            } finally {
                reader.dispose();
            }
        }
    }

    private record ImageMetadata(int width, int height, String extension, String contentType) {
    }
}
