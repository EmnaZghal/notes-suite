import { Component, EventEmitter, Input, Output, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ShareService } from '../../core/share-service';
import { ShareResponse } from '../../models/share.model';

@Component({
  selector: 'app-share-note',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './share-note.html',
  styleUrls: ['./share-note.css']
})
export class ShareNote implements OnInit {
  @Input() noteId?: string;
  @Output() close = new EventEmitter<void>();
  @Output() shared = new EventEmitter<void>();

  selectedEmail = '';
  sharedUsers: ShareResponse[] = [];
  loading = false;
  error = '';

  constructor(private shareService: ShareService) {}

  ngOnInit() {
    if (this.noteId) {
      this.loadShares();
    }
  }

  loadShares() {
    this.shareService.getShares(this.noteId!).subscribe({
      next: (res) => (this.sharedUsers = res),
      error: (err) => console.error('Failed to load shares:', err),
    });
  }

shareNote() {
  if (!this.selectedEmail || !this.selectedEmail.includes('@')) {
    this.error = 'Please enter a valid email.';
    return;
  }

  this.loading = true;
  this.shareService.shareNoteWithUser(this.noteId!, this.selectedEmail).subscribe({
    next: () => {
      this.loading = false;
      this.selectedEmail = '';
      this.loadShares();
      this.shared.emit();
    },
    error: (err) => {
      this.loading = false;
      this.error = err.error?.message || 'Failed to share note.';
    },
  });
}

deleteShare(shareId: string) {
  this.shareService.deleteShare(shareId).subscribe({
    next: () => {
      this.loadShares();
      this.shared.emit();
    },
    error: (err) => console.error('Failed to delete share:', err),
  });
}

  cancel() {
    this.close.emit();
  }
}
