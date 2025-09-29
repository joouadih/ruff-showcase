import mongoose, { Document, Schema, Types } from 'mongoose';

export interface GeoPoint {
  type: 'Point';
  coordinates: [number, number]; // [lng, lat]
}

export interface IDog extends Document {
  name: string;
  profileImage: string;
  attributes: string[];
  breed: string;
  owner: Types.ObjectId;
  location?: GeoPoint;
  geohash: { type: String; index: true };
}

const DogSchema = new Schema<IDog>({
  name: { type: String, required: true },
  profileImage: { type: String, required: true },
  attributes: {
    type: [String],
    required: true,
  },
  breed: {
    type: String,
    required: true,
  },
  owner: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  location: {
    type: {
      type: String,
      enum: ['Point'],
      required: false,
      default: 'Point',
    },
    coordinates: {
      type: [Number], // Array of numbers: [lng, lat]
      required: false,
      index: '2dsphere',
      validate: {
        validator: function (coords: number[]) {
          return coords.length === 2;
        },
        message: 'Coordinates must be an array of [lng, lat]',
      },
    },
  },
  geohash: { type: String, index: true },
});

// Ensure geohash is set before save
DogSchema.pre('save', function (next) {
  if (this.location?.coordinates) {
    const [lng, lat] = this.location.coordinates;
    this.geohash = require('ngeohash').encode(lat, lng, 7); // 7 = ~150m precision
  }
  next();
});

// 2dsphere index for geo queries
DogSchema.index({ location: '2dsphere' });

export default mongoose.model<IDog>('Dog', DogSchema);
