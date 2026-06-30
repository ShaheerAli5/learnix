import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const getSettings = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const settings = await prisma.userSettings.findUnique({ where: { userId: req.user!.id } });
    res.json({ success: true, message: 'Settings retrieved', data: settings });
  } catch (error) {
    next(error);
  }
};

export const updateSettings = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const settings = await prisma.userSettings.update({
      where: { userId: req.user!.id },
      data: req.body
    });
    res.json({ success: true, message: 'Settings updated', data: settings });
  } catch (error) {
    next(error);
  }
};

export const getActivity = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const activity = await prisma.activityLog.findMany({
      where: { userId: req.user!.id },
      orderBy: { createdAt: 'desc' },
      take: 50
    });
    res.json({ success: true, message: 'Activity log retrieved', data: activity });
  } catch (error) {
    next(error);
  }
};

export const getAchievements = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const achievements = await prisma.userAchievement.findMany({
      where: { userId: req.user!.id },
      include: { achievement: true }
    });
    res.json({ success: true, message: 'Achievements retrieved', data: achievements });
  } catch (error) {
    next(error);
  }
};

export const getStatistics = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const stats = await prisma.userStatistics.findUnique({ where: { userId: req.user!.id } });
    res.json({ success: true, message: 'Statistics retrieved', data: stats });
  } catch (error) {
    next(error);
  }
};
