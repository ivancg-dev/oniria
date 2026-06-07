package com.oniria.oniria_api.dto;

import java.time.LocalDate;

/**
 * Recuento de entradas escritas en un dia del calendario.
 */
public record CalendarDayResponse(
        LocalDate date,
        long count
) {
}
