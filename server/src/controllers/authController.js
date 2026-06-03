import bcrypt from 'bcrypt';
import { User } from '../models/User.js';
import { signToken } from '../services/jwt.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendResponse } from '../utils/response.js';

export const signup = asyncHandler(async (req, res) => {
  const { name, email, password, role } = req.body;
  if (!name || !email || !password) {
    return res.status(400).json({ message: 'Missing required fields' });
  }

  const existing = await User.findOne({ email });
  if (existing) {
    return res.status(409).json({ message: 'Email already in use' });
  }

  const hashed = await bcrypt.hash(password, 10);
  const user = await User.create({ name, email, password: hashed, role });
  const token = signToken({ id: user._id, role: user.role, email: user.email });

  return sendResponse(res, 201, {
    token,
    user: { id: user._id, name: user.name, email: user.email, role: user.role },
  }, 'Signup successful');
});

export const login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ message: 'Missing credentials' });
  }

  const user = await User.findOne({ email });
  if (!user) {
    return res.status(401).json({ message: 'Invalid credentials' });
  }

  const match = await bcrypt.compare(password, user.password);
  if (!match) {
    return res.status(401).json({ message: 'Invalid credentials' });
  }

  const token = signToken({ id: user._id, role: user.role, email: user.email });
  return sendResponse(res, 200, {
    token,
    user: { id: user._id, name: user.name, email: user.email, role: user.role },
  }, 'Login successful');
});

export const profile = asyncHandler(async (req, res) => {
  const user = await User.findById(req.user.id).select('-password');
  return sendResponse(res, 200, user, 'Profile loaded');
});
