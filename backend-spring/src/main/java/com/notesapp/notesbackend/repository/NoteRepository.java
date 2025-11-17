package com.notesapp.notesbackend.repository;

import com.notesapp.notesbackend.entity.Note;
import com.notesapp.notesbackend.entity.Visibility;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface NoteRepository extends JpaRepository<Note, UUID> {

    @Query("""
    SELECT DISTINCT n
    FROM Note n
    WHERE (
        n.owner.email = :email
        OR EXISTS (
            SELECT 1 FROM Share sh
            WHERE sh.note = n
            AND sh.sharedWithUser.email = :email
        )
    )
    AND (
        :query = '' OR LOWER(n.title) LIKE LOWER(CONCAT('%', :query, '%'))
    )
    AND (
        :tag = '' OR EXISTS (
            SELECT 1 FROM NoteTag nt
            JOIN nt.tag t
            WHERE nt.note = n AND t.label = :tag
        )
    )
    AND (
        :visibility = '' OR :visibility IS NULL
        OR (
            UPPER(:visibility) = 'PRIVATE'
            AND n.visibility = com.notesapp.notesbackend.entity.Visibility.PRIVATE
            AND n.owner.email = :email
        )
        OR (
            UPPER(:visibility) = 'PUBLIC'
            AND n.visibility = com.notesapp.notesbackend.entity.Visibility.PUBLIC
        )
        OR (
            UPPER(:visibility) = 'SHARED'
            AND (
                n.visibility = com.notesapp.notesbackend.entity.Visibility.SHARED
                OR EXISTS (
                    SELECT 1 FROM Share sh2
                    WHERE sh2.note = n
                    AND sh2.sharedWithUser.email = :email
                )
            )
        )
    )
    ORDER BY n.updatedAt DESC
""")
    Page<Note> searchNotes(
            @Param("email") String email,
            @Param("query") String query,
            @Param("tag") String tag,
            @Param("visibility") String visibility,
            Pageable pageable
    );

}