import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

export interface AuthRequest extends Request {
  userId?: string;
  dogId?: string;
}

const auth = async (req: AuthRequest, res: Response, next: NextFunction) => {
  const JWT_SECRET = process.env.JWT_SECRET!;

  if (!JWT_SECRET) {
    throw new Error('JWT_SECRET is not defined in environment variables');
  }
  const authHeader = req.header('Authorization');

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ msg: 'No token, authorization denied' });
  }

  const token = authHeader.replace('Bearer ', '').trim();

  console.log(token);
  console.log(JWT_SECRET);

  try {
    const decoded = jwt.verify(token, JWT_SECRET) as { userId: string };
    req.userId = decoded.userId;

    console.log('✅ Authenticated User ID:', decoded.userId);
    next();
  } catch (err) {
    console.error('❌ Token verification failed:', err);
    res.status(401).json({ msg: 'Token is not valid' });
  }
};

export default auth;
