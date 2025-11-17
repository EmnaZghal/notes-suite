import { Component, EventEmitter, Input, Output } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  FormBuilder,
  FormGroup,
  FormArray,
  Validators,
  FormControl,
  ReactiveFormsModule,
  ValidationErrors,
  AbstractControl,
} from '@angular/forms';
import { MarkdownModule } from 'ngx-markdown';
import { NoteService } from '../../core/note-service';
import { noteRequest, Note } from '../../models/note.model';

@Component({
  selector: 'app-add-note',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, MarkdownModule],
  templateUrl: './add-note.html',
  styleUrls: ['./add-note.css'],
})
export class AddNote {
  @Input() noteToEdit: Note | null = null;

  @Output() close = new EventEmitter<void>();
  @Output() noteAdded = new EventEmitter<Note>();
  @Output() noteUpdated = new EventEmitter<Note>();

  noteForm!: FormGroup;
  tagInputControl!: FormControl;
  isSubmitting = false;
  showPreview = false; // ✅ bascule Édition / Preview

  constructor(private fb: FormBuilder, private noteService: NoteService) {
    this.tagInputControl = this.fb.control('');
    this.noteForm = this.fb.group({
      title: ['', [Validators.required, Validators.minLength(3)]],
      tags: this.fb.array([]),
      contentMd: ['', [Validators.required, this.maxSizeValidator(50 * 1024)]],
    });
  }

  get tags(): FormArray {
    return this.noteForm.get('tags') as FormArray;
  }

  maxSizeValidator(maxBytes: number) {
    return (control: AbstractControl): ValidationErrors | null => {
      if (!control.value) return null;
      const sizeInBytes = new Blob([control.value]).size;
      return sizeInBytes > maxBytes ? { maxSize: true } : null;
    };
  }

  ngOnInit(): void {
    if (this.noteToEdit) {
      this.noteForm.patchValue({
        title: this.noteToEdit.title,
        contentMd: this.noteToEdit.contentMd,
      });

      this.noteToEdit.tags.forEach((t) => this.tags.push(this.fb.control(t)));
    }
  }

  addTag() {
    const tag = this.tagInputControl.value?.trim();
    if (tag && !this.tags.value.includes(tag)) {
      this.tags.push(this.fb.control(tag));
      this.tagInputControl.reset();
    }
  }

  removeTag(index: number) {
    this.tags.removeAt(index);
  }

  saveNote() {
    if (this.noteForm.invalid) {
      this.noteForm.markAllAsTouched();
      return;
    }

    const noteData: noteRequest = this.noteForm.value;
    this.isSubmitting = true;

    if (this.noteToEdit) {
      this.noteService.updateNote(this.noteToEdit.id, noteData).subscribe({
        next: (updated) => {
          this.noteUpdated.emit(updated);
          this.isSubmitting = false;
          this.close.emit();
        },
        error: (err) => {
          console.error('Erreur update :', err);
          this.isSubmitting = false;
        },
      });
    } else {
      this.noteService.addNote(noteData).subscribe({
        next: (response) => {
          this.noteAdded.emit(response);
          this.isSubmitting = false;
          this.close.emit();
        },
        error: (err) => {
          console.error('Erreur création :', err);
          this.isSubmitting = false;
        },
      });
    }
  }
}
