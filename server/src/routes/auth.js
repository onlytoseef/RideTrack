import { Router } from 'express';
import { login, profile, signup } from '../controllers/authController.js';
import { authenticate } from '../middleware/auth.js';

const router = Router();

router.post('/signup', signup);
router.post('/login', login);
router.get('/profile', authenticate, profile);

export default router;
