package com.oniria.oniria_api.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.Map;

/**
 * Metricas agregadas de escritura para paneles y graficas del front.
 */
@Getter
@Builder
public class StatisticsResponse {

    private long totalEntries;

    private long totalWords;

    private long poetryEntries;

    private long taleEntries;

    private long thoughtEntries;

    private long favoriteEntries;

    private Map<String, Long> entriesByGenre;

    private int currentStreakDays;

    private int maxStreakDays;

    private String mostActiveWeekday;

    private long wordsThisWeek;

    private long wordsThisMonth;

    private double averageWordsPerWeek;

    private double averageWordsPerMonth;

    private String mostUsedGenreInPeriod;
}
