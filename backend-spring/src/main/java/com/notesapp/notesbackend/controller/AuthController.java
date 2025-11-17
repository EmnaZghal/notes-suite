package com.notesapp.notesbackend.controller;

import com.notesapp.notesbackend.dto.auth.AuthRequest;
import com.notesapp.notesbackend.dto.auth.AuthResponse;
import com.notesapp.notesbackend.dto.auth.RegisterRequest;
import com.notesapp.notesbackend.entity.User;
import com.notesapp.notesbackend.repository.UserRepository;
import com.notesapp.notesbackend.security.JwtService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;


    @PostMapping("/register")
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new RuntimeException("Email already exists");
        }

        User user = User.builder()
                .email(request.getEmail())
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .createdAt(LocalDateTime.now())
                .build();

        userRepository.save(user);

        String jwtToken = jwtService.generateToken(
                org.springframework.security.core.userdetails.User
                        .withUsername(user.getEmail())
                        .password(user.getPasswordHash())
                        .authorities("USER")
                        .build()
        );

        return new AuthResponse(jwtToken);
    }

    @PostMapping("/login")
    public AuthResponse login(@RequestBody AuthRequest request) {

        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getEmail(), request.getPassword())
        );

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("User not found"));

        String jwtToken = jwtService.generateToken(
                org.springframework.security.core.userdetails.User
                        .withUsername(user.getEmail())
                        .password(user.getPasswordHash())
                        .authorities("USER")
                        .build()
        );

        return new AuthResponse(jwtToken);
    }

    @PostMapping("/refresh")
    public AuthResponse refreshToken(@RequestHeader("Authorization") String oldToken) {
        if (oldToken == null || !oldToken.startsWith("Bearer ")) {
            throw new RuntimeException("Invalid token format");
        }

        String token = oldToken.substring(7);
        String email = jwtService.extractUsername(token);

        if (email == null) {
            throw new RuntimeException("Invalid token");
        }

        var userDetails = org.springframework.security.core.userdetails.User
                .withUsername(email)
                .password("")
                .authorities("USER")
                .build();

        if (!jwtService.isTokenValid(token, userDetails)) {
            throw new RuntimeException("Token expired or invalid");
        }


        String newToken = jwtService.generateToken(userDetails);
        return new AuthResponse(newToken);
    }

    @GetMapping("/test")
    public String test() {
        return "test";
    }
}
