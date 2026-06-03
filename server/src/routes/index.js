import { Router } from 'express';
import authRoutes from './auth.js';
import routeRoutes from './routes.js';
import busRoutes from './buses.js';
import driverRoutes from './driver.js';
import adminRoutes from './admin.js';
import dashboardRoutes from './dashboard.js';

const router = Router();

router.use('/auth', authRoutes);
router.use('/routes', routeRoutes);
router.use('/buses', busRoutes);
router.use('/dashboard', dashboardRoutes);
router.use('/driver', driverRoutes);
router.use('/admin', adminRoutes);

export default router;
