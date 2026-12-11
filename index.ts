import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import http from 'http';
import { Server } from 'socket.io';
import rateLimit from 'express-rate-limit';
import { PrismaClient } from '@prisma/client';
import { authRouter } from './routes/auth';
import { chatRouter } from './routes/chats';
import { authenticateSocket } from './socket';

const app = express();
const server = http.createServer(app);
const io = new Server(server, { cors: { origin: process.env.CLIENT_ORIGIN || '*' } });
export const prisma = new PrismaClient();
export { io };

app.use(cors({ origin: process.env.CLIENT_ORIGIN || '*' }));
app.use(express.json({ limit: '1mb' }));
app.get('/health', (_req, res) => res.json({ ok: true, service: 'nova-api' }));
app.use('/auth', rateLimit({ windowMs: 15 * 60 * 1000, limit: 30 }), authRouter);
app.use('/chats', chatRouter);
io.use(authenticateSocket);
io.on('connection', socket => {
  const userId = socket.data.userId as string;
  socket.join(`user:${userId}`);
  socket.on('chat:join', async (chatId: string) => {
    const member = await prisma.chatMember.findFirst({ where: { chatId, userId } });
    if (member) socket.join(`chat:${chatId}`);
  });
  socket.on('disconnect', () => undefined);
});

const port = Number(process.env.PORT || 3000);
server.listen(port, () => console.log(`Nova API listening on ${port}`));
