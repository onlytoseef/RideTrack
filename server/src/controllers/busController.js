import { Bus } from '../models/Bus.js';
import { LiveLocation } from '../models/LiveLocation.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendResponse } from '../utils/response.js';

export const getBuses = asyncHandler(async (req, res) => {
  const buses = await Bus.find().populate('driver currentRoute');
  return sendResponse(res, 200, buses, 'Buses loaded');
});

export const getNearbyBuses = asyncHandler(async (req, res) => {
  const buses = await Bus.find().populate('driver currentRoute');
  return sendResponse(res, 200, buses, 'Nearby buses loaded');
});

export const getBusLive = asyncHandler(async (req, res) => {
  const live = await LiveLocation.findOne({ bus: req.params.id }).sort({ updatedAt: -1 });
  if (!live) {
    return res.status(404).json({ message: 'Live location not found' });
  }
  return sendResponse(res, 200, live, 'Live location loaded');
});
