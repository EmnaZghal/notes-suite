import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { NavbarComponent } from '../../components/navbar-component/navbar-component';
import { Dashboard } from '../dashboard/dashboard';
import { AuthService } from '../../core/auth-service';
import { PublicLink } from '../../core/public-link';
import { Note } from '../../models/note.model';
import { NoteDetails } from '../../components/note-details/note-details';

@Component({
  selector: 'app-home',
  standalone: true,
  imports: [CommonModule, FormsModule, NavbarComponent, Dashboard, NoteDetails],
  templateUrl: './home.html',
  styleUrls: ['./home.css'],
})
export class Home {
  isLoggedIn$!: any;
  searchQuery = '';
  foundNote: Note | null = null;
  error = '';
  showModal = false;

  constructor(
    private authService: AuthService,
    private publicLinkService: PublicLink
  ) {}

  ngOnInit(): void {
    this.isLoggedIn$ = this.authService.isLoggedIn$;
  }

  onSearch(): void {
    this.error = '';
    this.foundNote = null;

    const token = this.searchQuery.trim();
    if (!token) {
      this.error = 'Please enter a valid public link or token.';
      return;
    }

    const extracted = token.includes('/p/')
      ? token.split('/p/').pop()
      : token;

    this.publicLinkService.getPublicNote(extracted!).subscribe({
      next: (note) => {
        this.foundNote = note;
      },
      error: () => {
        this.error = 'No public note found for this token.';
      },
    });
  }

  openModal() {
    this.showModal = true;
  }

  closeModal() {
    this.showModal = false;
  }
}
