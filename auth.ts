import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
export interface AuthedRequest extends Request { userId?: string }
export function requireAuth(req: AuthedRequest, res: Response, next: NextFunction) {
  const token = req.headers.authorization?.replace(/^Bearer\s+/i, '');
  if (!token || !process.env.JWT_SECRET) return res.status(401).json({ error: 'ورود لازم است.' });
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET) as jwt.JwtPayload;
    if (!payload.sub) return res.status(401).json({ error: 'توکن نامعتبر است.' });
    req.userId = payload.sub;
    next();
  } catch { return res.status(401).json({ error: 'نشست نامعتبر یا منقضی شده است.' }); }
}
