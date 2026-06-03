import { asyncHandler } from '../utils/asyncHandler.js';
import { sendResponse } from '../utils/response.js';

export const getDashboard = asyncHandler(async (req, res) => {
  const payload = {
    timestamp: new Date().toISOString(),
    metrics: {
      activeBuses: 42,
      activeRoutes: 18,
      averageEtaMinutes: 4.2,
      alerts: 2,
    },
    alerts: [
      { id: 'a1', title: 'Delay on Market Express', detail: 'Bus 21A • 6 min delay' },
      { id: 'a2', title: 'Crowding near Civic Center', detail: 'Route 12 • Capacity 92%' },
    ],
  };

  return sendResponse(res, 200, payload, 'Dashboard loaded');
});
