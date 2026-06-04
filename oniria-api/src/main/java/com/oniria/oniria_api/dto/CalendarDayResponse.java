package com.oniria.oniria_api.dto;

import java.time.LocalDate;

public record CalendarDayResponse(
        LocalDate date,
        long count
) {
}
