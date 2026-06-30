import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';
import { AppError } from '../../middleware/error.middleware';

const prisma = new PrismaClient();

export const uploadPDF = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    if (!req.file) throw new AppError('No PDF uploaded', 400);
    const pdf = await prisma.pDFDocument.create({
      data: {
        title: req.file.originalname,
        url: req.file.path,
        userId: req.user!.id
      }
    });

    res.status(201).json({ success: true, message: 'PDF uploaded', data: pdf });
  } catch (error) {
    next(error);
  }
};

export const listPDFs = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const pdfs = await prisma.pDFDocument.findMany({ where: { userId: req.user!.id } });
    res.json({ success: true, message: 'PDFs retrieved', data: pdfs });
  } catch (error) {
    next(error);
  }
};

export const getPDFById = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const pdf = await prisma.pDFDocument.findUnique({ where: { id: req.params.id } });
    if (!pdf) throw new AppError('PDF not found', 404);
    res.json({ success: true, message: 'PDF retrieved', data: pdf });
  } catch (error) {
    next(error);
  }
};


export const deletePDF = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    await prisma.pDFDocument.delete({ where: { id: req.params.id } });
    res.json({ success: true, message: 'PDF deleted', data: null });
  } catch (error) {
    next(error);
  }
};

export const summarizePDF = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    // Logic to extract text and summarize
    res.json({ success: true, message: 'PDF summary generated', data: { summary: 'PDF Summary' } });
  } catch (error) {
    next(error);
  }
};

export const chatWithPDF = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    // Logic for RAG (Retrieval Augmented Generation) with PDF
    res.json({ success: true, message: 'PDF Chat response', data: { answer: 'Answer based on PDF' } });
  } catch (error) {
    next(error);
  }
};

export const generateQuizFromPDF = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    res.json({ success: true, message: 'Quiz generated from PDF', data: { questions: [] } });
  } catch (error) {
    next(error);
  }
};

export const generateFlashcardsFromPDF = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    res.json({ success: true, message: 'Flashcards generated from PDF', data: { flashcards: [] } });
  } catch (error) {
    next(error);
  }
};
