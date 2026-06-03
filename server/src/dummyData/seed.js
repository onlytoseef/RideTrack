import bcrypt from 'bcrypt';
import { User } from '../models/User.js';
import { Bus } from '../models/Bus.js';
import { Route } from '../models/Route.js';

export const seedDummyData = async () => {
  const existing = await User.countDocuments();
  if (existing > 0) return;

  const password = await bcrypt.hash('password123', 10);
  const admin = await User.create({
    name: 'Admin',
    email: 'admin@ridetrack.com',
    password,
    role: 'admin',
  });

  const driver = await User.create({
    name: 'Ava Chen',
    email: 'driver@ridetrack.com',
    password,
    role: 'driver',
  });

  const route = await Route.create({
    routeName: 'Market Express',
    startLocation: 'Civic Center',
    endLocation: 'Mission Bay',
    stops: ['Van Ness', 'Powell', '4th & King'],
    estimatedTime: 22,
  });

  await Bus.create({
    busNumber: 'RT-21A',
    driver: driver._id,
    currentRoute: route._id,
    capacity: 40,
    status: 'Active',
    currentLocation: { latitude: 37.7766, longitude: -122.4175 },
  });

  console.log('Dummy data seeded', { admin: admin.email, driver: driver.email });
};
