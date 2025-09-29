import mongoose from 'mongoose';
import User from '../models/User';
import Dog from '../models/Dog';
import Swipe from '../models/Swipe';
import { createMockUsers, createMockDogs } from './mock';

const DATABASE_NAME = 'ruff';
const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/' + DATABASE_NAME;

const connectAndPrepareDatabase = async () => {
  try {
    await mongoose.connect(MONGO_URI);
    console.log('✅ Connected to MongoDB');

    await User.init();
    await Dog.init();
    await Swipe.init();

    console.log('✅ DB indexes ensured');
  } catch (err) {
    console.error('❌ Failed DB connection/init', err);
    process.exit(1);
  }
};

// Prepare & Populate
export const populateDatabase = async () => {
  await connectAndPrepareDatabase();

  const userCount = await User.countDocuments();
  if (userCount > 0) {
    console.log('Database already has data, skipping mock population.');
    return;
  }

  const users = await createMockUsers();

  const owners = users.filter((u) => u.role === 'owner');
  if (owners.length === 0) return;

  const totalDogs = 20;
  const dogsPerOwner = Math.ceil(totalDogs / owners.length);

  for (const owner of owners) {
    console.log(`Generating ${dogsPerOwner} dogs for ${owner.username}...`);
    await createMockDogs(owner._id, dogsPerOwner);
  }

  console.log('✅ Mock data created');
};
