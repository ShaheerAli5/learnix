import { Router } from 'express';
import * as chatController from '../controllers/chat.controller';
import { authenticate } from '../../middleware/auth.middleware';

const router = Router();

router.use(authenticate);

router.post('/', chatController.createChat);
router.get('/', chatController.getChats);
router.get('/search', chatController.searchChats);
router.get('/:id', chatController.getChatDetail);
router.post('/:id/message', chatController.sendMessage);
router.put('/:id', chatController.renameChat);
router.delete('/:id', chatController.deleteChat);
router.put('/:id/pin', chatController.pinChat);
router.put('/:id/unpin', chatController.unpinChat);
router.delete('/message/:id', chatController.deleteMessage);

export default router;
