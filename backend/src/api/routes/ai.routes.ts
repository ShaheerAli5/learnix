import { Router } from 'express';
import * as aiController from '../controllers/ai.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.post('/chat', aiController.generalAIChat);
router.post('/summarize', aiController.summarizeText);
router.post('/translate', aiController.translateText);
router.post('/homework', aiController.homeworkHelper);
router.post('/notes', aiController.generateNotes);
router.post('/quiz', aiController.generateQuiz);
router.post('/flashcards', aiController.generateFlashcards);
router.post('/explain', aiController.explainAnswer);

export default router;
