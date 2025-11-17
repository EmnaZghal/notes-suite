package com.notesapp.notesbackend.dto.note;

import lombok.Data;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.Set;

@Data
public class NoteRequest {

    @NotBlank(message = "Title is required.")
    @Size(min = 3, max = 200, message = "Title must be between 3 and 200 characters.")
    private String title;

    @NotBlank(message = "Content cannot be empty.")
    @Size(max = 50000, message = "Content must not exceed 50,000 characters.")
    private String contentMd;
    private Set<String> tags;
}