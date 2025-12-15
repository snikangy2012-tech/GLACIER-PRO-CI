import express from 'express';
import { login, register, refresh, logout } from '../controllers/auth.controller.js';
import { authMiddleware } from '../middlewares/auth.middleware.js';

const router = express.Router();

// Public routes
router.post('/login', login);
router.post('/register', register);
router.post('/refresh', refresh);

// Protected routes
router.post('/logout', authMiddleware, logout);

// Test route
router.get('/me', authMiddleware, (req, res) => {
  res.json({
    user: req.user,
  });
});

export default router;
