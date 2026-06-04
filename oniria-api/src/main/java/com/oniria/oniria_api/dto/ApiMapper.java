package com.oniria.oniria_api.dto;

import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.Genre;
import com.oniria.oniria_api.model.Tag;
import com.oniria.oniria_api.model.User;
import org.springframework.stereotype.Component;

@Component
public class ApiMapper {

    public UserResponse toUserResponse(User user) {
        return new UserResponse(
                user.getId(),
                user.getName(),
                user.getEmail(),
                user.getCreatedAt()
        );
    }

    public GenreResponse toGenreResponse(Genre genre) {
        return new GenreResponse(genre.getId(), genre.getName());
    }

    public TagResponse toTagResponse(Tag tag) {
        return new TagResponse(tag.getId(), tag.getName());
    }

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
