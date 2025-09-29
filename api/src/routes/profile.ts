import { Router, Response } from 'express';
import User from '../models/User';
import Dog from '../models/Dog';

const router = Router();

// GET /profile/:userId
router.get('/:userId', async (req, res) => {
  const user = await User.findById(req.params.userId);
  if (!user) return res.status(404).json({ msg: 'User not found' });

  const dogs = await Dog.find({ owner: user._id });

  res.json({
    user: {
      _id: user._id,
      username: user.username,
      type: user.type,
      bio: user.bio,
      headerImage: user.headerImage,
      profileImage: user.profileImage,
      isCertified: user.isCertified,
    },
    dogs,
  });
});

export default router;
