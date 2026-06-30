import { Router } from 'express';
import * as quizController from '../controllers/quiz.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.get('/categories', quizController.getCategories);
router.post('/generate', quizController.generateQuiz);
router.post('/start', quizController.startQuiz);
router.post('/submit', quizController.submitQuiz);
router.get('/result/:id', quizController.getQuizResult);
router.get('/history', quizController.getQuizHistory);
router.get('/leaderboard', quizController.getLeaderboard);

export default router;
