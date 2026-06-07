package com.oniria.oniria_api.dto;

import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.Genre;
import com.oniria.oniria_api.model.Tag;
import com.oniria.oniria_api.model.User;
import org.springframework.stereotype.Component;

/**
 * Convierte entidades JPA en DTOs para no exponer el modelo interno.
 */
@Component
public class ApiMapper {

    /**
     * Proyecta un usuario sin password ni relaciones internas.
     */
    public UserResponse toUserResponse(User user) {
        return new UserResponse(
                user.getId(),
                user.getName(),
                user.getEmail(),
                user.getCreatedAt()
        );
    }

    /**
     * Proyecta un genero para respuestas de API.
     */
    public GenreResponse toGenreResponse(Genre genre) {
        return new GenreResponse(genre.getId(), genre.getName());
    }

    /**
     * Proyecta una etiqueta para respuestas de API.
     */
    public TagResponse toTagResponse(Tag tag) {
        return new TagResponse(tag.getId(), tag.getName());
    }

    /**
     * Proyecta una entrada con genero y etiquetas ya convertidos.
     */
    public EntryResponse toEntryResponse(Entry entry) {
        return new EntryResponse(
                entry.getId(),
                entry.getTitle(),
                entry.getText(),
                entry.getImageUrl(),
                entry.getSongUrl(),
                entry.getIsFavorite(),
                entry.getWordCount(),
                entry.getCreatedAt(),
                entry.getUpdatedAt(),
                toGenreResponse(entry.getGenre()),
                entry.getTags().stream().map(this::toTagResponse).toList()
        );
    }
}
