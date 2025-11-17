import { ComponentFixture, TestBed } from '@angular/core/testing';
import { HttpClientTestingModule } from '@angular/common/http/testing';
import { MarkdownModule } from 'ngx-markdown';
import { NoteDetails } from './note-details';
import { Note } from '../../models/note.model';

describe('NoteDetails', () => {
  let component: NoteDetails;
  let fixture: ComponentFixture<NoteDetails>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [
        HttpClientTestingModule,
        MarkdownModule.forRoot(),
        NoteDetails
      ]
    }).compileComponents();

    fixture = TestBed.createComponent(NoteDetails);
    component = fixture.componentInstance;

    component.note = {
      id: '1',
      ownerId: 'user1',
      title: 'Sample Note',
      contentMd: 'Hello **world**!',
      visibility: 'PRIVATE',
      tags: ['test'],
      canManage: true
    } as Note;

    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
