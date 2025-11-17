import { User } from './user.model';

export interface Share {
  id: string;
  noteId: string;
  sharedWithUser: User;
  permission: 'READ';
}

export interface ShareResponse {
  id: string;
  email: string;
}

export interface ShareRequest {
  email: string;
}
