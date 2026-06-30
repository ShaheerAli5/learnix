import { Router } from 'express';
import * as pdfController from '../controllers/pdf.controller';
import { authenticate } from '../../middleware/auth.middleware';
import multer from 'multer';

const router = Router();
const upload = multer({ dest: 'uploads/pdf/' });

router.use(authenticate);

router.post('/upload', upload.single('pdf'), pdfController.uploadPDF);
router.get('/', pdfController.listPDFs);
router.get('/:id', pdfController.getPDFById);
router.delete('/:id', pdfController.deletePDF);

router.post('/summary', pdfController.summarizePDF);
router.post('/chat', pdfController.chatWithPDF);
router.post('/quiz', pdfController.generateQuizFromPDF);
router.post('/flashcards', pdfController.generateFlashcardsFromPDF);

export default router;
