import { Bus } from '../models/Bus.js';
import { LiveLocation } from '../models/LiveLocation.js';
import { Trip } from '../models/Trip.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendResponse } from '../utils/response.js';

export const startTrip = asyncHandler(async (req, res) => {
  const { busId, routeId } = req.body;
  if (!busId || !routeId) {
    return res.status(400).json({ message: 'Missing busId or routeId' });
  }

  const trip = await Trip.create({
    bus: busId,
    driver: req.user.id,
    route: routeId,
    tripStatus: 'active',
  });

  req.app.get('io')?.emit('trip:started', { tripId: trip._id, busId, routeId });
  return sendResponse(res, 201, trip, 'Trip started');
});

export const stopTrip = asyncHandler(async (req, res) => {
  const { tripId } = req.body;
  if (!tripId) {
    return res.status(400).json({ message: 'Missing tripId' });
  }

  const trip = await Trip.findByIdAndUpdate(
    tripId,
    { tripStatus: 'completed', endedAt: new Date() },
    { new: true }
  );

  if (!trip) {
    return res.status(404).json({ message: 'Trip not found' });
  }

  req.app.get('io')?.emit('trip:ended', { tripId: trip._id });
  return sendResponse(res, 200, trip, 'Trip ended');
});

export const updateLocation = asyncHandler(async (req, res) => {
  const { busId, latitude, longitude, speed, heading } = req.body;
  if (!busId || latitude == null || longitude == null) {
    return res.status(400).json({ message: 'Missing location data' });
  }

  const live = await LiveLocation.findOneAndUpdate(
    { bus: busId },
    { latitude, longitude, speed, heading, updatedAt: new Date() },
    { upsert: true, new: true }
  );

  await Bus.findByIdAndUpdate(busId, {
    currentLocation: { latitude, longitude },
  });

  req.app.get('io')?.emit('bus:locationUpdated', {
    busId,
    latitude,
    longitude,
    speed,
    heading,
  });

  return sendResponse(res, 200, live, 'Location updated');
});

export const getAssigned = asyncHandler(async (req, res) => {
  const bus = await Bus.findOne({ driver: req.user.id })
    .populate('currentRoute')
    .populate('driver');

  if (!bus) {
    return res.status(404).json({ message: 'No assigned bus found' });
  }

  return sendResponse(res, 200, bus, 'Assigned bus loaded');
});
