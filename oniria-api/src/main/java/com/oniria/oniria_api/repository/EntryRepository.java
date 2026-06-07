package com.oniria.oniria_api.repository;

import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Acceso a entradas del diario y consultas de busqueda/filtro por usuario.
 */
public interface EntryRepository extends JpaRepository<Entry, Long> {

    List<Entry> findByUser(User user);

    List<Entry> findByUserId(Long userId);

    List<Entry> findByTitleContainingIgnoreCase(String title);

    List<Entry> findByUserIdOrderByCreatedAtDesc(Long userId);

    Page<Entry> findByUserId(Long userId, Pageable pageable);

    Optional<Entry> findByIdAndUserId(Long id, Long userId);

    boolean existsByUserIdAndImageUrl(Long userId, String imageUrl);

    List<Entry> findByUserIdAndTitleContainingIgnoreCaseOrTextContainingIgnoreCase(
            Long userId,
            String title,
            String text
    );

    long countByUserId(Long userId);

    long countByUserIdAndGenreName(Long userId, String genreName);

    long countByUserIdAndIsFavoriteTrue(Long userId);

    /**
     * Busca entradas del usuario por titulo o contenido.
     */
    @Query("""
        SELECT e FROM Entry e
        WHERE e.user.id = :userId
        AND (
            LOWER(e.title) LIKE LOWER(CONCAT('%', :query, '%'))
            OR LOWER(e.text) LIKE LOWER(CONCAT('%', :query, '%'))
        )
        ORDER BY e.createdAt DESC
        """)
    List<Entry> searchByText(
            @Param("userId") Long userId,
            @Param("query") String query
    );

    /**
     * Busca entradas del usuario asociadas a etiquetas coincidentes.
     */
    @Query("""
        SELECT DISTINCT e FROM Entry e
        JOIN e.tags t
        WHERE e.user.id = :userId
        AND LOWER(t.name) LIKE LOWER(CONCAT('%', :tag, '%'))
        ORDER BY e.createdAt DESC
        """)
    List<Entry> searchByTag(
            @Param("userId") Long userId,
            @Param("tag") String tag
    );

    /**
     * Consulta paginada con todos los filtros usados por el front.
     */
    @Query("""
        SELECT DISTINCT e FROM Entry e
        LEFT JOIN e.tags t
        WHERE e.user.id = :userId
        AND (
            :query IS NULL
            OR LOWER(e.title) LIKE LOWER(CONCAT('%', :query, '%'))
            OR LOWER(e.text) LIKE LOWER(CONCAT('%', :query, '%'))
        )
        AND (
            :title IS NULL
            OR LOWER(e.title) LIKE LOWER(CONCAT('%', :title, '%'))
        )
        AND (
            :text IS NULL
            OR LOWER(e.text) LIKE LOWER(CONCAT('%', :text, '%'))
        )
        AND (
            :tag IS NULL
            OR LOWER(t.name) LIKE LOWER(CONCAT('%', :tag, '%'))
        )
        AND (
            :genre IS NULL
            OR e.genre.name = :genre
        )
        AND (
            :favorite IS NULL
            OR e.isFavorite = :favorite
        )
        AND (
            :dateFrom IS NULL
            OR e.createdAt >= :dateFrom
        )
        AND (
            :dateTo IS NULL
            OR e.createdAt < :dateTo
        )
        """)
    Page<Entry> findFiltered(
            @Param("userId") Long userId,
            @Param("query") String query,
            @Param("title") String title,
            @Param("text") String text,
            @Param("tag") String tag,
            @Param("genre") String genre,
            @Param("favorite") Boolean favorite,
            @Param("dateFrom") LocalDateTime dateFrom,
            @Param("dateTo") LocalDateTime dateTo,
            Pageable pageable
    );

    /**
     * Devuelve entradas de un usuario dentro de un rango temporal cerrado-abierto.
     */
    @Query("""
        SELECT e FROM Entry e
        WHERE e.user.id = :userId
        AND e.createdAt >= :dateFrom
        AND e.createdAt < :dateTo
        ORDER BY e.createdAt DESC
        """)
    List<Entry> findByUserIdBetweenDates(
            @Param("userId") Long userId,
            @Param("dateFrom") LocalDateTime dateFrom,
            @Param("dateTo") LocalDateTime dateTo
    );
}
