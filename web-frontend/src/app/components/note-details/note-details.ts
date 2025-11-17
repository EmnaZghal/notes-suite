import { Component, EventEmitter, Input, Output, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Note } from '../../models/note.model';
import { PublicService } from '../../core/public-service';
import { Visibility } from '../../models/visibility.enum';
import { MarkdownModule } from 'ngx-markdown';

@Component({
  selector: 'app-note-details',
  standalone: true,
  imports: [CommonModule, MarkdownModule],
  templateUrl: './note-details.html',
  styleUrls: ['./note-details.css'],
})
export class NoteDetails implements OnInit {
  @Input() note!: Note;
  @Output() close = new EventEmitter<void>();
  @Output() edit = new EventEmitter<Note>();
  @Output() visibilityChanged = new EventEmitter<void>();

  publicLink: string | null = null;
  isLoading = false;
  error = '';

  constructor(private publicLinkService: PublicService) {}

  ngOnInit() {
    if (this.note.visibility === Visibility.PUBLIC && this.note.publicLink?.urlToken) {
      this.publicLink = this.note.publicLink.urlToken;
    }
  }

  makePublic() {
    if (this.note.visibility === Visibility.PUBLIC) {
      alert('This note is already public.');
      return;
    }

    this.isLoading = true;
    this.publicLinkService.createPublicLink(this.note.id).subscribe({
      next: (res) => {
        this.isLoading = false;
        this.publicLink = res.urlToken;
        this.note.visibility = Visibility.PUBLIC;
        this.visibilityChanged.emit();
        alert('This note is now public.');
      },
      error: (err) => {
        this.isLoading = false;
        this.error = err.error?.message || 'Failed to make note public';
      },
    });
  }

  makePrivate() {
    const linkId = this.note.publicLink?.id;
    if (!linkId) {
      alert('No public link found for this note.');
      return;
    }

    if (confirm('Are you sure you want to make this note private?')) {
      this.isLoading = true;
      this.publicLinkService.deletePublicLink(linkId).subscribe({
        next: () => {
          this.isLoading = false;
          this.publicLink = null;
          this.note.visibility = Visibility.PRIVATE;
          this.note.publicLink = undefined;
          this.visibilityChanged.emit();
          alert('This note is now private.');
        },
        error: (err) => {
          this.isLoading = false;
          this.error = err.error?.message || 'Failed to make note private';
        },
      });
    }
  }

  get publicUrl(): string {
    return this.publicLink ? `${this.publicLink}` : '';
  }
}
