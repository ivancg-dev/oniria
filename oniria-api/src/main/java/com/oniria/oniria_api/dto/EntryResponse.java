package com.oniria.oniria_api.dto;

import java.time.LocalDateTime;
import java.util.List;

public record EntryResponse(
        Long id,
        String title,
        String text,
        String imageUrl,
        String songUrl,
        Boolean isFavorite,
        Integer wordCount,
        LocalDateTime createdAt,
        LocalDateTime updatedAt,
        GenreResponse genre,
        List<TagResponse> tags
) {
}
