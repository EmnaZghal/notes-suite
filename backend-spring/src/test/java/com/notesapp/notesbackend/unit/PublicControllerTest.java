package com.notesapp.notesbackend.unit;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.notesapp.notesbackend.controller.PublicController;
import com.notesapp.notesbackend.dto.note.NoteResponse;
import com.notesapp.notesbackend.dto.note.PublicLinkResponse;
import com.notesapp.notesbackend.security.JwtService;
import com.notesapp.notesbackend.security.UserDetailsServiceImpl;
import com.notesapp.notesbackend.service.PublicLinkService;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.mockito.ArgumentMatchers.eq;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(controllers = PublicController.class)
@AutoConfigureMockMvc(addFilters = false)
public class PublicControllerTest {

    @Autowired
    MockMvc mvc;

    @Autowired
    ObjectMapper mapper;

    @MockBean
    PublicLinkService publicLinkService;

    @MockBean
    JwtService jwtService;


    @MockBean
    UserDetailsServiceImpl userDetailsService;

    @Test
    void create_public_link_success() throws Exception {
        UUID noteId = UUID.randomUUID();

        PublicLinkResponse link = new PublicLinkResponse(
                UUID.randomUUID(),
                "token123"
        );

        Mockito.when(publicLinkService.createPublicLink(eq(noteId), eq("me@test.com")))
                .thenReturn(link);

        mvc.perform(post("/api/v1/notes/{id}/share/public", noteId)
                        .principal(() -> "me@test.com")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("Public link created successfully"))
                .andExpect(jsonPath("$.link.urlToken").value("token123"));
    }

    @Test
    void create_public_link_forbidden_when_not_owner() throws Exception {
        UUID noteId = UUID.randomUUID();

        Mockito.when(publicLinkService.createPublicLink(eq(noteId), eq("me@test.com")))
                .thenThrow(new RuntimeException("You are not allowed to share this note"));

        mvc.perform(post("/api/v1/notes/{id}/share/public", noteId)
                        .principal(() -> "me@test.com")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("You are not allowed to share this note"));
    }

    @Test
    void delete_public_link_success() throws Exception {
        UUID linkId = UUID.randomUUID();

        Mockito.doNothing().when(publicLinkService)
                .deletePublicLink(eq(linkId), eq("me@test.com"));

        mvc.perform(delete("/api/v1/public-links/{id}", linkId)
                        .principal(() -> "me@test.com"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("Public link deleted successfully"));
    }

    @Test
    void delete_public_link_forbidden() throws Exception {
        UUID linkId = UUID.randomUUID();

        Mockito.doThrow(new RuntimeException("You are not allowed to delete this link"))
                .when(publicLinkService)
                .deletePublicLink(eq(linkId), eq("me@test.com"));

        mvc.perform(delete("/api/v1/public-links/{id}", linkId)
                        .principal(() -> "me@test.com"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("You are not allowed to delete this link"));
    }

    @Test
    void get_public_note_success() throws Exception {
        NoteResponse note = new NoteResponse(
                UUID.randomUUID(),
                "Public note",
                "Content",
                null,
                "PUBLIC",
                null,
                null,
                true
        );

        Mockito.when(publicLinkService.getPublicNote("token123"))
                .thenReturn(note);

        mvc.perform(get("/api/v1/p/{token}", "token123"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Public note"))
                .andExpect(jsonPath("$.contentMd").value("Content"));
    }

    @Test
    void get_public_note_not_found() throws Exception {
        Mockito.when(publicLinkService.getPublicNote("missing-token"))
                .thenThrow(new RuntimeException("Public link not found"));

        mvc.perform(get("/api/v1/p/{token}", "missing-token"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Public link not found"));
    }
}
