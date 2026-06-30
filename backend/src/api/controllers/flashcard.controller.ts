import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const getFlashcards = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const flashcards = await prisma.flashcard.findMany({ where: { userId: req.user!.id } });
    res.json({ success: true, message: 'Flashcards retrieved', data: flashcards });
  } catch (error) {
    next(error);
  }
};

export const createFlashcard = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const flashcard = await prisma.flashcard.create({
      data: { ...req.body, userId: req.user!.id }
    });
    res.status(201).json({ success: true, message: 'Flashcard created', data: flashcard });
  } catch (error) {
    next(error);
  }
};

export const updateFlashcard = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const flashcard = await prisma.flashcard.update({
      where: { id: req.params.id },
      data: req.body
    });
    res.json({ success: true, message: 'Flashcard updated', data: flashcard });
  } catch (error) {
    next(error);
  }
};

export const deleteFlashcard = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    await prisma.flashcard.delete({ where: { id: req.params.id } });
    res.json({ success: true, message: 'Flashcard deleted', data: null });
  } catch (error) {
    next(error);
  }
};

export const toggleFavorite = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const current = await prisma.flashcard.findUnique({ where: { id: req.params.id } });
    const flashcard = await prisma.flashcard.update({
      where: { id: req.params.id },
      data: { isFavorite: !current?.isFavorite }
    });
    res.json({ success: true, message: 'Flashcard favorite toggled', data: flashcard });
  } catch (error) {
    next(error);
  }
};

export const toggleMastered = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const current = await prisma.flashcard.findUnique({ where: { id: req.params.id } });
    const flashcard = await prisma.flashcard.update({
      where: { id: req.params.id },
      data: { isMastered: !current?.isMastered }
    });
    res.json({ success: true, message: 'Flashcard mastered toggled', data: flashcard });
  } catch (error) {
    next(error);
  }
};
