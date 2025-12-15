import { v4 as uuidv4 } from 'uuid';

// Temporary in-memory storage (will be replaced with Prisma)
let clients = [
  {
    id: '1',
    nom: 'Restaurant Le Palmier',
    type: 'restaurant',
    adresse: 'Cocody, Angré 7ème tranche',
    lat: 5.3599517,
    lng: -3.9810203,
    contact: '+225 07 00 11 22 33',
    email: 'contact@lepalmier.ci',
    statut: 'actif',
    prix_unitaire: 250,
    created_at: new Date().toISOString(),
  },
  {
    id: '2',
    nom: 'Hôtel Ivoire',
    type: 'hotel',
    adresse: 'Cocody, Boulevard Latrille',
    lat: 5.3486,
    lng: -4.0151,
    contact: '+225 27 22 48 06 00',
    email: 'info@hotelivo ire.ci',
    statut: 'actif',
    prix_unitaire: 300,
    created_at: new Date().toISOString(),
  },
  {
    id: '3',
    nom: 'Café des Arts',
    type: 'cafe',
    adresse: 'Plateau, Avenue Chardy',
    lat: 5.3208,
    lng: -4.0257,
    contact: '+225 07 11 22 33 44',
    email: 'contact@cafedesarts.ci',
    statut: 'actif',
    prix_unitaire: 200,
    created_at: new Date().toISOString(),
  },
];

// Get all clients
export const getClients = async (req, res) => {
  try {
    const { search, type, statut } = req.query;

    let filteredClients = [...clients];

    // Filter by type
    if (type) {
      filteredClients = filteredClients.filter(c => c.type === type);
    }

    // Filter by statut
    if (statut) {
      filteredClients = filteredClients.filter(c => c.statut === statut);
    }

    // Filter by search query
    if (search) {
      const query = search.toLowerCase();
      filteredClients = filteredClients.filter(c =>
        c.nom.toLowerCase().includes(query) ||
        (c.adresse && c.adresse.toLowerCase().includes(query)) ||
        (c.contact && c.contact.toLowerCase().includes(query))
      );
    }

    res.json({ clients: filteredClients });
  } catch (error) {
    console.error('Get clients error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur lors de la récupération des clients',
        status: 500,
      },
    });
  }
};

// Get client by ID
export const getClientById = async (req, res) => {
  try {
    const { id } = req.params;

    const client = clients.find(c => c.id === id);

    if (!client) {
      return res.status(404).json({
        error: {
          message: 'Client non trouvé',
          status: 404,
        },
      });
    }

    res.json({ client });
  } catch (error) {
    console.error('Get client error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur lors de la récupération du client',
        status: 500,
      },
    });
  }
};

// Create client
export const createClient = async (req, res) => {
  try {
    const { nom, type, adresse, lat, lng, contact, email, prix_unitaire } = req.body;

    // Validate required fields
    if (!nom || !type) {
      return res.status(400).json({
        error: {
          message: 'Le nom et le type sont requis',
          status: 400,
        },
      });
    }

    // Check if client with same name exists
    if (clients.find(c => c.nom.toLowerCase() === nom.toLowerCase())) {
      return res.status(409).json({
        error: {
          message: 'Un client avec ce nom existe déjà',
          status: 409,
        },
      });
    }

    // Create new client
    const newClient = {
      id: uuidv4(),
      nom,
      type,
      adresse: adresse || null,
      lat: lat || null,
      lng: lng || null,
      contact: contact || null,
      email: email || null,
      statut: 'actif',
      prix_unitaire: prix_unitaire || null,
      created_at: new Date().toISOString(),
    };

    clients.push(newClient);

    res.status(201).json({ client: newClient });
  } catch (error) {
    console.error('Create client error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur lors de la création du client',
        status: 500,
      },
    });
  }
};

// Update client
export const updateClient = async (req, res) => {
  try {
    const { id } = req.params;
    const { nom, type, adresse, lat, lng, contact, email, statut, prix_unitaire } = req.body;

    const clientIndex = clients.findIndex(c => c.id === id);

    if (clientIndex === -1) {
      return res.status(404).json({
        error: {
          message: 'Client non trouvé',
          status: 404,
        },
      });
    }

    // Update client
    const updatedClient = {
      ...clients[clientIndex],
      ...(nom && { nom }),
      ...(type && { type }),
      ...(adresse !== undefined && { adresse }),
      ...(lat !== undefined && { lat }),
      ...(lng !== undefined && { lng }),
      ...(contact !== undefined && { contact }),
      ...(email !== undefined && { email }),
      ...(statut && { statut }),
      ...(prix_unitaire !== undefined && { prix_unitaire }),
    };

    clients[clientIndex] = updatedClient;

    res.json({ client: updatedClient });
  } catch (error) {
    console.error('Update client error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur lors de la mise à jour du client',
        status: 500,
      },
    });
  }
};

// Delete client
export const deleteClient = async (req, res) => {
  try {
    const { id } = req.params;

    const clientIndex = clients.findIndex(c => c.id === id);

    if (clientIndex === -1) {
      return res.status(404).json({
        error: {
          message: 'Client non trouvé',
          status: 404,
        },
      });
    }

    clients.splice(clientIndex, 1);

    res.json({ message: 'Client supprimé avec succès' });
  } catch (error) {
    console.error('Delete client error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur lors de la suppression du client',
        status: 500,
      },
    });
  }
};
