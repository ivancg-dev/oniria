package com.oniria.oniria_api.controller;

import com.oniria.oniria_api.dto.*;
import com.oniria.oniria_api.model.User;
import com.oniria.oniria_api.repository.UserRepository;
import com.oniria.oniria_api.security.AuthTokenFilter;
import com.oniria.oniria_api.security.AuthTokenService;
import com.oniria.oniria_api.security.AuthenticatedUser;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Locale;

/**
 * Endpoints de autenticacion: registro, login, perfil actual y logout.
 */
@RestController
@RequiredArgsConstructor
@RequestMapping("/api/auth")
public class AuthController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthTokenService authTokenService;
    private final ApiMapper apiMapper;

    /**
     * Crea un usuario nuevo si el correo normalizado no existe.
     */
    @PostMapping("/register")
    public ResponseEntity<?> register(@Valid @RequestBody RegisterRequest request) {
        String email = normalizeEmail(request.getEmail());

        if (userRepository.existsByEmailIgnoreCase(email)) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(new ApiError("Email already exists"));
        }

        User user = User.builder()
                .name(request.getName().trim())
                .email(email)
                .password(passwordEncoder.encode(request.getPassword()))
                .build();

        User savedUser = userRepository.save(user);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(apiMapper.toUserResponse(savedUser));
    }

    /**
     * Valida credenciales y emite un token opaco de sesion.
     */
    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequest request) {
        User user = userRepository.findByEmailIgnoreCase(normalizeEmail(request.getEmail()))
                .orElse(null);

        if (user == null || !passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(new ApiError("Invalid credentials"));
        }

        String token = authTokenService.issueToken(user);

        return ResponseEntity.ok(
                new AuthResponse(token, apiMapper.toUserResponse(user))
        );
    }

    /**
     * Devuelve el usuario autenticado segun el token de la peticion.
     */
    @GetMapping("/me")
    public ResponseEntity<?> me(@AuthenticationPrincipal AuthenticatedUser authenticatedUser) {
        return userRepository.findById(authenticatedUser.id())
                .map(apiMapper::toUserResponse)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    /**
     * Revoca el token recibido y deja de aceptarlo en peticiones futuras.
     */
    @PostMapping("/logout")
    public ResponseEntity<Void> logout(
            @RequestHeader(HttpHeaders.AUTHORIZATION) String authorizationHeader
    ) {
        String rawToken = AuthTokenFilter.extractBearerToken(authorizationHeader);

        if (rawToken != null) {
            authTokenService.revokeToken(rawToken);
        }

        return ResponseEntity.noContent().build();
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }
}
