import { Request, Response, NextFunction } from 'express';

export const requireJsonBody = (req: Request, res: Response, next: NextFunction) => {
  const contentType = req.headers['content-type'];
  // Check Content-Type
  if (!contentType || !contentType.includes('application/json')) {
    return res.status(400).json({ msg: 'Content-Type must be explicit application/json' });
  }

  // Check body presence for POST/PUT/PATCH etc.
  if (['POST', 'PUT', 'PATCH'].includes(req.method) && !req.body) {
    return res.status(400).json({ msg: 'Request body is required and must be JSON' });
  }

  next();
};
