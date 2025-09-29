import app from '../src/app';
import request from 'supertest';
import mongoose from 'mongoose';
import User from '../src/models/User';

let token: string;
let user1: any;
let user2: any;

beforeAll(async () => {
  await mongoose.connect('mongodb://localhost:27017/tinder-test');

  const res1 = await request(app).post('/api/auth/login').send({ username: 'user1' });
  const res2 = await request(app).post('/api/auth/login').send({ username: 'user2' });

  token = res1.body.token;
  user1 = res1.body.user;
  user2 = res2.body.user;
});

afterAll(async () => {
  await mongoose.connection.db.dropDatabase();
  await mongoose.disconnect();
});

describe('Swipes', () => {
  it('should swipe right on user2', async () => {
    const res = await request(app)
      .post(`/api/swipe/right/${user2._id}`)
      .set('Authorization', `Bearer ${token}`);

    expect(res.statusCode).toBe(200);
    expect(res.body.msg).toContain('Swiped right');
  });

  it('should get swipe candidates', async () => {
    const res = await request(app)
      .get('/api/swipe/candidates')
      .set('Authorization', `Bearer ${token}`);

    expect(res.statusCode).toBe(200);
    expect(res.body).toEqual([]);
  });
});
