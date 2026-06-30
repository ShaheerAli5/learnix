import { Router } from 'express';
import * as userDataController from '../controllers/user-data.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.get('/settings', userDataController.getSettings);
router.put('/settings', userDataController.updateSettings);
router.get('/activity', userDataController.getActivity);
router.get('/achievements', userDataController.getAchievements);
router.get('/statistics', userDataController.getStatistics);

export default router;
