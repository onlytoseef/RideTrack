import bcrypt from 'bcrypt';
import { Bus } from '../models/Bus.js';
import { Route } from '../models/Route.js';
import { User } from '../models/User.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendResponse } from '../utils/response.js';

export const createBus = asyncHandler(async (req, res) => {
  const { busNumber, capacity, status, schedule } = req.body;
  if (!busNumber) {
    return res.status(400).json({ message: 'Missing busNumber' });
  }

  const bus = await Bus.create({ busNumber, capacity, status, schedule });
  return sendResponse(res, 201, bus, 'Bus created');
});

export const createDriver = asyncHandler(async (req, res) => {
  const { name, email, password, phone } = req.body;
  if (!name || !email || !password) {
    return res.status(400).json({ message: 'Missing driver data' });
  }

  const existing = await User.findOne({ email });
  if (existing) {
    return res.status(409).json({ message: 'Email already in use' });
  }

  const hashed = await bcrypt.hash(password, 10);
  const driver = await User.create({
    name,
    email,
    password: hashed,
    role: 'driver',
    phone,
  });

  return sendResponse(
    res,
    201,
    { id: driver._id, name: driver.name, email: driver.email },
    'Driver created'
  );
});

export const createRoute = asyncHandler(async (req, res) => {
  const { routeName, startLocation, endLocation, stops, estimatedTime } = req.body;
  if (!routeName || !startLocation || !endLocation) {
    return res.status(400).json({ message: 'Missing route data' });
  }

  const route = await Route.create({
    routeName,
    startLocation,
    endLocation,
    stops,
    estimatedTime,
  });

  return sendResponse(res, 201, route, 'Route created');
});

export const assignDriver = asyncHandler(async (req, res) => {
  const { busId, driverId, routeId, schedule } = req.body;
  if (!busId || !driverId) {
    return res.status(400).json({ message: 'Missing assignment data' });
  }

  const bus = await Bus.findByIdAndUpdate(
    busId,
    { driver: driverId, currentRoute: routeId || null, schedule: schedule || [] },
    { new: true }
  );

  if (!bus) {
    return res.status(404).json({ message: 'Bus not found' });
  }

  if (routeId) {
    await Route.findByIdAndUpdate(routeId, { assignedBus: busId });
  }

  return sendResponse(res, 200, bus, 'Driver assigned');
});

export const getAdminStats = asyncHandler(async (req, res) => {
  const [totalDrivers, totalBuses, totalRoutes] = await Promise.all([
    User.countDocuments({ role: 'driver' }),
    Bus.countDocuments(),
    Route.countDocuments(),
  ]);

  return sendResponse(
    res,
    200,
    { totalDrivers, totalBuses, totalRoutes },
    'Admin stats loaded'
  );
});

export const listDrivers = asyncHandler(async (req, res) => {
  const drivers = await User.find({ role: 'driver' })
    .select('_id name email')
    .sort({ createdAt: -1 });

  return sendResponse(res, 200, drivers, 'Drivers loaded');
});

export const updateDriver = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { name, email, password, phone } = req.body;

  const driver = await User.findOne({ _id: id, role: 'driver' });
  if (!driver) {
    return res.status(404).json({ message: 'Driver not found' });
  }

  if (email && email !== driver.email) {
    const existing = await User.findOne({ email });
    if (existing) {
      return res.status(409).json({ message: 'Email already in use' });
    }
  }

  if (name) driver.name = name;
  if (email) driver.email = email;
  if (phone) driver.phone = phone;
  if (password) {
    driver.password = await bcrypt.hash(password, 10);
  }

  await driver.save();
  return sendResponse(
    res,
    200,
    { id: driver._id, name: driver.name, email: driver.email },
    'Driver updated'
  );
});

export const deleteDriver = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const driver = await User.findOneAndDelete({ _id: id, role: 'driver' });

  if (!driver) {
    return res.status(404).json({ message: 'Driver not found' });
  }

  return sendResponse(res, 200, { id }, 'Driver deleted');
});
