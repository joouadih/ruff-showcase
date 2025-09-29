import axios from 'axios';
import User from '../models/User';
import Dog from '../models/Dog';
import { random as randomPetName } from 'pet-names';

// Helper to sleep
const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

// Fetch random dog from Dog CEO
const fetchRandomDog = async () => {
  const res = await axios.get('https://dog.ceo/api/breeds/image/random');
  const imageUrl: string = res.data.message;
  const breedMatch = imageUrl.match(/breeds\/([^/]+)\//);
  const breed = breedMatch ? breedMatch[1] : 'Unknown';
  return { imageUrl, breed };
};

// Create mock users
export const createMockUsers = async () => {
  const usersData = [
    {
      username: 'kennelOwner1',
      password: 'password123',
      bio: 'We love dogs!',
      profileImage: 'https://picsum.photos/300',
      headerImage: 'https://picsum.photos/600',
      type: 'Business',
      role: 'owner',
      isCertified: true,
    },
    {
      username: 'kennelOwner2',
      password: 'password123',
      bio: 'Dogs are life!',
      profileImage: 'https://picsum.photos/300',
      headerImage: 'https://picsum.photos/600',
      type: 'Business',
      role: 'owner',
      isCertified: true,
    },
    {
      username: 'buyer1',
      password: 'password123',
      bio: 'Looking for a furry friend!',
      profileImage: 'https://picsum.photos/300',
      headerImage: 'https://picsum.photos/600',
      type: 'Buyer',
      role: 'buyer',
      isCertified: false,
    },
    {
      username: 'kennelOwner3',
      password: 'password123',
      bio: 'Puppies all day!',
      profileImage: 'https://picsum.photos/300',
      headerImage: 'https://picsum.photos/600',
      type: 'Business',
      role: 'owner',
      isCertified: true,
    },
  ];

  const savedUsers = [];
  for (const u of usersData) {
    const user = new User(u);
    const saved = await user.save();
    savedUsers.push(saved);
  }
  return savedUsers;
};

// Generate dogs for an owner with throttling
export const createMockDogs = async (ownerId: string, totalCount = 20) => {
  const dogs = [];
  let generated = 0;

  while (generated < totalCount) {
    const batchCount = Math.min(5, totalCount - generated); // 5 per batch
    for (let i = 0; i < batchCount; i++) {
      const { imageUrl, breed } = await fetchRandomDog();
      const dogName = randomPetName();

      const dog = new Dog({
        name: `${dogName} (${breed.charAt(0).toUpperCase()})`,
        profileImage: imageUrl,
        breed: breed,
        attributes: ['Brown', 'Kind'],
        owner: ownerId,
        location: {
          type: 'Point',
          coordinates: [-73.935242, 40.73061], // Example NYC
        },
      });

      const savedDog = await dog.save();
      dogs.push(savedDog);
      generated++;
    }

    if (generated < totalCount) {
      console.log(`Batch complete. Sleeping 20 seconds to avoid API throttling...`);
      await sleep(20000); // wait 20 seconds before next batch
    }
  }

  return dogs;
};
