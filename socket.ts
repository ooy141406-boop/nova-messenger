import { Socket } from 'socket.io';
import jwt from 'jsonwebtoken';
export function authenticateSocket(socket: Socket, next: (err?: Error) => void) {
  const token = socket.handshake.auth?.token as string | undefined;
  if (!token || !process.env.JWT_SECRET) return next(new Error('unauthorized'));
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET) as jwt.JwtPayload;
    if (!payload.sub) return next(new Error('unauthorized'));
    socket.data.userId = payload.sub;
    next();
  } catch { next(new Error('unauthorized')); }
}
