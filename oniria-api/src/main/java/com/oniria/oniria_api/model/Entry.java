package com.oniria.oniria_api.model;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Entrada del diario perteneciente a un usuario y clasificada por genero/tags.
 */
@Entity
@Table(name = "entries")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Entry {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    @Column(columnDefinition = "TEXT", nullable = false)
    private String text;

    private String imageUrl;

    private String songUrl;

    private Boolean isFavorite;

    private Integer wordCount;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    @ManyToOne
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne
    @JoinColumn(name = "genre_id")
    private Genre genre;

    @ManyToMany
    @JoinTable(
            name = "entry_tags",
            joinColumns = @JoinColumn(name = "entry_id"),
            inverseJoinColumns = @JoinColumn(name = "tag_id")
    )
    private List<Tag> tags = new ArrayList<>();

    /**
     * Inicializa fechas, favorito y contador de palabras al crear la entrada.
     */
    @PrePersist
    public void prePersist() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
        isFavorite = false;
        wordCount = text == null ? 0 : text.trim().split("\\s+").length;
    }

    /**
     * Actualiza fecha y contador de palabras cada vez que cambia la entrada.
     */
    @PreUpdate
    public void preUpdate() {
        updatedAt = LocalDateTime.now();
        wordCount = text == null ? 0 : text.trim().split("\\s+").length;
    }
}
