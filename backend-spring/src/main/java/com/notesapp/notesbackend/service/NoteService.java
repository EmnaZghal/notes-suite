package com.notesapp.notesbackend.service;

import com.notesapp.notesbackend.dto.note.NoteRequest;
import com.notesapp.notesbackend.dto.note.NoteResponse;
import com.notesapp.notesbackend.dto.note.PublicLinkResponse;
import com.notesapp.notesbackend.entity.*;
import com.notesapp.notesbackend.repository.*;
import lombok.RequiredArgsConstructor;
import org.hibernate.Hibernate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class NoteService {

    private final NoteRepository noteRepository;
    private final TagRepository tagRepository;
    private final UserRepository userRepository;
    private final ShareRepository shareRepository;
    private final NoteTagRepository noteTagRepository;

    @Transactional
    public NoteResponse create(NoteRequest req, String userEmail) {
        User owner = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new RuntimeException("User not found"));

        Note note = Note.builder()
                .title(req.getTitle())
                .contentMd(req.getContentMd())
                .owner(owner)
                .visibility(Visibility.PRIVATE)
                .build();

        note = noteRepository.save(note);

        Set<NoteTag> noteTags = new HashSet<>();
        if (req.getTags() != null && !req.getTags().isEmpty()) {
            for (String label : req.getTags()) {
                Tag tag = tagRepository.findByLabel(label)
                        .orElseGet(() -> tagRepository.save(Tag.builder().label(label).build()));

                NoteTag noteTag = NoteTag.builder()
                        .note(note)
                        .tag(tag)
                        .build();

                noteTags.add(noteTagRepository.save(noteTag));
            }
        }

        note.setNoteTags(noteTags);
        return mapToDto(note, userEmail);
    }

    @Transactional(readOnly = true)
    public Page<NoteResponse> search(String email, String query, String tag, String visibility, Pageable pageable) {
        if (query == null) query = "";
        if (tag == null) tag = "";
        if (visibility == null) visibility = "";

        Page<Note> page = noteRepository.searchNotes(email, query, tag, visibility, pageable);

        page.getContent().forEach(note -> {
            Hibernate.initialize(note.getNoteTags());
            note.getNoteTags().forEach(nt -> Hibernate.initialize(nt.getTag()));
            Hibernate.initialize(note.getPublicLink());
        });

        return page.map(n -> mapToDto(n, email));
    }

    @Transactional(readOnly = true)
    public NoteResponse findById(UUID id, String userEmail) {
        Note note = noteRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Note not found"));

        Hibernate.initialize(note.getOwner());

        if (note.getOwner().getEmail().trim().equalsIgnoreCase(userEmail.trim())) {
            return mapToDto(note, userEmail);
        }

        boolean hasShareAccess = shareRepository
                .findByNoteIdAndSharedWithUserEmail(id, userEmail)
                .map(share -> share.getPermission() == Permission.READ)
                .orElse(false);

        if (!hasShareAccess)
            throw new RuntimeException("Access denied");

        return mapToDto(note, userEmail);
    }

    @Transactional
    public NoteResponse update(UUID id, NoteRequest req, String userEmail) {
        Note note = noteRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Note not found"));

        if (!note.getOwner().getEmail().equals(userEmail))
            throw new RuntimeException("Access denied");

        note.getNoteTags().clear();
        noteRepository.flush();

        if (req.getTags() != null && !req.getTags().isEmpty()) {
            for (String label : req.getTags()) {
                Tag tag = tagRepository.findByLabel(label)
                        .orElseGet(() -> tagRepository.save(Tag.builder().label(label).build()));

                NoteTag newLink = NoteTag.builder()
                        .note(note)
                        .tag(tag)
                        .build();

                note.getNoteTags().add(newLink);
            }
        }

        note.setTitle(req.getTitle());
        note.setContentMd(req.getContentMd());
        note.setUpdatedAt(LocalDateTime.now());

        Note saved = noteRepository.save(note);
        return mapToDto(saved, userEmail);
    }

    @Transactional
    public void delete(UUID id, String userEmail) {
        Note note = noteRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Note not found"));

        if (!note.getOwner().getEmail().equals(userEmail))
            throw new RuntimeException("Access denied");

        // 🧹 Étape 1 : Supprimer les partages liés à cette note
        shareRepository.deleteAllByNoteId(id);

        // 🧹 Étape 2 : Supprimer les associations tags si nécessaire
        noteTagRepository.deleteAllByNoteId(id);

        // 🧹 Étape 3 : Supprimer la note elle-même
        noteRepository.delete(note);
    }

    private NoteResponse mapToDto(Note note, String currentUserEmail) {

        boolean isOwner = note.getOwner().getEmail().equalsIgnoreCase(currentUserEmail);

        boolean canManage = isOwner; // 👈 UNIQUEMENT owner peut gérer

        Set<String> tagLabels = note.getNoteTags().stream()
                .map(nt -> nt.getTag().getLabel())
                .collect(Collectors.toSet());

        PublicLinkResponse linkDto = null;
        if (note.getVisibility() == Visibility.PUBLIC && note.getPublicLink() != null) {
            PublicLink link = note.getPublicLink();
            linkDto = new PublicLinkResponse(link.getId(), link.getUrlToken());
        }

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


}
