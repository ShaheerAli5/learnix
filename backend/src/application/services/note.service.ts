import { NoteRepository } from '../../domain/repositories/note.repository';
import { Note } from '../../domain/entities/note.entity';

export class NoteService {
  constructor(private noteRepository: NoteRepository) {}

  async createNote(userId: string, data: any): Promise<Note> {
    return this.noteRepository.create({ ...data, userId });
  }

  async getAllNotes(userId: string, filters?: any): Promise<Note[]> {
    return this.noteRepository.findAll(userId, filters);
  }

  async getNoteById(id: string): Promise<Note | null> {
    return this.noteRepository.findById(id);
  }

  async updateNote(id: string, userId: string, data: any): Promise<Note> {
    return this.noteRepository.update(id, { ...data, userId });
  }

  async deleteNote(id: string): Promise<void> {
    return this.noteRepository.delete(id);
  }

  async searchNotes(userId: string, query: string): Promise<Note[]> {
    return this.noteRepository.search(userId, query);
  }

  async toggleFavorite(id: string): Promise<Note> {
    return this.noteRepository.toggleFavorite(id);
  }

  async togglePin(id: string): Promise<Note> {
    return this.noteRepository.togglePin(id);
  }
}
