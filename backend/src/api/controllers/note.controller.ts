import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { NoteService } from '../../application/services/note.service';
import { PrismaNoteRepository } from '../../infrastructure/repositories/prisma-note.repository';
import { AppError } from '../../middleware/error.middleware';

const noteRepository = new PrismaNoteRepository();
const noteService = new NoteService(noteRepository);

export const createNote = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const note = await noteService.createNote(req.user!.id, req.body);
    res.status(201).json({ success: true, message: 'Note created successfully', data: note });
  } catch (error) {
    next(error);
  }
};

export const getNotes = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const notes = await noteService.getAllNotes(req.user!.id);
    res.json({ success: true, message: 'Notes retrieved successfully', data: notes });
  } catch (error) {
    next(error);
  }
};

export const getNoteById = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const note = await noteService.getNoteById(req.params.id);
    if (!note) throw new AppError('Note not found', 404);
    res.json({ success: true, message: 'Note retrieved successfully', data: note });
  } catch (error) {
    next(error);
  }
};

export const updateNote = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const note = await noteService.updateNote(req.params.id, req.user!.id, req.body);
    res.json({ success: true, message: 'Note updated successfully', data: note });
  } catch (error) {
    next(error);
  }
};

export const deleteNote = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    await noteService.deleteNote(req.params.id);
    res.json({ success: true, message: 'Note deleted successfully', data: null });
  } catch (error) {
    next(error);
  }
};

export const searchNotes = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const query = req.query.q as string;
    const notes = await noteService.searchNotes(req.user!.id, query);
    res.json({ success: true, message: 'Notes searched successfully', data: notes });
  } catch (error) {
    next(error);
  }
};

export const toggleFavorite = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const note = await noteService.toggleFavorite(req.params.id);
    res.json({ success: true, message: 'Note favorite toggled', data: note });
  } catch (error) {
    next(error);
  }
};

export const togglePin = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const note = await noteService.togglePin(req.params.id);
    res.json({ success: true, message: 'Note pin toggled', data: note });
  } catch (error) {
    next(error);
  }
};
