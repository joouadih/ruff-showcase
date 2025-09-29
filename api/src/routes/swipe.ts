import { Router, Response } from 'express';
import { Types } from 'mongoose';

import Swipe from '../models/Swipe';
import Dog from '../models/Dog';

import auth, { AuthRequest } from '../middleware/auth';
import User from '../models/User';

const router = Router();

// POST /swipe/nearby
router.post('/nearby', auth, async (req: AuthRequest, res) => {
  try {
    const { lat, lng } = req.body;
    const latitude = parseFloat(lat);
    const longitude = parseFloat(lng);

    const LIMIT = 50;

    // Validate latitude/longitude
    if (
      isNaN(latitude) ||
      isNaN(longitude) ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180
    ) {
      return res.status(400).json({ msg: 'Invalid latitude or longitude' });
    }

    const swipedDogIds = await Swipe.find({ user: req.userId }).distinct('dog');

    // Progressive geohash precisions (smaller → larger area)
    const precisions = [7, 5, 3, 2];
    const seenIds = new Set<string>();
    let nearbyDogs: any[] = [];

    for (const precision of precisions) {
      const hashPrefix = require('ngeohash').encode(latitude, longitude, precision);

      const dogs = await Dog.find({
        owner: { $ne: req.userId },
        _id: { $nin: swipedDogIds },
        geohash: { $regex: `^${hashPrefix}` },
      }).lean();

      for (const dog of dogs) {
        const id = dog._id.toString();
        if (!seenIds.has(id)) {
          seenIds.add(id);
          nearbyDogs.push(dog);
        }
      }

      if (nearbyDogs.length >= LIMIT) break;
    }

    // Fallback to global search
    if (nearbyDogs.length === 0) {
      nearbyDogs = await Dog.find({
        owner: { $ne: req.userId },
        _id: { $nin: swipedDogIds },
        location: { $exists: true },
      })
        .select('-swipesRight -swipesLeft -__v')
        .lean();
    }

    // Sort by approximate distance
    nearbyDogs.sort((a, b) => {
      const [lngA, latA] = a.location?.coordinates || [0, 0];
      const [lngB, latB] = b.location?.coordinates || [0, 0];
      return (
        Math.hypot(latA - latitude, lngA - longitude) -
        Math.hypot(latB - latitude, lngB - longitude)
      );
    });

    return res.json(nearbyDogs.slice(0, LIMIT));
  } catch (err) {
    console.error('Nearby dogs error:', err);
    return res.status(500).json({ msg: 'Server error' });
  }
});

// POST /swipe/:dogId
router.post('/:dogId', auth, async (req: AuthRequest, res: Response) => {
  const userId = req.userId; // authenticated user
  const targetDogId = req.params.dogId;
  const { like } = req.body; // true = right/like, false = left/dislike

  if (!Types.ObjectId.isValid(targetDogId)) {
    return res.status(400).json({ msg: 'Invalid dog ID' });
  }

  if (typeof like !== 'boolean') {
    return res.status(400).json({ msg: '"like" must be a boolean' });
  }

  try {
    const user = await User.findById(userId);
    const targetDog = await Dog.findById(targetDogId);

    if (!user || !targetDog) {
      return res.status(404).json({ msg: 'User or Dog not found' });
    }

    if (user.role !== 'buyer' && user.role !== 'owner') {
      return res.status(403).json({ msg: 'Only buyers or owners can swipe' });
    }

    let swipe = await Swipe.findOne({ user: userId, dog: targetDogId });

    if (!swipe) {
      swipe = new Swipe({
        user: userId,
        dog: targetDogId,
        direction: like ? 'right' : 'left',
      });
      await swipe.save();

      return res.status(201).json({
        msg: like ? `You liked dog ${targetDog.name}` : `You disliked dog ${targetDog.name}`,
      });
    }

    const newDirection = like ? 'right' : 'left';

    if (swipe.direction === newDirection) {
      // User is repeating
      return res.status(422).json({
        msg: `You already ${like ? 'liked' : 'disliked'} dog ${targetDog.name}`,
      });
    }

    // Update swipe direction
    swipe.direction = newDirection;
    swipe.timestamp = new Date();
    await swipe.save();

    return res.json({
      msg: like
        ? `You changed your swipe to like dog ${targetDog.name}`
        : `You changed your swipe to dislike dog ${targetDog.name}`,
    });
  } catch (err) {
    console.error('Swipe error:', err);
    return res.status(500).json({ msg: 'Server error' });
  }
});

export default router;
