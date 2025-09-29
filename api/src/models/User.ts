import mongoose, { Document, Schema } from 'mongoose';
import bcrypt from 'bcryptjs';

export type UserType = 'Private' | 'Shelter' | 'Business' | 'Buyer';
export type UserRole = 'buyer' | 'owner';

export interface IUser extends Document {
  username: string;
  password: string;
  bio?: string;
  profileImage?: string;
  headerImage?: string;
  type: UserType;
  role: UserRole;
  isCertified: boolean;
}

const UserSchema = new Schema<IUser>(
  {
    username: { type: String, required: true, unique: true, lowercase: true },
    password: { type: String, required: true },
    bio: { type: String },
    profileImage: { type: String },
    headerImage: { type: String },
    type: { type: String, enum: ['Private', 'Shelter', 'Business', 'Buyer'], required: true },
    role: { type: String, enum: ['buyer', 'owner'], default: 'buyer' },
    isCertified: { type: Boolean, default: false },
  },
  {
    toJSON: {
      transform(doc, ret) {
        delete ret.password; // always remove password
        delete ret.__v; // remove __v from JSON output
        return ret;
      },
    },
  }
);

// Hash password
UserSchema.pre('save', async function (next) {
  const user = this as IUser;

  if (!user.isModified('password')) return next(); // only hash if changed

  try {
    const salt = await bcrypt.genSalt(10);
    user.password = await bcrypt.hash(user.password, salt);
    next();
  } catch (err) {
    next(err as Error);
  }
});

// Enforce profile image/bio for buyers
UserSchema.pre('save', function (next) {
  if (this.role === 'buyer') {
    if (!this.bio || !this.profileImage) {
      return next(new Error('Buyers must have bio and profile image.'));
    }
  }
  next();
});

export default mongoose.model<IUser>('User', UserSchema);
