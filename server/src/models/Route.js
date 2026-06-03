import mongoose from 'mongoose';

const routeSchema = new mongoose.Schema(
  {
    routeName: { type: String, required: true },
    startLocation: { type: String, required: true },
    endLocation: { type: String, required: true },
    stops: { type: [String], default: [] },
    estimatedTime: { type: Number, default: 0 },
    assignedBus: { type: mongoose.Schema.Types.ObjectId, ref: 'Bus' },
  },
  { timestamps: true }
);

export const Route = mongoose.model('Route', routeSchema);
