import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import dotenv from 'dotenv';

dotenv.config();

// Temporary in-memory user storage (will be replaced with Prisma)
const users = [
  {
    id: '1',
    email: 'admin@glacier.ci',
    password: await bcrypt.hash('admin123', 10),
    role: 'admin',
    nom: 'Administrateur',
  },
];

// Generate JWT token
const generateToken = (userId, email, role) => {
  return jwt.sign(
    { userId, email, role },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '15m' }
  );
};

// Generate refresh token
const generateRefreshToken = (userId) => {
  return jwt.sign(
    { userId },
    process.env.JWT_REFRESH_SECRET,
    { expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d' }
  );
};

// Login
export const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Validate input
    if (!email || !password) {
      return res.status(400).json({
        error: {
          message: 'Email et mot de passe requis',
          status: 400,
        },
      });
    }

    // Find user
    const user = users.find(u => u.email === email);
    if (!user) {
      return res.status(401).json({
        error: {
          message: 'Identifiants invalides',
          status: 401,
        },
      });
    }

    // Verify password
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({
        error: {
          message: 'Identifiants invalides',
          status: 401,
        },
      });
    }

    // Generate tokens
    const accessToken = generateToken(user.id, user.email, user.role);
    const refreshToken = generateRefreshToken(user.id);

    res.json({
      accessToken,
      refreshToken,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        nom: user.nom,
      },
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur de connexion',
        status: 500,
      },
    });
  }
};

// Register (placeholder)
export const register = async (req, res) => {
  try {
    const { email, password, nom } = req.body;

    // Validate input
    if (!email || !password || !nom) {
      return res.status(400).json({
        error: {
          message: 'Email, mot de passe et nom requis',
          status: 400,
        },
      });
    }

    // Check if user exists
    if (users.find(u => u.email === email)) {
      return res.status(409).json({
        error: {
          message: 'Email déjà utilisé',
          status: 409,
        },
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create user
    const newUser = {
      id: String(users.length + 1),
      email,
      password: hashedPassword,
      role: 'client',
      nom,
    };

    users.push(newUser);

    // Generate tokens
    const accessToken = generateToken(newUser.id, newUser.email, newUser.role);
    const refreshToken = generateRefreshToken(newUser.id);

    res.status(201).json({
      accessToken,
      refreshToken,
      user: {
        id: newUser.id,
        email: newUser.email,
        role: newUser.role,
        nom: newUser.nom,
      },
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({
      error: {
        message: 'Erreur d\'inscription',
        status: 500,
      },
    });
  }
};

// Refresh token
export const refresh = async (req, res) => {
  try {
    const { refreshToken } = req.body;

    if (!refreshToken) {
      return res.status(400).json({
        error: {
          message: 'Refresh token requis',
          status: 400,
        },
      });
    }

    // Verify refresh token
    const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET);

    // Find user
    const user = users.find(u => u.id === decoded.userId);
    if (!user) {
      return res.status(401).json({
        error: {
          message: 'Utilisateur non trouvé',
          status: 401,
        },
      });
    }

    // Generate new access token
    const accessToken = generateToken(user.id, user.email, user.role);

    res.json({
      accessToken,
    });
  } catch (error) {
    console.error('Refresh error:', error);
    res.status(401).json({
      error: {
        message: 'Refresh token invalide',
        status: 401,
      },
    });
  }
};

// Logout
export const logout = async (req, res) => {
  // In a real app, you'd invalidate the token (add to blacklist, etc.)
  res.json({
    message: 'Déconnexion réussie',
  });
};
