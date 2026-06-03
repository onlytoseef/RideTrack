import { Router } from 'express';
import { getBuses, getBusLive, getNearbyBuses } from '../controllers/busController.js';

const router = Router();

router.get('/', getBuses);
router.get('/nearby', getNearbyBuses);
router.get('/:id/live', getBusLive);

export default router;
