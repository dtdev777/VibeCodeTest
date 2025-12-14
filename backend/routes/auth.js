import express from 'express';
import { register } from '../controllers/authController.js';
import { validateRegistration } from '../middleware/validation.js';

const router = express.Router();

router.post('/register', validateRegistration, register);

export default router;
