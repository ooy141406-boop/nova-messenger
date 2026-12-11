import { Router } from 'express';
import { z } from 'zod';
import { prisma, io } from '../index';
import { requireAuth, AuthedRequest } from '../middleware/auth';

export const chatRouter = Router();
chatRouter.use(requireAuth);

chatRouter.get('/', async (req: AuthedRequest, res) => {
  const chats = await prisma.chat.findMany({
    where: { members: { some: { userId: req.userId! } } },
    include: { members: { include: { user: { select: { id: true, email: true, displayName: true } } } },
      messages: { orderBy: { createdAt: 'desc' }, take: 1 } },
    orderBy: { createdAt: 'desc' }
  });
  res.json(chats);
});

chatRouter.post('/', async (req: AuthedRequest, res) => {
  const parsed = z.object({ memberIds: z.array(z.string()).min(1).max(100), title: z.string().max(100).optional(), kind: z.enum(['DIRECT','GROUP','CHANNEL']).default('DIRECT') }).safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: 'اطلاعات گفتگو نامعتبر است.' });
  const ids = [...new Set([req.userId!, ...parsed.data.memberIds])];
  const chat = await prisma.chat.create({ data: {
    title: parsed.data.title, kind: parsed.data.kind,
    members: { create: ids.map(userId => ({ userId, role: userId === req.userId ? 'owner' : 'member' })) }
  }});
  res.status(201).json(chat);
});

chatRouter.get('/:chatId/messages', async (req: AuthedRequest, res) => {
  const member = await prisma.chatMember.findFirst({ where: { chatId: req.params.chatId, userId: req.userId! } });
  if (!member) return res.status(403).json({ error: 'دسترسی ندارید.' });
  const messages = await prisma.message.findMany({ where: { chatId: req.params.chatId, deletedAt: null }, orderBy: { createdAt: 'asc' }, take: 100 });
  res.json(messages);
});

chatRouter.post('/:chatId/messages', async (req: AuthedRequest, res) => {
  const parsed = z.object({ body: z.string().min(1).max(10000) }).safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: 'متن پیام نامعتبر است.' });
  const member = await prisma.chatMember.findFirst({ where: { chatId: req.params.chatId, userId: req.userId! } });
  if (!member) return res.status(403).json({ error: 'دسترسی ندارید.' });
  const message = await prisma.message.create({ data: { chatId: req.params.chatId, senderId: req.userId!, body: parsed.data.body } });
  io.to(`chat:${req.params.chatId}`).emit('message:new', message);
  res.status(201).json(message);
});
