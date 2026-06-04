package com.oniria.oniria_api.dto;

public record AuthResponse(
        String token,
        UserResponse user
) {

    @Override
    public String toString() {
        return "AuthResponse[token=<redacted>, user=" + user + "]";
    }
}
