package com.notesapp.notesbackend.dto.note;

import lombok.AllArgsConstructor;
import lombok.Data;
import java.util.UUID;

@Data
@AllArgsConstructor
public class PublicLinkResponse {
    private UUID id;
    private String urlToken;
}