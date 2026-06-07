package com.oniria.oniria_api.dto;

import java.util.List;

/**
 * Contenedor generico para respuestas paginadas.
 */
public record PagedResponse<T>(
        List<T> content,
        int page,
        int size,
        long totalElements,
        int totalPages,
        boolean last
) {
}
