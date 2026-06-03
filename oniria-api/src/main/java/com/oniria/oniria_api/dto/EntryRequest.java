package com.oniria.oniria_api.dto;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class EntryRequest {

    private String title;

    private String text;

    private String imageUrl;

    private String songUrl;

    private Long userId;

    private Long genreId;

    private List<String> tags;
}