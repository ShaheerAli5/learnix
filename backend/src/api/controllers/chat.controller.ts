import { Response, NextFunction } from 'express';
import { AuthRequest } from '../../middleware/auth.middleware';
import { PrismaClient } from '@prisma/client';
import { AppError } from '../../middleware/error.middleware';

const prisma = new PrismaClient();

export const createChat = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const { title } = req.body;
    const chat = await prisma.chat.create({
      data: { title, userId: req.user!.id }
    });
    res.status(201).json({ success: true, message: 'Chat created', data: chat });
  } catch (error) {
    next(error);
  }
};

export const getChats = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const chats = await prisma.chat.findMany({
      where: { userId: req.user!.id },
      orderBy: [{ isPinned: 'desc' }, { updatedAt: 'desc' }]
    });
    res.json({ success: true, message: 'Chats retrieved', data: chats });
  } catch (error) {
    next(error);
  }
};

export const getChatDetail = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const chat = await prisma.chat.findUnique({
      where: { id: req.params.id },
      include: { messages: { orderBy: { createdAt: 'asc' } } }
    });
    if (!chat) throw new AppError('Chat not found', 404);
    res.json({ success: true, message: 'Chat detail retrieved', data: chat });
  } catch (error) {
    next(error);
  }
};

export const sendMessage = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const { content } = req.body;
    const chatId = req.params.id;

    // Save user message
    const userMessage = await prisma.message.create({
      data: { chatId, role: 'user', content }
    });

    // TODO: Integrate with AI service (OpenAI, Gemini, etc.)
    // For now, return a placeholder AI response
    const assistantMessage = await prisma.message.create({
      data: { chatId, role: 'assistant', content: `AI response to: ${content}` }
    });

    await prisma.chat.update({
      where: { id: chatId },
      data: { updatedAt: new Date() }
    });

    res.json({
      success: true,
      message: 'Message sent',
      data: { userMessage, assistantMessage }
    });
  } catch (error) {
    next(error);
  }
};

export const renameChat = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const chat = await prisma.chat.update({
      where: { id: req.params.id },
      data: { title: req.body.title }
    });
    res.json({ success: true, message: 'Chat renamed', data: chat });
  } catch (error) {
    next(error);
  }
};

export const deleteChat = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    await prisma.message.deleteMany({ where: { chatId: req.params.id } });
    await prisma.chat.delete({ where: { id: req.params.id } });
    res.json({ success: true, message: 'Chat deleted', data: null });
  } catch (error) {
    next(error);
  }
};

export const searchChats = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const query = req.query.q as string;
    const chats = await prisma.chat.findMany({
      where: {
        userId: req.user!.id,
        title: { contains: query, mode: 'insensitive' }
      }
    });
    res.json({ success: true, message: 'Chats searched', data: chats });
  } catch (error) {
    next(error);
  }
};

export const pinChat = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const chat = await prisma.chat.update({
      where: { id: req.params.id },
      data: { isPinned: true }
    });
    res.json({ success: true, message: 'Chat pinned', data: chat });
  } catch (error) {
    next(error);
  }
};

export const unpinChat = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const chat = await prisma.chat.update({
      where: { id: req.params.id },
      data: { isPinned: false }
    });
    res.json({ success: true, message: 'Chat unpinned', data: chat });
  } catch (error) {
    next(error);
  }
};

export const deleteMessage = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    await prisma.message.delete({ where: { id: req.params.id } });
    res.json({ success: true, message: 'Message deleted', data: null });
  } catch (error) {
    next(error);
  }
};
