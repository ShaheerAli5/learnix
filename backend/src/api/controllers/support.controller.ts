import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const sendFeedback = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const feedback = await prisma.feedback.create({
      data: { content: req.body.content, userId: req.user!.id }
    });
    res.status(201).json({ success: true, message: 'Feedback received', data: feedback });
  } catch (error) {
    next(error);
  }
};

export const reportBug = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const report = await prisma.report.create({
      data: { type: 'bug', content: req.body.content, userId: req.user!.id }
    });
    res.status(201).json({ success: true, message: 'Bug reported', data: report });
  } catch (error) {
    next(error);
  }
};

export const getSubscription = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.user!.id },
      select: { isPremium: true, subscriptionPlan: true }
    });
    res.json({ success: true, message: 'Subscription details retrieved', data: user });
  } catch (error) {
    next(error);
  }
};

export const verifySubscription = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    // Logic to verify receipt with Apple/Google
    const user = await prisma.user.update({
      where: { id: req.user!.id },
      data: { isPremium: true, subscriptionPlan: 'pro' }
    });
    res.json({ success: true, message: 'Subscription verified', data: user });
  } catch (error) {
    next(error);
  }
};
