package com.oniria.oniria_api.repository;

import com.oniria.oniria_api.model.Genre;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

/**
 * Acceso a generos literarios semilla.
 */
public interface GenreRepository extends JpaRepository<Genre, Long> {

    Optional<Genre> findByName(String name);
}
