package com.oniria.oniria_api.repository;

import com.oniria.oniria_api.model.AuthToken;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.Optional;

/**
 * Acceso a tokens de sesion guardados por hash.
 */
public interface AuthTokenRepository extends JpaRepository<AuthToken, Long> {

    /**
     * Busca un token no expirado y trae el usuario en la misma consulta.
     */
    @Query("""
            SELECT t FROM AuthToken t
            JOIN FETCH t.user
            WHERE t.tokenHash = :tokenHash
            AND t.expiresAt > :now
            """)
    Optional<AuthToken> findValidToken(
            @Param("tokenHash") String tokenHash,
            @Param("now") LocalDateTime now
    );

    /**
     * Revoca una sesion eliminando el hash del token.
     */
    void deleteByTokenHash(String tokenHash);

    /**
     * Limpia tokens caducados durante la emision de nuevos tokens.
     */
    void deleteByExpiresAtBefore(LocalDateTime now);
}
