import { Router } from 'express';
import authRoutes from './auth.routes';
import noteRoutes from './note.routes';
import profileRoutes from './profile.routes';
import dashboardRoutes from './dashboard.routes';
import chatRoutes from './chat.routes';
import scannerRoutes from './scanner.routes';
import pdfRoutes from './pdf.routes';
import aiRoutes from './ai.routes';
import quizRoutes from './quiz.routes';
import flashcardRoutes from './flashcard.routes';
import plannerRoutes from './planner.routes';
import notificationRoutes from './notification.routes';
import searchRoutes from './search.routes';
import userDataRoutes from './user-data.routes';
import supportRoutes from './support.routes';

const router = Router();

router.use('/auth', authRoutes);
router.use('/notes', noteRoutes);
router.use('/profile', profileRoutes);
router.use('/dashboard', dashboardRoutes);
router.use('/chat', chatRoutes);
router.use('/scanner', scannerRoutes);
router.use('/pdf', pdfRoutes);
router.use('/ai', aiRoutes);
router.use('/quiz', quizRoutes);
router.use('/flashcards', flashcardRoutes);
router.use('/planner', plannerRoutes);
router.use('/notifications', notificationRoutes);
router.use('/search', searchRoutes);
router.use('/', userDataRoutes);
router.use('/', supportRoutes);
// Add other routes...

export default router;
