package com.notesapp.notesbackend.controller;

import com.notesapp.notesbackend.dto.note.NoteRequest;
import com.notesapp.notesbackend.dto.note.NoteResponse;
import com.notesapp.notesbackend.service.NoteService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.security.Principal;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/notes")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
public class NoteController {

    private final NoteService noteService;

    @PostMapping
    public ResponseEntity<?> create(@Valid @RequestBody NoteRequest req, Principal principal) {
        try {
            NoteResponse created = noteService.create(req, principal.getName());
            return ResponseEntity
                    .created(URI.create("/api/v1/notes/" + created.getId()))
                    .body(created);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Error creating note: " + e.getMessage());
        }
    }

    @GetMapping
    public ResponseEntity<?> list(
            @RequestParam(required = false, defaultValue = "") String query,
            @RequestParam(required = false, defaultValue = "") String tag,
            @RequestParam(required = false, defaultValue = "") String visibility,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "5") int size,
            Principal principal) {

        Page<NoteResponse> notes = noteService.search(
                principal.getName(), query, tag, visibility, PageRequest.of(page, size));
        return ResponseEntity.ok(notes);
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getById(@PathVariable UUID id, Principal principal) {
        try {
            NoteResponse note = noteService.findById(id, principal.getName());
            return ResponseEntity.ok(note);
        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(e.getMessage());
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> update(@PathVariable UUID id, @Valid @RequestBody NoteRequest req, Principal principal) {
        try {
            NoteResponse updated = noteService.update(id, req, principal.getName());
            return ResponseEntity.ok(updated);
        } catch (RuntimeException e) {
            return ResponseEntity.status(403).body(e.getMessage());
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(@PathVariable UUID id, Principal principal) {
        try {
            noteService.delete(id, principal.getName());
            return ResponseEntity.noContent().build();
        } catch (RuntimeException e) {
            return ResponseEntity.status(403).body(e.getMessage());
        }
    }
}
