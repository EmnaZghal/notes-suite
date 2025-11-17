package com.notesapp.notesbackend.repository;


import com.notesapp.notesbackend.entity.NoteTag;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface NoteTagRepository extends JpaRepository<NoteTag, UUID> {
    @Transactional
    void deleteByNoteId(UUID noteId);

    @Modifying
    @Query("DELETE FROM NoteTag nt WHERE nt.note.id = :noteId")
    void deleteAllByNoteId(@Param("noteId") UUID noteId);


}
