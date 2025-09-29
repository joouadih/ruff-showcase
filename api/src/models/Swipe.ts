import mongoose, { Document, Schema, Types } from 'mongoose';

export interface ISwipe extends Document {
  user: Types.ObjectId; // who swiped
  dog: Types.ObjectId; // which dog was swiped on
  direction: 'right' | 'left';
  timestamp: Date;
}

const SwipeSchema = new Schema<ISwipe>({
  user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  dog: { type: Schema.Types.ObjectId, ref: 'Dog', required: true },
  direction: { type: String, enum: ['right', 'left'], required: true },
  timestamp: { type: Date, default: Date.now },
});

// You can add compound indexes for faster queries
SwipeSchema.index({ user: 1, dog: 1 }, { unique: true });

export default mongoose.model<ISwipe>('Swipe', SwipeSchema);
