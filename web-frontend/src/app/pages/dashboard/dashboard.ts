import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NoteService } from '../../core/note-service';
import { Note } from '../../models/note.model';
import { Page } from '../../models/page.model';
import { AddNote } from '../../components/add-note/add-note';
import { AuthService } from '../../core/auth-service';
import { filter } from 'rxjs/operators';
import { ShareNote } from '../../components/share-note/share-note';
import { NoteDetails } from '../../components/note-details/note-details';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [AddNote, CommonModule, NoteDetails, ShareNote],
  templateUrl: './dashboard.html',
  styleUrls: ['./dashboard.css'],
})
export class Dashboard implements OnInit {
  notes: Note[] = [];
  showAddNote = false;

  showShareNote = false;
  selectedNoteId: string | null = null;

  showNoteDetails = false;
  selectedNoteForDetails: Note | null = null;

  showEditNote = false;
  selectedNote: Note | null = null;

  page = 0;
  size = 10;
  totalPages = 0;

  query = '';
  tag = '';
  visibility: string = 'PRIVATE';

  constructor(
    private noteService: NoteService,
    private authService: AuthService
  ) { }

  ngOnInit(): void {
    if (this.authService.hasValidToken()) {
      this.loadNotes();
    }

    this.authService.isLoggedIn$
      .pipe(filter((isLoggedIn) => isLoggedIn))
      .subscribe(() => this.loadNotes());
  }

  loadNotes(): void {
    const visibilityParam = this.visibility === 'ALL' ? undefined : this.visibility;

    this.noteService
      .getNotes(this.query, this.tag, visibilityParam, this.page, this.size)
      .subscribe({
        next: (response: Page<Note>) => {
          this.notes = response.content;
          this.totalPages = response.totalPages;
        },
        error: (err) => console.error('Erreur chargement :', err),
      });
  }

  onSearch(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.query = input.value.trim();
    this.page = 0;
    this.loadNotes();
  }

  onTagSearch(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.tag = input.value.trim();
    this.page = 0;
    this.loadNotes();
  }

  setVisibility(vis: string): void {
  this.visibility = vis;
  this.page = 0;
  this.loadNotes();
}

  openEditModal(note: Note): void {
    this.selectedNote = note;
    this.showEditNote = true;
  }

  onNoteUpdated(updated: Note): void {
    this.showEditNote = false;
    this.selectedNote = null;
    this.loadNotes();
  }

  deleteNote(id: string): void {
    if (!confirm('Are you sure you want to delete this note?')) return;
    this.noteService.deleteNote(id).subscribe({
      next: () => this.loadNotes(),
      error: (err) => console.error('Erreur suppression :', err),
    });
  }

  onNoteAdded(note: Note): void {
    this.notes.unshift(note);
  }

  nextPage(): void {
    if (this.page < this.totalPages - 1) {
      this.page++;
      this.loadNotes();
    }
  }

  prevPage(): void {
    if (this.page > 0) {
      this.page--;
      this.loadNotes();
    }
  }

  changePageSize(event: Event): void {
    const select = event.target as HTMLSelectElement;
    this.size = +select.value;
    this.page = 0;
    this.loadNotes();
  }

  openShareModal(note: Note) {
    this.selectedNoteId = note.id;
    this.showShareNote = true;
  }

  openNoteDetails(note: Note) {
    this.selectedNoteForDetails = note;
    this.showNoteDetails = true;
  }

  closeNoteDetails() {
    this.showNoteDetails = false;
    this.selectedNoteForDetails = null;
  }

  onVisibilityChanged(): void {
    this.loadNotes();
    this.closeNoteDetails();
  }

  onNoteShared() {
  this.loadNotes();
  this.showShareNote = false;
}
}
