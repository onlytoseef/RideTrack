import { Router } from 'express';
import { authenticate } from '../middleware/auth.js';
import { authorize } from '../middleware/role.js';
import {
	assignDriver,
	createBus,
	createDriver,
	createRoute,
	getAdminStats,
	updateDriver,
	deleteDriver,
	listDrivers,
} from '../controllers/adminController.js';

const router = Router();

router.post('/bus', authenticate, authorize('admin'), createBus);
router.post('/driver', authenticate, authorize('admin'), createDriver);
router.post('/route', authenticate, authorize('admin'), createRoute);
router.post('/assign-driver', authenticate, authorize('admin'), assignDriver);
router.get('/stats', authenticate, authorize('admin'), getAdminStats);
router.get('/drivers', authenticate, authorize('admin'), listDrivers);
router.put('/driver/:id', authenticate, authorize('admin'), updateDriver);
router.delete('/driver/:id', authenticate, authorize('admin'), deleteDriver);

export default router;
