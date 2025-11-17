import { Tag } from './tag.model';
import { Visibility } from './visibility.enum';
import { Share } from './share.model';
import { PublicLink } from './public-link.model';

export interface Note {
  id: string;
  ownerId: string;
  title: string;
  contentMd: string;
  visibility: Visibility;
  tags: string[];
  shares?: Share[];
  publicLink?: PublicLink | null;
  createdAt?: string;
  updatedAt?: string;
  canManage: boolean;

}


export interface noteRequest{
  title: string;
  tags: string[];
  contentMd: string;
}
