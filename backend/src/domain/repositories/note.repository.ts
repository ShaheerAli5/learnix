import { Note } from '../entities/note.entity';

export interface NoteRepository {
  findById(id: string): Promise<Note | null>;
  findAll(userId: string, filters?: any): Promise<Note[]>;
  create(note: Partial<Note>): Promise<Note>;
  update(id: string, note: Partial<Note>): Promise<Note>;
  delete(id: string): Promise<void>;
  search(userId: string, query: string): Promise<Note[]>;
  toggleFavorite(id: string): Promise<Note>;
  togglePin(id: string): Promise<Note>;
}
