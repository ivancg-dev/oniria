package com.oniria.oniria_api.controller;

import com.oniria.oniria_api.dto.ApiError;
import com.oniria.oniria_api.dto.ApiMapper;
import com.oniria.oniria_api.dto.CalendarDayResponse;
import com.oniria.oniria_api.dto.EntryRequest;
import com.oniria.oniria_api.dto.EntryResponse;
import com.oniria.oniria_api.dto.PagedResponse;
import com.oniria.oniria_api.dto.StatisticsResponse;
import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.Genre;
import com.oniria.oniria_api.model.Tag;
import com.oniria.oniria_api.model.User;
import com.oniria.oniria_api.repository.EntryRepository;
import com.oniria.oniria_api.repository.GenreRepository;
import com.oniria.oniria_api.repository.TagRepository;
import com.oniria.oniria_api.repository.UploadedImageRepository;
import com.oniria.oniria_api.repository.UserRepository;
import com.oniria.oniria_api.security.AuthenticatedUser;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.temporal.WeekFields;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Controlador principal de entradas del diario.
 *
 * Todas las operaciones se limitan al usuario autenticado: CRUD, filtros,
 * favoritos, estadisticas, calendario y validacion de imagenes asociadas.
 */
@RestController
@RequiredArgsConstructor
@RequestMapping("/api/entries")
public class EntryController {

    private static final String IMAGE_URL_PREFIX = "/api/images/";

    private final EntryRepository entryRepository;
    private final UserRepository userRepository;
    private final GenreRepository genreRepository;
    private final TagRepository tagRepository;
    private final UploadedImageRepository uploadedImageRepository;
    private final ApiMapper apiMapper;

    /**
     * Crea una entrada validando usuario, genero, etiquetas e imagen opcional.
     */
    @PostMapping
    public ResponseEntity<?> createEntry(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @Valid @RequestBody EntryRequest request
    ) {
        User user = userRepository.findById(authenticatedUser.id()).orElse(null);

        if (user == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(new ApiError("Authenticated user not found"));
        }

        Genre genre = genreRepository.findById(request.getGenreId()).orElse(null);

        if (genre == null) {
            return ResponseEntity.badRequest().body(new ApiError("Genre not found"));
        }

        String imageUrl = validateImageUrl(request.getImageUrl(), authenticatedUser.id(), null);

        if (request.getImageUrl() != null && imageUrl == null) {
            return ResponseEntity.badRequest().body(new ApiError("Invalid image"));
        }

        Entry entry = Entry.builder()
                .title(request.getTitle().trim())
                .text(request.getText())
                .imageUrl(imageUrl)
                .songUrl(request.getSongUrl())
                .user(user)
                .genre(genre)
                .tags(resolveTags(request.getTags(), user))
                .build();

        Entry savedEntry = entryRepository.save(entry);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(apiMapper.toEntryResponse(savedEntry));
    }

    /**
     * Lista entradas; devuelve paginacion cuando se recibe el parametro page.
     */
    @GetMapping
    public Object getEntries(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @RequestParam(required = false) Integer page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String title,
            @RequestParam(required = false) String text,
            @RequestParam(required = false) String tag,
            @RequestParam(required = false) String genre,
            @RequestParam(required = false) Boolean favorite,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateFrom,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateTo
    ) {
        if (page != null) {
            return getPagedEntries(
                    authenticatedUser.id(),
                    page,
                    size,
                    query,
                    title,
                    text,
                    tag,
                    genre,
                    favorite,
                    dateFrom,
                    dateTo
            );
        }

        return entryRepository.findByUserIdOrderByCreatedAtDesc(authenticatedUser.id())
                .stream()
                .map(apiMapper::toEntryResponse)
                .toList();
    }

    /**
     * Recupera una entrada concreta solo si pertenece al usuario autenticado.
     */
    @GetMapping("/{id}")
    public ResponseEntity<EntryResponse> getEntry(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable Long id
    ) {
        return entryRepository.findByIdAndUserId(id, authenticatedUser.id())
                .map(apiMapper::toEntryResponse)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    /**
     * Actualiza una entrada existente manteniendo la propiedad por usuario.
     */
    @PutMapping("/{id}")
    public ResponseEntity<?> updateEntry(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable Long id,
            @Valid @RequestBody EntryRequest request
    ) {
        Entry entry = entryRepository.findByIdAndUserId(id, authenticatedUser.id()).orElse(null);

        if (entry == null) {
            return ResponseEntity.notFound().build();
        }

        Genre genre = genreRepository.findById(request.getGenreId()).orElse(null);

        if (genre == null) {
            return ResponseEntity.badRequest().body(new ApiError("Genre not found"));
        }

        String imageUrl = validateImageUrl(request.getImageUrl(), authenticatedUser.id(), entry);

        if (request.getImageUrl() != null && imageUrl == null) {
            return ResponseEntity.badRequest().body(new ApiError("Invalid image"));
        }

        entry.setTitle(request.getTitle().trim());
        entry.setText(request.getText());
        entry.setImageUrl(imageUrl);
        entry.setSongUrl(request.getSongUrl());
        entry.setGenre(genre);
        entry.setTags(resolveTags(request.getTags(), entry.getUser()));

        return ResponseEntity.ok(
                apiMapper.toEntryResponse(entryRepository.save(entry))
        );
    }

    /**
     * Borra una entrada del usuario autenticado.
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteEntry(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable Long id
    ) {
        Entry entry = entryRepository.findByIdAndUserId(id, authenticatedUser.id()).orElse(null);

        if (entry == null) {
            return ResponseEntity.notFound().build();
        }

        entryRepository.delete(entry);
        return ResponseEntity.noContent().build();
    }

    /**
     * Endpoint historico de busqueda simple por texto o etiqueta.
     */
    @GetMapping("/search")
    public List<EntryResponse> searchEntries(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String tag
    ) {
        List<Entry> entries;

        if (tag != null && !tag.isBlank()) {
            entries = entryRepository.searchByTag(authenticatedUser.id(), tag);
        } else if (query != null && !query.isBlank()) {
            entries = entryRepository.searchByText(authenticatedUser.id(), query);
        } else {
            entries = entryRepository.findByUserIdOrderByCreatedAtDesc(authenticatedUser.id());
        }

        return entries.stream().map(apiMapper::toEntryResponse).toList();
    }

    /**
     * Calcula metricas de escritura globales o acotadas por fechas.
     */
    @GetMapping("/stats")
    public StatisticsResponse getStats(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateFrom,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateTo
    ) {
        Long userId = authenticatedUser.id();
        var entries = entryRepository.findByUserId(userId);
        var periodEntries = filterEntriesByDate(entries, dateFrom, dateTo);

        long totalWords = periodEntries.stream()
                .mapToLong(entry -> entry.getWordCount() == null ? 0 : entry.getWordCount())
                .sum();
        var entriesByGenre = periodEntries.stream()
                .collect(Collectors.groupingBy(
                        entry -> entry.getGenre().getName(),
                        Collectors.counting()
                ));
        var now = LocalDate.now();

        return StatisticsResponse.builder()
                .totalEntries(periodEntries.size())
                .totalWords(totalWords)
                .poetryEntries(countGenre(periodEntries, "Poetry"))
                .taleEntries(countGenre(periodEntries, "Tale"))
                .thoughtEntries(countGenre(periodEntries, "Thought"))
                .favoriteEntries(periodEntries.stream().filter(entry -> Boolean.TRUE.equals(entry.getIsFavorite())).count())
                .entriesByGenre(entriesByGenre)
                .currentStreakDays(currentStreak(entries, now))
                .maxStreakDays(maxStreak(entries))
                .mostActiveWeekday(mostActiveWeekday(periodEntries))
                .wordsThisWeek(wordsBetween(entries, now.with(DayOfWeek.MONDAY), now.plusDays(1)))
                .wordsThisMonth(wordsBetween(entries, now.withDayOfMonth(1), now.plusDays(1)))
                .averageWordsPerWeek(averageWordsPerWeek(periodEntries))
                .averageWordsPerMonth(averageWordsPerMonth(periodEntries))
                .mostUsedGenreInPeriod(mostUsedGenre(periodEntries))
                .build();
    }

    /**
     * Devuelve el numero de entradas por dia para un mes concreto.
     */
    @GetMapping("/calendar")
    public List<CalendarDayResponse> getCalendar(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM") YearMonth month
    ) {
        LocalDateTime start = month.atDay(1).atStartOfDay();
        LocalDateTime end = month.plusMonths(1).atDay(1).atStartOfDay();

        return entryRepository.findByUserIdBetweenDates(authenticatedUser.id(), start, end)
                .stream()
                .collect(Collectors.groupingBy(
                        entry -> entry.getCreatedAt().toLocalDate(),
                        Collectors.counting()
                ))
                .entrySet()
                .stream()
                .sorted(Map.Entry.comparingByKey())
                .map(entry -> new CalendarDayResponse(entry.getKey(), entry.getValue()))
                .toList();
    }

    /**
     * Alterna el estado favorito de una entrada del usuario.
     */
    @PutMapping("/{id}/favorite")
    public ResponseEntity<EntryResponse> toggleFavorite(
            @AuthenticationPrincipal AuthenticatedUser authenticatedUser,
            @PathVariable Long id
    ) {
        Entry entry = entryRepository.findByIdAndUserId(id, authenticatedUser.id()).orElse(null);

        if (entry == null) {
            return ResponseEntity.notFound().build();
        }

        entry.setIsFavorite(!Boolean.TRUE.equals(entry.getIsFavorite()));

        return ResponseEntity.ok(
                apiMapper.toEntryResponse(entryRepository.save(entry))
        );
    }

    private List<Tag> resolveTags(List<String> requestedTags, User user) {
        if (requestedTags == null) {
            return new ArrayList<>();
        }

        var normalizedNames = new LinkedHashSet<String>();
        requestedTags.stream()
                .map(String::trim)
                .filter(name -> !name.isEmpty())
                .forEach(normalizedNames::add);

        return normalizedNames.stream()
                .map(name -> tagRepository.findByNameAndUserId(name, user.getId())
                        .orElseGet(() -> tagRepository.save(
                                Tag.builder()
                                        .name(name)
                                        .user(user)
                                        .build()
                        )))
                .toList();
    }

    private String validateImageUrl(String imageUrl, Long userId, Entry existingEntry) {
        if (imageUrl == null || imageUrl.isBlank()) {
            return null;
        }

        if (existingEntry != null && imageUrl.equals(existingEntry.getImageUrl())) {
            return imageUrl;
        }

        if (!imageUrl.startsWith(IMAGE_URL_PREFIX)) {
            return null;
        }

        String imageId = imageUrl.substring(IMAGE_URL_PREFIX.length());
        return uploadedImageRepository.findByIdAndUserId(imageId, userId)
                .map(image -> imageUrl)
                .orElse(null);
    }

    private PagedResponse<EntryResponse> getPagedEntries(
            Long userId,
            int page,
            int size,
            String query,
            String title,
            String text,
            String tag,
            String genre,
            Boolean favorite,
            LocalDate dateFrom,
            LocalDate dateTo
    ) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        var pageable = PageRequest.of(
                safePage,
                safeSize,
                Sort.by(Sort.Direction.DESC, "createdAt")
        );

        Page<Entry> entries = entryRepository.findFiltered(
                userId,
                normalizeFilter(query),
                normalizeFilter(title),
                normalizeFilter(text),
                normalizeFilter(tag),
                normalizeFilter(genre),
                favorite,
                toStartOfDay(dateFrom),
                toExclusiveEnd(dateTo),
                pageable
        );

        return new PagedResponse<>(
                entries.getContent().stream().map(apiMapper::toEntryResponse).toList(),
                entries.getNumber(),
                entries.getSize(),
                entries.getTotalElements(),
                entries.getTotalPages(),
                entries.isLast()
        );
    }

    private String normalizeFilter(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }

        return value.trim();
    }

    private LocalDateTime toStartOfDay(LocalDate value) {
        return value == null ? null : value.atStartOfDay();
    }

    private LocalDateTime toExclusiveEnd(LocalDate value) {
        return value == null ? null : value.plusDays(1).atStartOfDay();
    }

    private List<Entry> filterEntriesByDate(List<Entry> entries, LocalDate dateFrom, LocalDate dateTo) {
        return entries.stream()
                .filter(entry -> dateFrom == null || !entry.getCreatedAt().toLocalDate().isBefore(dateFrom))
                .filter(entry -> dateTo == null || !entry.getCreatedAt().toLocalDate().isAfter(dateTo))
                .toList();
    }

    private long countGenre(List<Entry> entries, String genre) {
        return entries.stream()
                .filter(entry -> entry.getGenre() != null && genre.equals(entry.getGenre().getName()))
                .count();
    }

    private int currentStreak(List<Entry> entries, LocalDate today) {
        Set<LocalDate> writingDays = writingDays(entries);
        int streak = 0;
        LocalDate cursor = today;

        while (writingDays.contains(cursor)) {
            streak++;
            cursor = cursor.minusDays(1);
        }

        return streak;
    }

    private int maxStreak(List<Entry> entries) {
        var dates = writingDays(entries).stream().sorted().toList();
        int max = 0;
        int current = 0;
        LocalDate previous = null;

        for (LocalDate date : dates) {
            current = previous != null && date.equals(previous.plusDays(1)) ? current + 1 : 1;
            max = Math.max(max, current);
            previous = date;
        }

        return max;
    }

    private Set<LocalDate> writingDays(List<Entry> entries) {
        return entries.stream()
                .filter(entry -> entry.getCreatedAt() != null)
                .map(entry -> entry.getCreatedAt().toLocalDate())
                .collect(Collectors.toCollection(HashSet::new));
    }

    private String mostActiveWeekday(List<Entry> entries) {
        return entries.stream()
                .collect(Collectors.groupingBy(
                        entry -> entry.getCreatedAt().getDayOfWeek(),
                        Collectors.counting()
                ))
                .entrySet()
                .stream()
                .max(Map.Entry.<DayOfWeek, Long>comparingByValue()
                        .thenComparing(entry -> entry.getKey().getValue(), Comparator.reverseOrder()))
                .map(entry -> entry.getKey().name())
                .orElse(null);
    }

    private long wordsBetween(List<Entry> entries, LocalDate startInclusive, LocalDate endExclusive) {
        return entries.stream()
                .filter(entry -> {
                    LocalDate date = entry.getCreatedAt().toLocalDate();
                    return !date.isBefore(startInclusive) && date.isBefore(endExclusive);
                })
                .mapToLong(entry -> entry.getWordCount() == null ? 0 : entry.getWordCount())
                .sum();
    }

    private double averageWordsPerWeek(List<Entry> entries) {
        var weekFields = WeekFields.of(Locale.getDefault());
        var wordsByWeek = entries.stream()
                .collect(Collectors.groupingBy(
                        entry -> entry.getCreatedAt().getYear() + "-" + entry.getCreatedAt().get(weekFields.weekOfWeekBasedYear()),
                        Collectors.summingLong(entry -> entry.getWordCount() == null ? 0 : entry.getWordCount())
                ));

        return average(wordsByWeek.values());
    }

    private double averageWordsPerMonth(List<Entry> entries) {
        var wordsByMonth = entries.stream()
                .collect(Collectors.groupingBy(
                        entry -> YearMonth.from(entry.getCreatedAt()).toString(),
                        Collectors.summingLong(entry -> entry.getWordCount() == null ? 0 : entry.getWordCount())
                ));

        return average(wordsByMonth.values());
    }

    private double average(java.util.Collection<Long> values) {
        if (values.isEmpty()) {
            return 0;
        }

        return values.stream().mapToLong(Long::longValue).average().orElse(0);
    }

    private String mostUsedGenre(List<Entry> entries) {
        return entries.stream()
                .collect(Collectors.groupingBy(
                        entry -> entry.getGenre().getName(),
                        Collectors.counting()
                ))
                .entrySet()
                .stream()
                .max(Map.Entry.comparingByValue())
                .map(Map.Entry::getKey)
                .orElse(null);
    }
}
