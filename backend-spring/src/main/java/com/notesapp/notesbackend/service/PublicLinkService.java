package com.notesapp.notesbackend.service;

import com.notesapp.notesbackend.dto.note.NoteResponse;
import com.notesapp.notesbackend.dto.note.PublicLinkResponse;
import com.notesapp.notesbackend.entity.*;
import com.notesapp.notesbackend.repository.*;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class PublicLinkService {

    private final PublicLinkRepository publicLinkRepository;
    private final NoteRepository noteRepository;

    @Transactional
    public PublicLinkResponse createPublicLink(UUID noteId, String ownerEmail) {
        Note note = noteRepository.findById(noteId)
                .orElseThrow(() -> new RuntimeException("Note not found"));

        if (!note.getOwner().getEmail().equals(ownerEmail))
            throw new RuntimeException("Access denied");

        note.setVisibility(Visibility.PUBLIC);

        PublicLink link = PublicLink.builder()
                .note(note)
                .urlToken(UUID.randomUUID().toString())
                .expiresAt(LocalDateTime.now().plusDays(7))
                .build();

        publicLinkRepository.save(link);
        return new PublicLinkResponse(link.getId(), link.getUrlToken());
    }
    @Transactional
    public NoteResponse getPublicNote(String token) {
        PublicLink link = publicLinkRepository.findByUrlToken(token)
                .orElseThrow(() -> new RuntimeException("Invalid link"));

        if (link.getExpiresAt() != null && link.getExpiresAt().isBefore(LocalDateTime.now()))
            throw new RuntimeException("Link expired");

        Note note = link.getNote();

        Set<String> tagLabels = note.getNoteTags().stream()
                .map(nt -> nt.getTag().getLabel())
                .collect(Collectors.toSet());

        PublicLinkResponse linkDto = new PublicLinkResponse(link.getId(), link.getUrlToken());

        boolean canManage = false;
        return new NoteResponse(
                note.getId(),
                note.getTitle(),
                note.getContentMd(),
                tagLabels,
                note.getVisibility().name(),
                note.getUpdatedAt(),
                linkDto,
                canManage
        );
    }


    @Transactional
    public void deletePublicLink(UUID id, String ownerEmail) {
        PublicLink link = publicLinkRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Link not found"));

        Note note = link.getNote();

        if (!note.getOwner().getEmail().equals(ownerEmail))
            throw new RuntimeException("Access denied");

        note.setPublicLink(null);
        note.setVisibility(Visibility.PRIVATE);
        note.setUpdatedAt(LocalDateTime.now());

        noteRepository.save(note);

        publicLinkRepository.delete(link);
    }
}
