import express from 'express';
import {
  getClients,
  getClientById,
  createClient,
  updateClient,
  deleteClient,
} from '../controllers/clients.controller.js';
import { authMiddleware } from '../middlewares/auth.middleware.js';

const router = express.Router();

// All routes are protected (require authentication)
router.use(authMiddleware);

// Get all clients
router.get('/', getClients);

// Get client by ID
router.get('/:id', getClientById);

// Create client
router.post('/', createClient);

// Update client
router.put('/:id', updateClient);

// Delete client
router.delete('/:id', deleteClient);

export default router;
