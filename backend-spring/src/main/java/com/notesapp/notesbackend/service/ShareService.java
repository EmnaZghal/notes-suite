package com.notesapp.notesbackend.service;

import com.notesapp.notesbackend.dto.note.ShareRequest;
import com.notesapp.notesbackend.dto.note.ShareResponse;
import com.notesapp.notesbackend.entity.*;
import com.notesapp.notesbackend.repository.*;
import org.springframework.transaction.annotation.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ShareService {

    private final ShareRepository shareRepository;
    private final NoteRepository noteRepository;
    private final UserRepository userRepository;

    @Transactional
    public void shareWithUser(UUID noteId, ShareRequest req, String ownerEmail) {
        Note note = noteRepository.findById(noteId)
                .orElseThrow(() -> new RuntimeException("Note not found"));

        boolean isOwner = note.getOwner().getEmail().equals(ownerEmail);
        boolean isSharedUser = shareRepository.existsByNoteIdAndSharedWithUserEmail(noteId, ownerEmail);

        if (!isOwner && !isSharedUser)
            throw new RuntimeException("Access denied");

        User targetUser = userRepository.findByEmail(req.getEmail())
                .orElseThrow(() -> new RuntimeException("User not found"));

        boolean alreadyShared = shareRepository.existsByNoteIdAndSharedWithUserId(noteId, targetUser.getId());
        if (alreadyShared)
            throw new RuntimeException("Note already shared with this user");

        Share share = Share.builder()
                .note(note)
                .sharedWithUser(targetUser)
                .permission(Permission.READ)
                .build();

        shareRepository.save(share);

        if (!note.getVisibility().equals(Visibility.SHARED)) {
            note.setVisibility(Visibility.SHARED);
            noteRepository.save(note);
        }
    }


    @Transactional
    public void deleteShare(UUID shareId, String ownerEmail) {
        Share share = shareRepository.findById(shareId)
                .orElseThrow(() -> new RuntimeException("Share not found"));

        Note note = share.getNote();

        if (!note.getOwner().getEmail().equals(ownerEmail))
            throw new RuntimeException("Access denied");

        shareRepository.delete(share);


        if (shareRepository.countByNoteId(note.getId()) == 0) {
            note.setVisibility(Visibility.PRIVATE);
            noteRepository.save(note);
        }
    }


    @Transactional(readOnly = true)
    public List<ShareResponse> getSharesForNote(UUID noteId, String requesterEmail) {
        Note note = noteRepository.findById(noteId)
                .orElseThrow(() -> new RuntimeException("Note not found"));

        boolean isOwner = note.getOwner().getEmail().equals(requesterEmail);
        boolean isSharedUser = shareRepository.existsByNoteIdAndSharedWithUserEmail(noteId, requesterEmail);

        

        if (!isOwner && !isSharedUser)
            throw new RuntimeException("Access denied");

        return shareRepository.findByNoteIdWithUser(noteId)
                .stream()
                .map(share -> new ShareResponse(
                        share.getId(),
                        share.getSharedWithUser().getEmail()
                ))
                .toList();
    }


}

