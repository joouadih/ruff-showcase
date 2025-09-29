import { Router, Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import User from '../models/User';

const router = Router();

router.post('/verify', async (req: Request, res: Response) => {
  const { token } = req.body;
  const JWT_SECRET = process.env.JWT_SECRET!;

  if (!JWT_SECRET) throw new Error('JWT_SECRET is not defined in environment variables');
  if (!token) return res.status(400).json({ error: 'Token is required in body' });

  try {
    const decoded = jwt.verify(token, JWT_SECRET) as { userId: string };

    const user = await User.findById(decoded.userId);
    if (!user) return res.status(404).json({ error: 'User not found' });

    return res.status(200).json({
      message: 'Token is valid',
      user: user.toJSON(),
    });
  } catch (err) {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
});

router.post('/login', async (req: Request, res: Response) => {
  const JWT_SECRET = process.env.JWT_SECRET!;
  if (!JWT_SECRET) throw new Error('JWT_SECRET is not defined in environment variables');

  try {
    const { username, password } = req.body;
    if (!username || !password)
      return res.status(400).json({ msg: 'Username and password are required' });
    if (typeof username !== 'string' || typeof password !== 'string')
      return res.status(400).json({ msg: 'Username and password must be strings' });

    const loweredUsername = username.toLowerCase();
    const user = await User.findOne({ username: loweredUsername });
    if (!user) return res.status(400).json({ msg: 'Invalid credentials - username' });

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) return res.status(400).json({ msg: 'Invalid credentials - password' });

    const token = jwt.sign({ userId: user._id }, JWT_SECRET, { expiresIn: '7d' });

    res.json({ token, user: user.toJSON() });
  } catch (err) {
    console.error('Login error:', err);
    res.status(500).json({ msg: 'Server error' });
  }
});

export default router;
