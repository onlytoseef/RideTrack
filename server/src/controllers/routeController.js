import { Route } from '../models/Route.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { sendResponse } from '../utils/response.js';

export const getRoutes = asyncHandler(async (req, res) => {
  const routes = await Route.find().populate('assignedBus');
  return sendResponse(res, 200, routes, 'Routes loaded');
});

export const getRouteById = asyncHandler(async (req, res) => {
  const route = await Route.findById(req.params.id).populate('assignedBus');
  if (!route) {
    return res.status(404).json({ message: 'Route not found' });
  }
  return sendResponse(res, 200, route, 'Route loaded');
});
