package com.oniria.oniria_api.config;

import com.oniria.oniria_api.model.Genre;
import com.oniria.oniria_api.repository.GenreRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class DataInitializer implements CommandLineRunner {

    private final GenreRepository genreRepository;

    @Override
    public void run(String... args) {
        createGenreIfNotExists("Poetry");
        createGenreIfNotExists("Tale");
        createGenreIfNotExists("Thought");
    }

    private void createGenreIfNotExists(String name) {
        if (genreRepository.findByName(name).isEmpty()) {
            Genre genre = Genre.builder()
                    .name(name)
                    .build();

            genreRepository.save(genre);
        }
    }
}