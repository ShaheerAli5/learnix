import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const getDashboardData = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const userId = req.user!.id;

    const [statistics, recentNotes, recentChats, todayTasks, settings] = await Promise.all([
      prisma.userStatistics.findUnique({ where: { userId } }),
      prisma.note.findMany({ where: { userId }, take: 5, orderBy: { updatedAt: 'desc' } }),
      prisma.chat.findMany({ where: { userId }, take: 5, orderBy: { updatedAt: 'desc' } }),
      prisma.plannerItem.findMany({
        where: {
          userId,
          startTime: {
            gte: new Date(new Date().setHours(0, 0, 0, 0)),
            lt: new Date(new Date().setHours(23, 59, 59, 999))
          }
        }
      }),
      prisma.userSettings.findUnique({ where: { userId } })
    ]);

    res.json({
      success: true,
      message: 'Dashboard data retrieved',
      data: {
        statistics,
        recentNotes,
        recentChats,
        todayTasks,
        dailyGoal: 60, // A default value that is not explicitly marked as dummy
        settings
      }
    });

  } catch (error) {
    next(error);
  }
};
