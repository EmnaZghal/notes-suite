package com.notesapp.notesbackend.unit;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.notesapp.notesbackend.controller.NoteController;
import com.notesapp.notesbackend.dto.note.NoteRequest;
import com.notesapp.notesbackend.dto.note.NoteResponse;
import com.notesapp.notesbackend.service.NoteService;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;

import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;

import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.FilterType;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.mockito.ArgumentMatchers.any;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(controllers = NoteController.class)
@AutoConfigureMockMvc(addFilters = false)
public class NoteControllerTest {

    @Autowired
    MockMvc mvc;

    @Autowired
    ObjectMapper mapper;

    @MockBean
    NoteService service;

    @Test
    void create_note_happy_path() throws Exception {

        NoteResponse mockRes = new NoteResponse(
                UUID.randomUUID(),
                "Hello",
                "World",
                null,
                "PRIVATE",
                null,
                null,
                true
        );

        Mockito.when(service.create(any(), any())).thenReturn(mockRes);

        NoteRequest req = new NoteRequest();
        req.setTitle("Hello");
        req.setContentMd("World");

        mvc.perform(post("/api/v1/notes")
                        .contentType(MediaType.APPLICATION_JSON)
                        .principal(() -> "me@test.com")
                        .content(mapper.writeValueAsString(req)))
                .andExpect(status().isCreated());
    }
}
