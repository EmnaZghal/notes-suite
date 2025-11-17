package com.notesapp.notesbackend.controller;

import com.notesapp.notesbackend.dto.note.NoteResponse;
import com.notesapp.notesbackend.dto.note.PublicLinkResponse;
import com.notesapp.notesbackend.service.PublicLinkService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.Map;
import java.util.UUID;


@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
public class PublicController {

    private final PublicLinkService publicLinkService;

    @PostMapping("/notes/{id}/share/public")
    @SecurityRequirement(name = "bearerAuth")
    public ResponseEntity<?> create(@PathVariable UUID id, Principal principal) {
        try {
            PublicLinkResponse link = publicLinkService.createPublicLink(id, principal.getName());
            return ResponseEntity.ok(Map.of(
                    "message", "Public link created successfully",
                    "link", link
            ));
        } catch (RuntimeException e) {
            return ResponseEntity.status(403).body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/public-links/{id}")
    @SecurityRequirement(name = "bearerAuth")
    public ResponseEntity<?> delete(@PathVariable UUID id, Principal principal) {
        try {
            publicLinkService.deletePublicLink(id, principal.getName());
            return ResponseEntity.ok(Map.of("message", "Public link deleted successfully"));
        } catch (RuntimeException e) {
            return ResponseEntity.status(403).body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/p/{token}")
    public ResponseEntity<?> getPublicNote(@PathVariable String token) {
        try {
            NoteResponse note = publicLinkService.getPublicNote(token);
            return ResponseEntity.ok(note);
        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
        }
    }
}
