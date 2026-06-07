package com.oniria.oniria_api.controller;

import com.oniria.oniria_api.dto.ApiMapper;
import com.oniria.oniria_api.dto.GenreResponse;
import com.oniria.oniria_api.model.Genre;
import com.oniria.oniria_api.repository.GenreRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * Expone los generos disponibles para clasificar entradas.
 */
@RestController
@RequiredArgsConstructor
@RequestMapping("/api/genres")
public class GenreController {

    private final GenreRepository genreRepository;
    private final ApiMapper apiMapper;

    /**
     * Devuelve todos los generos semilla en formato publico.
     */
    @GetMapping
    public List<GenreResponse> getAllGenres() {
        return genreRepository.findAll()
                .stream()
                .map(apiMapper::toGenreResponse)
                .toList();
    }
}
