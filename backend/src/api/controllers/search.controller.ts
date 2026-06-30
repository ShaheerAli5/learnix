import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const globalSearch = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const userId = req.user!.id;
    const query = req.query.q as string;

    const [notes, chats, pdfs, flashcards] = await Promise.all([
      prisma.note.findMany({
        where: {
          userId,
          OR: [{ title: { contains: query, mode: 'insensitive' } }, { content: { contains: query, mode: 'insensitive' } }]
        }
      }),
      prisma.chat.findMany({
        where: {
          userId,
          title: { contains: query, mode: 'insensitive' }
        }
      }),
      prisma.pDFDocument.findMany({
        where: {
          userId,
          title: { contains: query, mode: 'insensitive' }
        }
      }),
      prisma.flashcard.findMany({
        where: {
          userId,
          OR: [{ front: { contains: query, mode: 'insensitive' } }, { back: { contains: query, mode: 'insensitive' } }]
        }
      }),
    ]);

    res.json({
      success: true,
      message: 'Global search results',
      data: { notes, chats, pdfs, flashcards }
    });
  } catch (error) {
    next(error);
  }
};
