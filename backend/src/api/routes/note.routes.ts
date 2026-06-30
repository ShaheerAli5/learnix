import { Router } from 'express';
import * as noteController from '../controllers/note.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.post('/', noteController.createNote);
router.get('/', noteController.getNotes);
router.get('/search', noteController.searchNotes);
router.get('/:id', noteController.getNoteById);
router.put('/:id', noteController.updateNote);
router.delete('/:id', noteController.deleteNote);
router.put('/:id/favorite', noteController.toggleFavorite);
router.put('/:id/pin', noteController.togglePin);

export default router;
