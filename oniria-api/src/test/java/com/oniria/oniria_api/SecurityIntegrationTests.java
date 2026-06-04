package com.oniria.oniria_api;

import com.oniria.oniria_api.model.Entry;
import com.oniria.oniria_api.model.User;
import com.oniria.oniria_api.repository.EntryRepository;
import com.oniria.oniria_api.repository.GenreRepository;
import com.oniria.oniria_api.repository.UserRepository;
import com.oniria.oniria_api.security.AuthTokenService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.time.YearMonth;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class SecurityIntegrationTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private EntryRepository entryRepository;

    @Autowired
    private GenreRepository genreRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private AuthTokenService authTokenService;

    @Test
    void rejectsRequestsWithoutToken() throws Exception {
        mockMvc.perform(get("/api/entries"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void isolatesEntriesByAuthenticatedUser() throws Exception {
        User owner = createUser("owner");
        User otherUser = createUser("other");
        Entry entry = createEntry(owner);
        String otherToken = authTokenService.issueToken(otherUser);

        mockMvc.perform(
                        get("/api/entries/{id}", entry.getId())
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + otherToken)
                )
                .andExpect(status().isNotFound());

        mockMvc.perform(
                        get("/api/entries")
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + otherToken)
                )
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isEmpty());
    }

    @Test
    void loginResponseDoesNotExposePassword() throws Exception {
        User user = createUser("login");

        mockMvc.perform(
                        post("/api/auth/login")
                                .contentType(MediaType.APPLICATION_JSON)
                                .content("""
                                        {
                                          "email": "%s",
                                          "password": "password123"
                                        }
                                        """.formatted(user.getEmail()))
                )
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isString())
                .andExpect(jsonPath("$.user.id").value(user.getId()))
                .andExpect(jsonPath("$.user.password").doesNotExist());
    }

    @Test
    void paginatesAndFiltersEntriesForTheAuthenticatedUser() throws Exception {
        User owner = createUser("paged-owner");
        User otherUser = createUser("paged-other");
        Entry matchingEntry = createEntry(owner, "Moon tale", "A silver night");
        matchingEntry.setIsFavorite(true);
        entryRepository.save(matchingEntry);
        createEntry(owner, "Sunny thought", "A bright morning");
        createEntry(otherUser, "Moon from another user", "Must stay private");
        String token = authTokenService.issueToken(owner);

        mockMvc.perform(
                        get("/api/entries")
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                                .param("page", "0")
                                .param("size", "10")
                                .param("query", "moon")
                                .param("title", "Moon")
                                .param("text", "silver")
                                .param("favorite", "true")
                )
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].title").value("Moon tale"))
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.last").value(true));

        mockMvc.perform(
                        get("/api/entries/stats")
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                )
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.entriesByGenre.Poetry").value(2))
                .andExpect(jsonPath("$.currentStreakDays").value(1))
                .andExpect(jsonPath("$.maxStreakDays").value(1))
                .andExpect(jsonPath("$.wordsThisWeek").isNumber())
                .andExpect(jsonPath("$.mostUsedGenreInPeriod").value("Poetry"));
    }

    @Test
    void exposesCalendarCountsForTheAuthenticatedUser() throws Exception {
        User owner = createUser("calendar-owner");
        User otherUser = createUser("calendar-other");
        createEntry(owner, "Owner entry", "Private calendar entry");
        createEntry(otherUser, "Other entry", "Must not be counted");
        String token = authTokenService.issueToken(owner);

        mockMvc.perform(
                        get("/api/entries/calendar")
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                                .param("month", YearMonth.now().toString())
                )
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].count").value(1));
    }

    @Test
    void allowsConfiguredCorsPreflightRequests() throws Exception {
        mockMvc.perform(
                        options("/api/entries")
                                .header(HttpHeaders.ORIGIN, "http://localhost:5000")
                                .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "GET")
                )
                .andExpect(status().isOk())
                .andExpect(header().string(
                        HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN,
                        "http://localhost:5000"
                ));
    }

    private User createUser(String prefix) {
        return userRepository.save(
                User.builder()
                        .name(prefix)
                        .email(prefix + "-" + UUID.randomUUID() + "@example.com")
                        .password(passwordEncoder.encode("password123"))
                        .build()
        );
    }

    private Entry createEntry(User owner) {
        return createEntry(owner, "Private entry", "Only the owner should see this");
    }

    private Entry createEntry(User owner, String title, String text) {
        return entryRepository.save(
                Entry.builder()
                        .title(title)
                        .text(text)
                        .user(owner)
                        .genre(genreRepository.findByName("Poetry").orElseThrow())
                        .tags(new ArrayList<>())
                        .build()
        );
    }
}
