import { Router } from 'express';
import * as scannerController from '../controllers/scanner.controller';
import { authenticate } from '../../middleware/auth.middleware';
import multer from 'multer';

const router = Router();
const upload = multer({ dest: 'uploads/' });

router.use(authenticate);

router.post('/upload', upload.single('image'), scannerController.uploadImage);
router.post('/ocr', scannerController.performOCR);
router.post('/summarize', scannerController.summarizeOCR);
router.post('/translate', scannerController.translateOCR);
router.post('/quiz', scannerController.generateQuizFromOCR);
router.post('/flashcards', scannerController.generateFlashcardsFromOCR);

export default router;
