import { Router } from 'express';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/role.js';
import { getAssigned, startTrip, stopTrip, updateLocation } from '../controllers/driverController.js';

const router = Router();

router.post('/start-trip', authenticate, authorize('driver'), startTrip);
router.post('/stop-trip', authenticate, authorize('driver'), stopTrip);
router.post('/update-location', authenticate, authorize('driver'), updateLocation);
router.get('/assigned', authenticate, authorize('driver'), getAssigned);

export default router;
