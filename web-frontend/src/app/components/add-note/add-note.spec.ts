import { ComponentFixture, TestBed } from '@angular/core/testing';
import { AddNote } from './add-note';
import { ReactiveFormsModule } from '@angular/forms';
import { NoteService } from '../../core/note-service';
import { of } from 'rxjs';
import { Note } from '../../models/note.model';
import { Visibility } from '../../models/visibility.enum';


describe('AddNote Component', () => {
  let component: AddNote;
  let fixture: ComponentFixture<AddNote>;
  let noteServiceSpy: jasmine.SpyObj<NoteService>;

  beforeEach(async () => {
    noteServiceSpy = jasmine.createSpyObj('NoteService', ['addNote', 'updateNote']);


    const mockNote: Note = {
      id: '1',
      ownerId: 'user123',
      title: 'test',
      contentMd: 'abc',
      visibility: Visibility.PRIVATE,
      tags: [],
      canManage: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      shares: [],
      publicLink: null
    };

    noteServiceSpy.addNote.and.returnValue(of(mockNote));

    await TestBed.configureTestingModule({
      imports: [AddNote, ReactiveFormsModule],
      providers: [{ provide: NoteService, useValue: noteServiceSpy }]
    }).compileComponents();

    fixture = TestBed.createComponent(AddNote);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('should mark title as required when empty', () => {
    const titleControl = component.noteForm.get('title')!;
    titleControl.setValue('');
    titleControl.markAsTouched();

    expect(titleControl.invalid).toBeTrue();
    expect(titleControl.hasError('required')).toBeTrue();
  });

  it('should add a new tag when addTag is called', () => {
    component.tagInputControl.setValue('Angular');
    component.addTag();

    expect(component.tags.length).toBe(1);
    expect(component.tags.at(0).value).toBe('Angular');
  });
});
