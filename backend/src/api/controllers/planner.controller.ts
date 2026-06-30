import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export const getPlannerItems = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const items = await prisma.plannerItem.findMany({ where: { userId: req.user!.id } });
    res.json({ success: true, message: 'Planner items retrieved', data: items });
  } catch (error) {
    next(error);
  }
};

export const createPlannerItem = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const item = await prisma.plannerItem.create({
      data: { ...req.body, userId: req.user!.id }
    });
    res.status(201).json({ success: true, message: 'Planner item created', data: item });
  } catch (error) {
    next(error);
  }
};

export const updatePlannerItem = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const item = await prisma.plannerItem.update({
      where: { id: req.params.id },
      data: req.body
    });
    res.json({ success: true, message: 'Planner item updated', data: item });
  } catch (error) {
    next(error);
  }
};

export const deletePlannerItem = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    await prisma.plannerItem.delete({ where: { id: req.params.id } });
    res.json({ success: true, message: 'Planner item deleted', data: null });
  } catch (error) {
    next(error);
  }
};

export const getCalendarView = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    // Similar to getPlannerItems but maybe grouped by date
    const items = await prisma.plannerItem.findMany({ where: { userId: req.user!.id } });
    res.json({ success: true, message: 'Calendar data retrieved', data: items });
  } catch (error) {
    next(error);
  }
};
