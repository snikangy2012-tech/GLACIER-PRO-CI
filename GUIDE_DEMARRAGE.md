# 🚀 GUIDE DE DÉMARRAGE - GLACIER PRO CI

## ✅ Ce qui est Prêt

### Backend API ✅
- ✅ Serveur Express sur port 3000
- ✅ API d'authentification JWT fonctionnelle
- ✅ Endpoints: login, register, refresh, logout
- ✅ Middleware de sécurité configuré

### Frontend Flutter ✅
- ✅ 188 packages installés
- ✅ Architecture Clean avec Riverpod
- ✅ Thème Material Design 3
- ✅ Écran Splash
- ✅ Écran Login connecté au backend
- ✅ Écran Dashboard
- ✅ Navigation go_router
- ✅ AuthRepository avec gestion des tokens
- ✅ AuthProvider Riverpod

---

## 🏃 ÉTAPES POUR DÉMARRER

### 1. Démarrer le Backend

```bash
cd backend
npm run dev
```

**Résultat attendu:**
```
✅ Server running on port 3000
🔗 API: http://localhost:3000/api
📊 Health: http://localhost:3000/api/health
```

**Tester l'API:**
```bash
# Windows PowerShell
Invoke-RestMethod -Uri "http://localhost:3000/api/auth/login" -Method POST -ContentType "application/json" -Body '{"email":"admin@glacier.ci","password":"admin123"}'

# ou avec curl
curl -X POST http://localhost:3000/api/auth/login -H "Content-Type: application/json" -d "{\"email\":\"admin@glacier.ci\",\"password\":\"admin123\"}"
```

---

### 2. Démarrer Flutter

#### Option A: Web (Recommandé pour le développement)
```bash
flutter run -d chrome
```

#### Option B: Mobile Android
```bash
flutter run
```

#### Vérifier les devices disponibles
```bash
flutter devices
```

---

## 🔐 IDENTIFIANTS DE TEST

**Backend API:**
- Email: `admin@glacier.ci`
- Password: `admin123`
- Role: `admin`

Ces identifiants sont aussi affichés sur l'écran de login Flutter.

---

## 🧪 SCÉNARIO DE TEST COMPLET

### Test 1: Login Réussi

1. **Démarrer le backend** (port 3000)
2. **Lancer Flutter** web ou mobile
3. **Attendre 2 secondes** (SplashScreen)
4. **Vous êtes redirigé** vers LoginScreen
5. **Entrer les identifiants:**
   - Email: admin@glacier.ci
   - Password: admin123
6. **Cliquer sur "Se connecter"**
7. **Résultat attendu:**
   - ✅ Loader affiché pendant la requête
   - ✅ Message "Connexion réussie!"
   - ✅ Navigation automatique vers Dashboard
   - ✅ Dashboard affiche "Bienvenue, Administrateur! 👋"
   - ✅ Rôle affiché: "admin"

### Test 2: Login Échoué (Mauvais mot de passe)

1. **Entrer:**
   - Email: admin@glacier.ci
   - Password: mauvais_mdp
2. **Cliquer sur "Se connecter"**
3. **Résultat attendu:**
   - ❌ Message d'erreur: "Identifiants invalides"
   - ❌ Reste sur l'écran de login

### Test 3: Validation des Champs

1. **Laisser les champs vides**
2. **Cliquer sur "Se connecter"**
3. **Résultat attendu:**
   - ❌ Email: "Email est requis"
   - ❌ Password: "Mot de passe est requis"

### Test 4: Déconnexion

1. **Une fois connecté au Dashboard**
2. **Cliquer sur l'icône de déconnexion** (en haut à droite)
3. **Confirmer la déconnexion**
4. **Résultat attendu:**
   - ✅ Retour à l'écran de login
   - ✅ Token supprimé du stockage local

---

## 📊 ARCHITECTURE DU FLUX D'AUTHENTIFICATION

```
┌─────────────────┐
│  SplashScreen   │ (2s)
└────────┬────────┘
         │
         ▼
    Vérifie token
         │
    ┌────┴────┐
    │         │
  Token?    Pas de token
    │         │
    ▼         ▼
Dashboard  LoginScreen
    │         │
    │    Login réussi
    │         │
    └────┬────┘
         │
         ▼
    Dashboard
         │
    Déconnexion
         │
         ▼
    LoginScreen
```

---

## 🗂️ FICHIERS CLÉS CRÉÉS

### Frontend
```
lib/
├── features/auth/
│   ├── data/
│   │   ├── models/
│   │   │   ├── user_model.dart ✅
│   │   │   ├── user_model.g.dart ✅
│   │   │   ├── login_response.dart ✅
│   │   │   └── login_response.g.dart ✅
│   │   └── repositories/
│   │       └── auth_repository.dart ✅
│   └── presentation/
│       ├── providers/
│       │   └── auth_providers.dart ✅
│       └── screens/
│           ├── splash_screen.dart ✅
│           ├── login_screen.dart ✅ (connecté au backend)
│           └── dashboard_screen.dart ✅
├── core/
│   ├── network/
│   │   └── dio_client.dart ✅ (avec intercepteurs JWT)
│   └── constants/
│       └── app_constants.dart ✅
└── router/
    └── app_router.dart ✅
```

### Backend
```
backend/
├── src/
│   ├── controllers/
│   │   └── auth.controller.js ✅
│   ├── middlewares/
│   │   └── auth.middleware.js ✅
│   ├── routes/
│   │   └── auth.routes.js ✅
│   └── index.js ✅
└── .env ✅
```

---

## 🔧 DÉPANNAGE

### Problème: Backend ne démarre pas

**Solution:**
```bash
cd backend
rm -rf node_modules
npm install
npm run dev
```

### Problème: Flutter ne trouve pas les devices

**Solution:**
```bash
flutter doctor
flutter devices
flutter run -d chrome  # Force web
```

### Problème: Erreur de connexion au backend

**Vérifier:**
1. ✅ Backend est bien démarré (http://localhost:3000)
2. ✅ URL dans `app_constants.dart` est correcte
3. ✅ CORS est configuré dans le backend

**Tester manuellement:**
```bash
curl http://localhost:3000/api/health
```

### Problème: Erreurs de compilation Flutter

**Solution:**
```bash
flutter clean
flutter pub get
flutter analyze
```

---

## 📱 ENDPOINTS API DISPONIBLES

### Public (sans authentification)
- `POST /api/auth/login` - Connexion
- `POST /api/auth/register` - Inscription
- `POST /api/auth/refresh` - Rafraîchir le token

### Protégé (avec JWT token)
- `POST /api/auth/logout` - Déconnexion
- `GET /api/auth/me` - Profil utilisateur

### Système
- `GET /` - Info API
- `GET /api/health` - Health check

---

## 🎯 PROCHAINES FONCTIONNALITÉS À IMPLÉMENTER

### Sprint 2 (Semaine prochaine)

1. **Module Clients**
   - [ ] Écran liste clients
   - [ ] Formulaire ajout/édition client
   - [ ] Intégration Google Maps pour adresse
   - [ ] Backend API clients (CRUD)

2. **Persistance améliorée**
   - [ ] Hive pour cache local
   - [ ] Sync automatique offline
   - [ ] Refresh token automatique

3. **Base de données**
   - [ ] Initialiser Prisma
   - [ ] Créer schémas PostgreSQL
   - [ ] Migrer de in-memory à DB

---

## 💡 COMMANDES UTILES

### Flutter
```bash
# Analyser le code
flutter analyze

# Formater le code
dart format .

# Build web
flutter build web

# Build APK Android
flutter build apk --release

# Hot reload (quand l'app tourne)
r

# Hot restart
R

# Quitter
q
```

### Backend
```bash
# Mode développement (auto-reload)
npm run dev

# Mode production
npm start

# Voir les logs
# Les logs s'affichent dans le terminal
```

---

## 📞 SUPPORT

Si vous rencontrez des problèmes:

1. ✅ Vérifier que le backend tourne (port 3000)
2. ✅ Vérifier `flutter doctor`
3. ✅ Consulter les logs dans le terminal
4. ✅ Tester l'API avec curl/Postman

---

**Projet configuré et prêt pour le développement! 🎉**

Dernière mise à jour: 15 Décembre 2025
