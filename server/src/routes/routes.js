import { Router } from 'express';
import { getRouteById, getRoutes } from '../controllers/routeController.js';

const router = Router();

router.get('/', getRoutes);
router.get('/:id', getRouteById);

export default router;
