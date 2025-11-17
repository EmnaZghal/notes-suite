import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { ShareResponse, ShareRequest } from '../models/share.model';

@Injectable({
  providedIn: 'root',
})
export class ShareService {
private apiUrl = 'http://localhost:8080/api/v1';

  constructor(private http: HttpClient) {}

  getShares(noteId: string): Observable<ShareResponse[]> {
    return this.http.get<ShareResponse[]>(`${this.apiUrl}/notes/${noteId}/shares`);
  }

  shareNoteWithUser(noteId: string, email: string): Observable<void> {
    const body: ShareRequest = { email };
    return this.http.post<void>(`${this.apiUrl}/notes/${noteId}/share/user`, body);
  }

  deleteShare(shareId: string): Observable<void> {
    return this.http.delete<void>(`${this.apiUrl}/shares/${shareId}`);
  }
}
