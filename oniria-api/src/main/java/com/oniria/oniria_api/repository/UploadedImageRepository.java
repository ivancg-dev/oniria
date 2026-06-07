package com.oniria.oniria_api.repository;

import com.oniria.oniria_api.model.UploadedImage;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

/**
 * Acceso a metadatos de imagenes subidas por usuario.
 */
public interface UploadedImageRepository extends JpaRepository<UploadedImage, String> {

    Optional<UploadedImage> findByIdAndUserId(String id, Long userId);
}
