package com.notesapp.notesbackend.unit;

import com.notesapp.notesbackend.security.JwtService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.core.userdetails.User;

import java.lang.reflect.Field;

import static org.assertj.core.api.Assertions.assertThat;

public class JwtServiceTest {

    JwtService jwt;

    @BeforeEach
    void setup() throws Exception {
        jwt = new JwtService();

        // 🛑 On injecte la clé secrète manuellement via réflexion
        Field secretField = JwtService.class.getDeclaredField("secretKey");
        secretField.setAccessible(true);
        secretField.set(jwt, "TEST_SECRET_KEY_12345678901234567890");

        Field expField = JwtService.class.getDeclaredField("jwtExpiration");
        expField.setAccessible(true);
        expField.set(jwt, 3600000L); // 1h
    }

    @Test
    void generate_and_validate_token() {
        String email = "test@mail.com";

        User user = (User) User.withUsername(email)
                .password("x")
                .authorities("USER")
                .build();

        String token = jwt.generateToken(user);

        assertThat(jwt.extractUsername(token)).isEqualTo(email);
        assertThat(jwt.isTokenValid(token, user)).isTrue();
    }
}
