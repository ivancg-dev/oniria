package com.oniria.oniria_api.security;

/**
 * Principal minimo disponible para controladores autenticados.
 */
public record AuthenticatedUser(Long id, String email) {
}
