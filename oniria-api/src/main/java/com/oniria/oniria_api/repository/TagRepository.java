package com.oniria.oniria_api.repository;

import com.oniria.oniria_api.model.Tag;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

/**
 * Acceso a etiquetas siempre acotadas por usuario propietario.
 */
public interface TagRepository extends JpaRepository<Tag, Long> {

    List<Tag> findByUserId(Long userId);

    boolean existsByNameAndUserId(String name, Long userId);

    Optional<Tag> findByNameAndUserId(String name, Long userId);
}
