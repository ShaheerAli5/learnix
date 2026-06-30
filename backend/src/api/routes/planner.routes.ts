import { Router } from 'express';
import * as plannerController from '../controllers/planner.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.get('/', plannerController.getPlannerItems);
router.post('/', plannerController.createPlannerItem);
router.put('/:id', plannerController.updatePlannerItem);
router.delete('/:id', plannerController.deletePlannerItem);
router.get('/calendar', plannerController.getCalendarView);

export default router;
