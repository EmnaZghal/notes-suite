import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';
import { noteRequest, Note } from '../models/note.model';
import { AuthService } from './auth-service';
import { Page } from '../models/page.model';

@Injectable({
  providedIn: 'root',
})
export class NoteService {
  private baseUrl = 'http://localhost:8080/api/v1/notes';

  constructor(private http: HttpClient, private authService: AuthService) { }

  private getAuthHeaders(): HttpHeaders {
    const token = this.authService.getToken();
    return new HttpHeaders({
      Authorization: token ? `Bearer ${token}` : '',
      'Content-Type': 'application/json',
    });
  }

  addNote(note: noteRequest): Observable<Note> {
    const headers = this.getAuthHeaders();
    return this.http.post<Note>(this.baseUrl, note, { headers });
  }

  getNotes(
    query = '',
    tag = '',
    visibility = '',
    page = 0,
    size = 10
  ): Observable<Page<Note>> {
    const headers = this.getAuthHeaders();
    const params = { query, tag, visibility, page, size };
    return this.http.get<Page<Note>>(this.baseUrl, { headers, params });
  }

  deleteNote(id: string): Observable<void> {
    const headers = this.getAuthHeaders();
    return this.http.delete<void>(`${this.baseUrl}/${id}`, { headers });
  }
  updateNote(id: string, note: noteRequest): Observable<Note> {
  const headers = this.getAuthHeaders();
  return this.http.put<Note>(`${this.baseUrl}/${id}`, note, { headers });
}
shareNoteWithUser(noteId: string, email: string) {
  return this.http.post(
    `${this.baseUrl}/${noteId}/share/user`,
    { email },
    { headers: this.getAuthHeaders() }
  );
}



}
