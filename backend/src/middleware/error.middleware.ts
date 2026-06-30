import { Request, Response, NextFunction } from 'express';
import { logger } from '../utils/logger';

export class AppError extends Error {
  statusCode: number;
  errors: any[];

  constructor(message: string, statusCode: number, errors: any[] = []) {
    super(message);
    this.statusCode = statusCode;
    this.errors = errors;
    Error.captureStackTrace(this, this.constructor);
  }
}

export const errorHandler = (
  err: any,
  req: Request,
  res: Response,
  next: NextFunction
) => {
  let statusCode = err.statusCode || 500;
  let message = err.message || 'Internal Server Error';
  let errors = err.errors || [];

  // Handle Firebase Auth Errors
  if (err.code && err.code.startsWith('auth/')) {
    statusCode = 401;
    switch (err.code) {
      case 'auth/user-not-found':
        message = 'User does not exist.';
        break;
      case 'auth/wrong-password':
        message = 'Incorrect password.';
        break;
      case 'auth/invalid-email':
        message = 'Invalid email address.';
        break;
      case 'auth/user-disabled':
        message = 'Account has been disabled.';
        break;
      case 'auth/too-many-requests':
        message = 'Too many login attempts. Please try again later.';
        break;
      case 'auth/email-already-in-use':
        statusCode = 409;
        message = 'Email is already in use.';
        break;
      case 'auth/weak-password':
        statusCode = 400;
        message = 'Password is too weak.';
        break;
      default:
        message = err.message;
    }
  }

  logger.error(`${statusCode} - ${message} - ${req.originalUrl} - ${req.method} - ${req.ip}`);

  res.status(statusCode).json({
    success: false,
    message,
    errors,
    stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
  });
};
