package com.oniria.oniria_api.security;

import com.oniria.oniria_api.model.AuthToken;
import com.oniria.oniria_api.model.User;
import com.oniria.oniria_api.repository.AuthTokenRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Optional;

/**
 * Emite, busca y revoca tokens opacos de sesion.
 *
 * Solo se almacena el hash SHA-256 del token para reducir impacto si la base
 * de datos queda expuesta.
 */
@Service
@RequiredArgsConstructor
public class AuthTokenService {

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private final AuthTokenRepository authTokenRepository;

    @Value("${app.auth.token-ttl-days:30}")
    private long tokenTtlDays;

    /**
     * Crea un token aleatorio, guarda su hash y devuelve el valor en claro.
     */
    @Transactional
    public String issueToken(User user) {
        authTokenRepository.deleteByExpiresAtBefore(LocalDateTime.now());

        byte[] tokenBytes = new byte[32];
        SECURE_RANDOM.nextBytes(tokenBytes);
        String rawToken = Base64.getUrlEncoder().withoutPadding().encodeToString(tokenBytes);

        authTokenRepository.save(
                AuthToken.builder()
                        .tokenHash(hashToken(rawToken))
                        .user(user)
                        .expiresAt(LocalDateTime.now().plusDays(tokenTtlDays))
                        .build()
        );

        return rawToken;
    }

    /**
     * Resuelve un token valido en el principal usado por Spring Security.
     */
    @Transactional(readOnly = true)
    public Optional<AuthenticatedUser> findAuthenticatedUser(String rawToken) {
        return authTokenRepository.findValidToken(hashToken(rawToken), LocalDateTime.now())
                .map(token -> new AuthenticatedUser(
                        token.getUser().getId(),
                        token.getUser().getEmail()
                ));
    }

    /**
     * Elimina el token indicado para cerrar la sesion.
     */
    @Transactional
    public void revokeToken(String rawToken) {
        authTokenRepository.deleteByTokenHash(hashToken(rawToken));
    }

    private String hashToken(String rawToken) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(rawToken.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("SHA-256 is not available", exception);
        }
    }
}
