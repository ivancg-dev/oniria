package com.oniria.oniria_api.controller;

import com.oniria.oniria_api.dto.EntryRequest;
import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.Genre;
import com.oniria.oniria_api.model.Tag;
import com.oniria.oniria_api.model.User;
import com.oniria.oniria_api.repository.EntryRepository;
import com.oniria.oniria_api.repository.GenreRepository;
import com.oniria.oniria_api.repository.TagRepository;
import com.oniria.oniria_api.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import com.oniria.oniria_api.dto.StatisticsResponse;

import java.util.ArrayList;
import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/entries")
public class EntryController {

    private final EntryRepository entryRepository;
    private final UserRepository userRepository;
    private final GenreRepository genreRepository;
    private final TagRepository tagRepository;

    @PostMapping
    public ResponseEntity<?> createEntry(@RequestBody EntryRequest request) {

        User user = userRepository.findById(request.getUserId()).orElse(null);

        if (user == null) {
            return ResponseEntity.badRequest().body("User not found");
        }

        Genre genre = genreRepository.findById(request.getGenreId()).orElse(null);

        if (genre == null) {
            return ResponseEntity.badRequest().body("Genre not found");
        }

        List<Tag> tags = new ArrayList<>();

        if (request.getTags() != null) {
            for (String tagName : request.getTags()) {
                Tag tag = tagRepository.findByNameAndUserId(tagName, user.getId())
                        .orElseGet(() -> tagRepository.save(
                                Tag.builder()
                                        .name(tagName)
                                        .user(user)
                                        .build()
                        ));

                tags.add(tag);
            }
        }

        Entry entry = Entry.builder()
                .title(request.getTitle())
                .text(request.getText())
                .imageUrl(request.getImageUrl())
                .songUrl(request.getSongUrl())
                .user(user)
                .genre(genre)
                .tags(tags)
                .build();

        Entry savedEntry = entryRepository.save(entry);

        return ResponseEntity.ok(savedEntry);
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<?> getEntriesByUser(@PathVariable Long userId) {
        return ResponseEntity.ok(
                entryRepository.findByUserIdOrderByCreatedAtDesc(userId)
        );
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getEntry(@PathVariable Long id) {

        return entryRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateEntry(
            @PathVariable Long id,
            @RequestBody EntryRequest request
    ) {

        Entry entry = entryRepository.findById(id).orElse(null);

        if (entry == null) {
            return ResponseEntity.notFound().build();
        }

        Genre genre = genreRepository.findById(request.getGenreId()).orElse(null);

        if (genre == null) {
            return ResponseEntity.badRequest().body("Genre not found");
        }

        entry.setTitle(request.getTitle());
        entry.setText(request.getText());
        entry.setImageUrl(request.getImageUrl());
        entry.setSongUrl(request.getSongUrl());
        entry.setGenre(genre);

        List<Tag> tags = new ArrayList<>();

        if (request.getTags() != null) {
            for (String tagName : request.getTags()) {

                Tag tag = tagRepository.findByNameAndUserId(
                        tagName,
                        entry.getUser().getId()
                ).orElseGet(() -> tagRepository.save(
                        Tag.builder()
                                .name(tagName)
                                .user(entry.getUser())
                                .build()
                ));

                tags.add(tag);
            }
        }

        entry.setTags(tags);

        return ResponseEntity.ok(
                entryRepository.save(entry)
        );
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteEntry(@PathVariable Long id) {

        if (!entryRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }

        entryRepository.deleteById(id);

        return ResponseEntity.ok().build();
    }

    @GetMapping("/search")
    public ResponseEntity<?> searchEntries(
            @RequestParam Long userId,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String tag
    ) {

        if (tag != null && !tag.isBlank()) {
            return ResponseEntity.ok(
                    entryRepository.searchByTag(userId, tag)
            );
        }

        if (query != null && !query.isBlank()) {
            return ResponseEntity.ok(
                    entryRepository.searchByText(userId, query)
            );
        }

        return ResponseEntity.ok(
                entryRepository.findByUserIdOrderByCreatedAtDesc(userId)
        );
    }

    @GetMapping("/stats/{userId}")
    public ResponseEntity<?> getStats(@PathVariable Long userId) {

        var entries = entryRepository.findByUserId(userId);

        long totalWords = entries.stream()
                .mapToLong(e -> e.getWordCount() == null ? 0 : e.getWordCount())
                .sum();

        StatisticsResponse stats = StatisticsResponse.builder()
                .totalEntries(entryRepository.countByUserId(userId))
                .totalWords(totalWords)
                .poetryEntries(
                        entryRepository.countByUserIdAndGenreName(
                                userId,
                                "Poetry"
                        )
                )
                .taleEntries(
                        entryRepository.countByUserIdAndGenreName(
                                userId,
                                "Tale"
                        )
                )
                .thoughtEntries(
                        entryRepository.countByUserIdAndGenreName(
                                userId,
                                "Thought"
                        )
                )
                .favoriteEntries(
                        entryRepository.countByUserIdAndIsFavoriteTrue(userId)
                )
                .build();

        return ResponseEntity.ok(stats);
    }

    @PutMapping("/{id}/favorite")
    public ResponseEntity<?> toggleFavorite(@PathVariable Long id) {

        Entry entry = entryRepository.findById(id).orElse(null);

        if (entry == null) {
            return ResponseEntity.notFound().build();
        }

        entry.setIsFavorite(!Boolean.TRUE.equals(entry.getIsFavorite()));

        return ResponseEntity.ok(entryRepository.save(entry));
    }
}