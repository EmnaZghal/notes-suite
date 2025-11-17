import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { PublicLinkResponse } from '../models/public-link.model';
import { Note } from '../models/note.model';

@Injectable({
  providedIn: 'root',
})
export class PublicLink {
  private apiUrl = 'http://localhost:8080/api/v1';

  constructor(private http: HttpClient) { }

  createPublicLink(noteId: string): Observable<PublicLinkResponse> {
    return this.http.post<PublicLinkResponse>(`${this.apiUrl}/notes/${noteId}/share/public`, {});
  }

  deletePublicLink(linkId: string): Observable<void> {
    return this.http.delete<void>(`${this.apiUrl}/public-links/${linkId}`);
  }

  getPublicNote(token: string): Observable<Note> {
    return this.http.get<Note>(`${this.apiUrl}/p/${token}`);
  }
}
