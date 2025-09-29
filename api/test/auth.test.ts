import request from 'supertest';
import app from '../src/app';
import mongoose from 'mongoose';
import User from '../src/models/User';

beforeAll(async () => {
  await mongoose.connect('mongodb://localhost:27017/bark');
});

afterAll(async () => {
  await mongoose.connection.db.dropDatabase();
  await mongoose.disconnect();
});

describe('Auth', () => {
  it('should login or register a user', async () => {
    const res = await request(app).post('/api/auth/login').send({
      username: 'testuser',
      bio: 'I love pizza',
    });

    expect(res.statusCode).toBe(200);
    expect(res.body.token).toBeDefined();
    expect(res.body.user.username).toBe('testuser');
  });
});
