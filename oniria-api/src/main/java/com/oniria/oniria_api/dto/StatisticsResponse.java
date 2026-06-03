package com.oniria.oniria_api.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class StatisticsResponse {

    private long totalEntries;

    private long totalWords;

    private long poetryEntries;

    private long taleEntries;

    private long thoughtEntries;

    private long favoriteEntries;
}