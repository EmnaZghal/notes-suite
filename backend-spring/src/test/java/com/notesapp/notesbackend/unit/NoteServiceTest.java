package com.notesapp.notesbackend.unit;

import com.notesapp.notesbackend.dto.note.NoteRequest;
import com.notesapp.notesbackend.entity.Note;
import com.notesapp.notesbackend.entity.User;
import com.notesapp.notesbackend.repository.*;
import com.notesapp.notesbackend.service.NoteService;
import org.junit.jupiter.api.Test;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.*;

public class NoteServiceTest {

    UserRepository userRepo = mock(UserRepository.class);
    NoteRepository noteRepo = mock(NoteRepository.class);
    TagRepository tagRepo = mock(TagRepository.class);
    ShareRepository shareRepo = mock(ShareRepository.class);
    NoteTagRepository noteTagRepo = mock(NoteTagRepository.class);

    NoteService service = new NoteService(noteRepo, tagRepo, userRepo, shareRepo, noteTagRepo);

    @Test
    void create_note_success() {
        User u = User.builder()
                .email("test@gmail.com")
                .build();

        when(userRepo.findByEmail("test@gmail.com")).thenReturn(Optional.of(u));
        when(noteRepo.save(any())).thenAnswer(inv -> inv.getArgument(0));

        NoteRequest req = new NoteRequest();
        req.setTitle("Hello");
        req.setContentMd("World");

        var res = service.create(req, "test@gmail.com");

        assertThat(res.getTitle()).isEqualTo("Hello");
        assertThat(res.getContentMd()).isEqualTo("World");
    }
}
