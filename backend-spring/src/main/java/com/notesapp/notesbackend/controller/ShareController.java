package com.notesapp.notesbackend.controller;

import com.notesapp.notesbackend.dto.note.ShareRequest;
import com.notesapp.notesbackend.dto.note.ShareResponse;
import com.notesapp.notesbackend.service.ShareService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
public class ShareController {

    private final ShareService shareService;

    @PostMapping("/notes/{id}/share/user")
    public ResponseEntity<?> share(@PathVariable UUID id, @RequestBody ShareRequest req, Principal principal) {
        try {
            shareService.shareWithUser(id, req, principal.getName());
            return ResponseEntity.ok(Map.of("message", "Note shared successfully"));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/notes/{id}/shares")
    public ResponseEntity<?> listShares(@PathVariable UUID id, Principal principal) {
        try {
            List<ShareResponse> shares = shareService.getSharesForNote(id, principal.getName());
            return ResponseEntity.ok(shares);
        } catch (RuntimeException e) {
            return ResponseEntity.status(403).body(Map.of("error", e.getMessage()));
        }
    }

    @DeleteMapping("/shares/{id}")
    public ResponseEntity<?> deleteShare(@PathVariable UUID id, Principal principal) {
        try {
            shareService.deleteShare(id, principal.getName());
            return ResponseEntity.ok(Map.of("message", "Share deleted successfully"));
        } catch (RuntimeException e) {
            return ResponseEntity.status(403).body(Map.of("error", e.getMessage()));
        }
    }
}
