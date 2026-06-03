import mongoose from 'mongoose';

const busSchema = new mongoose.Schema(
  {
    busNumber: { type: String, required: true, unique: true },
    driver: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    currentRoute: { type: mongoose.Schema.Types.ObjectId, ref: 'Route' },
    capacity: { type: Number, default: 40 },
    status: { type: String, default: 'Idle' },
    schedule: { type: [String], default: [] },
    currentLocation: {
      latitude: { type: Number, default: 0 },
      longitude: { type: Number, default: 0 },
    },
  },
  { timestamps: true }
);

export const Bus = mongoose.model('Bus', busSchema);
