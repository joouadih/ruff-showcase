import express from 'express';
import { requireJsonBody } from './middleware/json';

import profileRoutes from './routes/profile';
import dogRoutes from './routes/dog';
import authRoutes from './routes/auth';
import swipeRoutes from './routes/swipe';

import path from 'path';

const app = express();

app.use(express.json());

// Image Upload
//
app.use(express.json({ limit: '20mb' }));
app.use(require('express-fileupload')());

// Serve static files
app.use('/uploads', express.static(path.join(__dirname, '..', 'public/uploads')));

// Use 'requireJsonBody' to require JSON, even as header
//
app.use('/api/profile', requireJsonBody, profileRoutes);
app.use('/api/auth', requireJsonBody, authRoutes);
app.use('/api/dog', requireJsonBody, dogRoutes);
app.use('/api/swipe', requireJsonBody, swipeRoutes);

export default app;
