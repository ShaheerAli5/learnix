import { Request, Response, NextFunction } from 'express';
import { auth } from '../config/firebase';
import { AppError } from './error.middleware';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export interface AuthRequest extends Request {
  user?: {
    id: string;
    email: string;
    name?: string;
  };
}

export const authenticate = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new AppError('Unauthorized: No token provided', 401);
    }

    const idToken = authHeader.split('Bearer ')[1];
    const decodedToken = await auth.verifyIdToken(idToken);

    // Check if user exists in PostgreSQL, if not create them
    let user = await prisma.user.findUnique({
      where: { id: decodedToken.uid },
    });

    if (!user) {
      user = await prisma.user.create({
        data: {
          id: decodedToken.uid,
          email: decodedToken.email || '',
          name: decodedToken.name || '',
          avatarUrl: decodedToken.picture || '',
        },
      });

      // Initialize settings and statistics for new user
      await prisma.userSettings.create({
        data: { userId: user.id }
      });

      await prisma.userStatistics.create({
        data: { userId: user.id }
      });
    }

    req.user = {
      id: user.id,
      email: user.email,
      name: user.name || undefined,
    };

    next();
  } catch (error: any) {
    next(new AppError(error.message || 'Unauthorized', 401));
  }
};
