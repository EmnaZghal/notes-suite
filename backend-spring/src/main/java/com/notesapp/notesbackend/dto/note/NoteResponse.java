package com.notesapp.notesbackend.dto.note;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.Set;
import java.util.UUID;

@Data
@AllArgsConstructor
public class NoteResponse {
    private UUID id;
    private String title;
    private String contentMd;
    private Set<String> tags;
    private String visibility;
    private LocalDateTime updatedAt;
    private PublicLinkResponse publicLink;

    private boolean canManage;
}
