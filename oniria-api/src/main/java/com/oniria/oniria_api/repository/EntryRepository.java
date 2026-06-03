package com.oniria.oniria_api.repository;

import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface EntryRepository extends JpaRepository<Entry, Long> {

    List<Entry> findByUser(User user);

    List<Entry> findByUserId(Long userId);

    List<Entry> findByTitleContainingIgnoreCase(String title);

    List<Entry> findByUserIdOrderByCreatedAtDesc(Long userId);

    List<Entry> findByUserIdAndTitleContainingIgnoreCaseOrTextContainingIgnoreCase(
            Long userId,
            String title,
            String text
    );

    long countByUserId(Long userId);

    long countByUserIdAndGenreName(Long userId, String genreName);

    long countByUserIdAndIsFavoriteTrue(Long userId);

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
}