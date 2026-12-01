package com.eurekabank.service;

import com.eurekabank.model.Usuario;
import com.eurekabank.repository.UsuarioRepository;
import java.util.Optional;
import org.mindrot.jbcrypt.BCrypt;

public class AutenticacionService {

    // Hash válido de una clave cualquiera: se compara aunque el usuario no exista,
    // para que el tiempo de respuesta no revele qué usuarios existen.
    private static final String HASH_FICTICIO = BCrypt.hashpw("x", BCrypt.gensalt(12));

    private final UsuarioRepository usuarioRepository = new UsuarioRepository();

    public Optional<Usuario> autenticar(String username, String password) {
        if (username == null || password == null || username.isBlank() || password.isEmpty()) {
            return Optional.empty();
        }
        Optional<Usuario> usuario = usuarioRepository.buscarPorUsername(username.trim());
        String hash = usuario.map(Usuario::getPasswordHash).orElse(HASH_FICTICIO);
        boolean coincide;
        try {
            coincide = BCrypt.checkpw(password, hash);
        } catch (IllegalArgumentException e) {
            coincide = false;
        }
        if (usuario.isPresent() && usuario.get().isActivo() && coincide) {
            return usuario;
        }
        return Optional.empty();
    }
}
