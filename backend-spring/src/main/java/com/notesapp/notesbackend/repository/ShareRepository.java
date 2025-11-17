package com.notesapp.notesbackend.repository;


import com.notesapp.notesbackend.entity.Share;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.nio.channels.FileChannel;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
@Repository
public interface ShareRepository extends JpaRepository<Share, UUID> {
    List<Share> findByNoteId(UUID noteId);
    boolean existsByNoteIdAndSharedWithUserId(UUID noteId, UUID userId);
    long countByNoteId(UUID noteId);
    Optional<Share> findByNoteIdAndSharedWithUserEmail(UUID noteId, String email);

    boolean existsByNoteIdAndSharedWithUserEmail(UUID noteId, String email);

    @Query("SELECT s FROM Share s JOIN FETCH s.sharedWithUser WHERE s.note.id = :noteId")
    List<Share> findByNoteIdWithUser(@Param("noteId") UUID noteId);

    @Modifying
    @Query("DELETE FROM Share s WHERE s.note.id = :noteId")
    void deleteAllByNoteId(@Param("noteId") UUID noteId);

}
