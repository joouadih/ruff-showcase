import { Router, Response } from 'express';
import Dog from '../models/Dog';
import User from '../models/User';
import auth, { AuthRequest } from '../middleware/auth';
import { storeImage } from '../utility/storeImage';

const router = Router();

/**
 * Creates a dog profile
 */
router.post('/', auth, async (req: AuthRequest, res: Response) => {
  try {
    const { name, profileImage, attributes, breed, location } = req.body;

    if (!name || !profileImage || !breed) {
      return res.status(400).json({ msg: 'Dog name, breed, and profile image are required' });
    }

    if (!Array.isArray(attributes) || !attributes.every((attr) => typeof attr === 'string')) {
      return res.status(400).json({ msg: 'Attributes must be an array of strings' });
    }

    if (location) {
      if (typeof location.lat !== 'number' || typeof location.lng !== 'number') {
        return res.status(400).json({ msg: 'Invalid location coordinates' });
      }
    }

    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({ msg: 'User not found' });
    }

    if (user.role === 'buyer') {
      return res.status(403).json({ msg: 'Buyers cannot create dogs' });
    }

    const geoLocation = location
      ? {
          type: 'Point',
          coordinates: [location.lng, location.lat], // GeoJSON [lng, lat]
        }
      : undefined;

    const urlImage = storeImage(profileImage);

    const newDog = new Dog({
      name,
      profileImage: urlImage,
      attributes,
      breed,
      location: geoLocation,
      owner: user._id,
    });

    await newDog.save();

    const cleanedDog = {
      name: newDog.name,
      profileImage: newDog.profileImage,
      attributes: newDog.attributes,
      breed: newDog.breed,
      location: newDog.location,
      owner: newDog.owner.toString(),
    };

    res.status(201).json(cleanedDog);
  } catch (err) {
    console.error('Dog creation error:', err);
    res.status(500).json({ msg: 'Server error' });
  }
});

export default router;
