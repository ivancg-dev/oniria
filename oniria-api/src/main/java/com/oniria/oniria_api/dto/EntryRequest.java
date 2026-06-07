package com.oniria.oniria_api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

/**
 * Cuerpo de peticion para crear o actualizar entradas.
 */
@Getter
@Setter
public class EntryRequest {

    @NotBlank
    @Size(max = 255)
    private String title;

    @NotBlank
    @Size(max = 100_000)
    private String text;

    @Size(max = 500)
    private String imageUrl;

    @Size(max = 500)
    private String songUrl;

    @NotNull
    private Long genreId;

    @Size(max = 20)
    private List<@NotBlank @Size(max = 50) String> tags;
}
