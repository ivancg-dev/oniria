package com.oniria.oniria_api.dto;

import java.time.LocalDateTime;

/**
 * Datos publicos del usuario expuestos al front.
 */
public record UserResponse(
        Long id,
        String name,
        String email,
        LocalDateTime createdAt
) {
}
