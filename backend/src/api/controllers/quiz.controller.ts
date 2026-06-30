import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const getCategories = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const categories = await prisma.quiz.findMany({ select: { category: true }, distinct: ['category'] });
    res.json({ success: true, message: 'Categories retrieved', data: categories });
  } catch (error) {
    next(error);
  }
};

export const generateQuiz = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const { title, category, questions } = req.body;
    const quiz = await prisma.quiz.create({
      data: {
        title,
        category,
        userId: req.user!.id,
        questions: { create: questions }
      },
      include: { questions: true }
    });
    res.status(201).json({ success: true, message: 'Quiz generated', data: quiz });
  } catch (error) {
    next(error);
  }
};

export const startQuiz = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    res.json({ success: true, message: 'Quiz started', data: { attemptId: 'uuid' } });
  } catch (error) {
    next(error);
  }
};

export const submitQuiz = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const { quizId, score, total } = req.body;
    const attempt = await prisma.quizAttempt.create({
      data: { quizId, score, total }
    });

    // Update user statistics
    const stats = await prisma.userStatistics.findUnique({ where: { userId: req.user!.id } });
    if (stats) {
      const newAccuracy = (stats.quizAccuracy * stats.level + (score / total)) / (stats.level + 1); // Simple weighted avg
      await prisma.userStatistics.update({
        where: { userId: req.user!.id },
        data: { quizAccuracy: newAccuracy, xp: { increment: score * 10 } }
      });
    }

    res.json({ success: true, message: 'Quiz submitted', data: attempt });
  } catch (error) {
    next(error);
  }
};

export const getQuizResult = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const result = await prisma.quizAttempt.findUnique({ where: { id: req.params.id } });
    res.json({ success: true, message: 'Quiz result retrieved', data: result });
  } catch (error) {
    next(error);
  }
};

export const getQuizHistory = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const history = await prisma.quizAttempt.findMany({
      where: { quiz: { userId: req.user!.id } },
      include: { quiz: true },
      orderBy: { createdAt: 'desc' }
    });
    res.json({ success: true, message: 'Quiz history retrieved', data: history });
  } catch (error) {
    next(error);
  }
};

export const getLeaderboard = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const leaderboard = await prisma.userStatistics.findMany({
      take: 10,
      orderBy: { xp: 'desc' },
      include: { user: { select: { name: true, avatarUrl: true } } }
    });
    res.json({ success: true, message: 'Leaderboard retrieved', data: leaderboard });
  } catch (error) {
    next(error);
  }
};
