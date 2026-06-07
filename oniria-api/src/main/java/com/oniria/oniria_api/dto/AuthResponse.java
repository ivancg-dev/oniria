package com.oniria.oniria_api.dto;

/**
 * Resultado de login con token opaco y datos publicos del usuario.
 */
public record AuthResponse(
        String token,
        UserResponse user
) {

    /**
     * Evita imprimir el token real en logs accidentales.
     */
    @Override
    public String toString() {
        return "AuthResponse[token=<redacted>, user=" + user + "]";
    }
}
