import { Router } from 'express';
import * as supportController from '../controllers/support.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.post('/feedback', supportController.sendFeedback);
router.post('/report', supportController.reportBug);
router.get('/subscription', supportController.getSubscription);
router.post('/subscription/verify', supportController.verifySubscription);

export default router;
