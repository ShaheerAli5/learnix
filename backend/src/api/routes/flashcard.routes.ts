import { Router } from 'express';
import * as flashcardController from '../controllers/flashcard.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.get('/', flashcardController.getFlashcards);
router.post('/', flashcardController.createFlashcard);
router.put('/:id', flashcardController.updateFlashcard);
router.delete('/:id', flashcardController.deleteFlashcard);
router.put('/:id/favorite', flashcardController.toggleFavorite);
router.put('/:id/mastered', flashcardController.toggleMastered);

export default router;
