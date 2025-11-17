package com.notesapp.notesbackend.dto.auth;

import lombok.Data;

@Data
public class AuthRequest {
    private String email;
    private String password;
}