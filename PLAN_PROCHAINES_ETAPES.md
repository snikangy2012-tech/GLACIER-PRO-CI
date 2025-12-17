# 🗺️ Plan des Prochaines Étapes - Glacier Pro CI

**Date :** 17 Décembre 2025
**État actuel :** Auth + Clients terminés + Build Android fonctionnel (40% du projet)

---

## 📱 Session du 17 Décembre 2025 - Build Android & Tests

### ✅ Réalisations

#### 1. Build Android réussi
- ✅ Configuration Gradle : Core library desugaring activé
- ✅ Résolution des conflits de dépendances (firebase, flutter_secure_storage)
- ✅ Migration temporaire vers SharedPreferences (au lieu de FlutterSecureStorage)
- ✅ Build APK debug réussi (19 minutes première compilation)
- ✅ Installation sur téléphone Samsung SM A145F

#### 2. Configuration Backend
- ✅ Backend configuré pour écouter sur `0.0.0.0:3000` (toutes interfaces réseau)
- ✅ Modification de `backend/src/index.js` : `app.listen(PORT, '0.0.0.0', ...)`
- ✅ URL API mise à jour : `http://192.168.1.15:3000/api`
- ✅ CORS configuré correctement pour wildcard (`*`)

#### 3. Tests de connexion
- ✅ Connexion wireless debugging fonctionnelle
- ✅ Communication app Android ↔ backend réussie
- ✅ Authentification admin testée avec succès
- ✅ Module Clients testé sur mobile

### 🔧 Problèmes Résolus

1. **Erreur CMake Firebase**
   - Cause : Firebase nécessitait CMake 3.5+
   - Solution : Commenté temporairement `firebase_core` et `firebase_messaging` dans pubspec.yaml

2. **Erreur ATL FlutterSecureStorage**
   - Cause : Active Template Library (ATL) manquant dans Visual Studio
   - Solution : Remplacé FlutterSecureStorage par SharedPreferences

3. **Erreur CORS**
   - Cause : `process.env.CORS_ORIGIN?.split(',')` transformait `'*'` en `['*']`
   - Solution : Vérification conditionnelle avant split

4. **Connection Refused**
   - Cause : Backend écoutait sur localhost uniquement (127.0.0.1)
   - Solution : Configuration sur `0.0.0.0` pour accepter connexions réseau

5. **Mauvaise IP**
   - Cause : App configurée sur 192.168.1.3 au lieu de 192.168.1.15
   - Solution : Vérification avec `ipconfig` et mise à jour de `app_constants.dart`

### ⚠️ Points d'Attention

1. **Pare-feu Windows**
   - Actuellement désactivé pour les tests
   - **À faire** : Réactiver et ajouter règle pour port 3000
   ```powershell
   netsh advfirewall set allprofiles state on
   netsh advfirewall firewall add rule name="Node.js Server Port 3000" dir=in action=allow protocol=TCP localport=3000
   ```

2. **Solutions Temporaires**
   - SharedPreferences au lieu de FlutterSecureStorage (moins sécurisé)
   - Firebase désactivé (pas de notifications push)
   - URL hardcodée (192.168.1.15) - à configurer dynamiquement en production

3. **Windows Desktop Build**
   - Toujours non fonctionnel (problème Visual Studio toolchain)
   - Alternative : Chrome/Web build fonctionne

### 📊 Fichiers Modifiés

```
android/app/build.gradle.kts
- Ajout isCoreLibraryDesugaringEnabled = true
- Ajout dependency desugar_jdk_libs:2.0.4

pubspec.yaml
- Commenté firebase_core
- Commenté firebase_messaging
- Commenté flutter_secure_storage

lib/core/constants/app_constants.dart
- apiBaseUrl: http://192.168.1.15:3000/api

lib/features/auth/data/repositories/auth_repository.dart
- Remplacé FlutterSecureStorage par SharedPreferences

lib/core/network/dio_client.dart
- Remplacé FlutterSecureStorage par SharedPreferences

backend/src/index.js
- app.listen(PORT, '0.0.0.0', ...)
- Fix CORS origin handling
```

### 🎯 Prochaines Actions Recommandées

1. **Sécurité**
   - Réactiver le pare-feu Windows avec règle pour port 3000
   - Restaurer FlutterSecureStorage quand Visual Studio ATL sera installé
   - Configurer HTTPS en production

2. **Firebase**
   - Installer CMake 3.5+ pour Flutter Windows
   - Restaurer firebase_core et firebase_messaging
   - Configurer Firebase Cloud Messaging pour notifications

3. **Configuration Dynamique**
   - Créer fichier .env pour l'app Flutter
   - Détecter automatiquement l'IP du backend
   - Support multi-environnements (dev/staging/prod)

4. **Tests**
   - Tester toutes les fonctionnalités sur Android
   - Vérifier performances et mémoire
   - Tests en conditions réelles (réseau instable, etc.)

---

## ✅ Modules Terminés

- [x] **Module Auth** - Login, Dashboard, Logout
- [x] **Module Clients** - CRUD complet avec recherche et filtres

---

## 📋 Prochaines Étapes Prioritaires

### 🔥 PRIORITÉ 1 : Migration Base de Données (URGENT)

**Problème actuel :** Stockage in-memory = données perdues au redémarrage

**Solution :** Migrer vers **Prisma + PostgreSQL**

#### Étapes :

1. **Installer PostgreSQL** (ou utiliser Supabase/Railway en cloud)
   ```bash
   # Windows : Télécharger depuis postgresql.org
   # Ou utiliser Docker
   docker run --name glacier-postgres -e POSTGRES_PASSWORD=glacier2025 -p 5432:5432 -d postgres
   ```

2. **Configurer Prisma**
   ```bash
   cd backend
   npm install prisma @prisma/client
   npx prisma init
   ```

3. **Créer le schéma** (`backend/prisma/schema.prisma`)
   ```prisma
   model User {
     id        String   @id @default(uuid())
     email     String   @unique
     password  String
     nom       String
     role      String   @default("user")
     createdAt DateTime @default(now())
     updatedAt DateTime @updatedAt
   }

   model Client {
     id           String   @id @default(uuid())
     nom          String   @unique
     type         String
     adresse      String?
     latitude     Float?
     longitude    Float?
     contact      String?
     email        String?
     statut       String   @default("actif")
     prixUnitaire Float?
     createdAt    DateTime @default(now())
     updatedAt    DateTime @updatedAt
   }
   ```

4. **Migrer**
   ```bash
   npx prisma migrate dev --name init
   npx prisma generate
   ```

5. **Remplacer le code in-memory**
   - Modifier `auth.controller.js`
   - Modifier `clients.controller.js`
   - Utiliser `prisma.user` et `prisma.client`

**Temps estimé :** 2-3 heures

---

### 🛒 PRIORITÉ 2 : Module Commandes

**Objectif :** Permettre la création et le suivi des commandes clients

#### Backend API

**Endpoints à créer :**
```
POST   /api/commandes           - Créer une commande
GET    /api/commandes           - Liste des commandes (avec filtres)
GET    /api/commandes/:id       - Détail d'une commande
PUT    /api/commandes/:id       - Modifier une commande
DELETE /api/commandes/:id       - Supprimer une commande
PATCH  /api/commandes/:id/statut - Changer le statut
```

**Modèle de données :**
```prisma
model Commande {
  id              String   @id @default(uuid())
  clientId        String
  client          Client   @relation(fields: [clientId], references: [id])
  quantite        Int
  prixUnitaire    Float
  montantTotal    Float
  statut          String   @default("en_attente") // en_attente, confirmee, en_production, livree, annulee
  dateCommande    DateTime @default(now())
  dateLivraison   DateTime?
  notes           String?
  createdAt       DateTime @default(now())
  updatedAt       DateTime @updatedAt
}
```

**Statuts de commande :**
- 🟡 `en_attente` : Commande créée, en attente de confirmation
- 🟢 `confirmee` : Commande confirmée, prête pour production
- 🔵 `en_production` : En cours de fabrication
- 🟢 `livree` : Livrée au client
- 🔴 `annulee` : Commande annulée

#### Frontend Flutter

**Fichiers à créer :**
```
lib/features/commandes/
├── domain/
│   └── entities/
│       └── commande.dart
├── data/
│   ├── models/
│   │   └── commande_model.dart
│   └── repositories/
│       └── commandes_repository.dart
└── presentation/
    ├── providers/
    │   └── commandes_providers.dart
    ├── screens/
    │   ├── commandes_list_screen.dart
    │   └── commande_form_screen.dart
    └── widgets/
        └── commande_card.dart
```

**Fonctionnalités UI :**
- Liste des commandes avec badges de statut
- Filtres par statut, client, date
- Recherche par numéro de commande ou client
- Formulaire de création avec sélection client
- Calcul automatique du montant total
- Modification du statut (workflow)
- Confirmation de suppression

**Temps estimé :** 4-5 heures

---

### 🏭 PRIORITÉ 3 : Module Production

**Objectif :** Suivre la production journalière de glace

#### Contraintes Business

- **Capacité max :** 600 cups/jour
- **Horaire de production :** Chaque soir à 20h (8 PM)
- **Buffer :** 10% de sécurité recommandé

#### Backend API

**Endpoints :**
```
POST   /api/production              - Créer un lot de production
GET    /api/production              - Liste des productions
GET    /api/production/:id          - Détail d'une production
GET    /api/production/journaliere  - Production du jour
GET    /api/production/stats        - Statistiques
```

**Modèle de données :**
```prisma
model Production {
  id              String   @id @default(uuid())
  date            DateTime @default(now())
  quantitePrevue  Int
  quantiteProduite Int?
  statut          String   @default("planifiee") // planifiee, en_cours, terminee, annulee
  notes           String?
  createdAt       DateTime @default(now())
  updatedAt       DateTime @updatedAt
}
```

#### Frontend Flutter

**Écrans :**
1. **Calendrier de production** - Vue mensuelle
2. **Production du jour** - Détails et progression
3. **Historique** - Productions passées
4. **Statistiques** - Graphiques de performance

**Widgets :**
- Jauge de capacité (0-600 cups)
- Indicateur de buffer
- Graphique de tendance (fl_chart)
- Carte de production avec statut

**Temps estimé :** 5-6 heures

---

### 🚚 PRIORITÉ 4 : Module Livraisons

**Objectif :** Gérer les tournées et optimiser les itinéraires

#### Backend API

**Endpoints :**
```
POST   /api/livraisons              - Créer une livraison
GET    /api/livraisons              - Liste des livraisons
GET    /api/livraisons/:id          - Détail d'une livraison
PATCH  /api/livraisons/:id/statut   - Mettre à jour le statut
GET    /api/livraisons/tournees     - Optimisation d'itinéraires
```

**Modèle de données :**
```prisma
model Livraison {
  id              String    @id @default(uuid())
  commandeId      String    @unique
  commande        Commande  @relation(fields: [commandeId], references: [id])
  livreurId       String?
  livreur         User?     @relation(fields: [livreurId], references: [id])
  statut          String    @default("planifiee") // planifiee, en_cours, livree, echec
  dateLivraison   DateTime
  heureDebut      DateTime?
  heureFin        DateTime?
  signature       String?   // Base64 de la signature client
  photo           String?   // Base64 de la photo de livraison
  notes           String?
  createdAt       DateTime  @default(now())
  updatedAt       DateTime  @updatedAt
}
```

#### Frontend Flutter

**Fonctionnalités principales :**
- 🗺️ **Carte Google Maps** - Voir tous les clients sur une carte
- 📍 **Géolocalisation** - Position du livreur en temps réel
- 🛣️ **Optimisation d'itinéraire** - Algorithme du plus proche voisin
- 📸 **Prise de photo** - Preuve de livraison
- ✍️ **Signature client** - Confirmation de réception
- ⏱️ **Tracking temps réel** - Position et ETA

**Packages requis :**
- `google_maps_flutter` (déjà installé)
- `geolocator` (déjà installé)
- `camera` (déjà installé)
- `signature` (déjà installé)

**Temps estimé :** 6-8 heures

---

## 📊 Modules Secondaires (Plus tard)

### 5. Module Stocks

**Objectif :** Gérer les stocks de matières premières

- Sacs de glace
- Conditionnements
- Inventaire

### 6. Module Finance

**Objectif :** Suivi financier et facturation

- Facturation automatique
- Paiements clients
- Rapports comptables
- TVA (18% Côte d'Ivoire)

### 7. Module Analytics

**Objectif :** Tableaux de bord et statistiques

- KPIs (Chiffre d'affaires, Nombre de clients, Production)
- Graphiques de tendances
- Rapports exportables (PDF, Excel)
- Prédictions (ML optionnel)

### 8. Module Utilisateurs

**Objectif :** Gestion multi-utilisateurs et rôles

- Rôles : Admin, Vendeur, Livreur, Producteur
- Permissions granulaires
- Historique des actions
- Logs d'audit

---

## 🛠️ Améliorations Techniques

### Performance
- [ ] Pagination API (limit/offset)
- [ ] Cache local (Hive ou Isar)
- [ ] Mode offline avec sync
- [ ] Lazy loading images
- [ ] Debouncing sur recherche

### Sécurité
- [ ] Rate limiting API
- [ ] Validation stricte backend
- [ ] HTTPS en production
- [ ] Logs d'audit
- [ ] 2FA pour admin (optionnel)

### DevOps
- [ ] Tests unitaires (Jest backend, flutter_test)
- [ ] Tests d'intégration
- [ ] CI/CD (GitHub Actions)
- [ ] Docker pour backend
- [ ] Déploiement (Heroku, Railway, ou VPS)

### UX/UI
- [ ] Mode sombre
- [ ] Animations (Hero, PageTransition)
- [ ] Splash screen animé
- [ ] Skeleton loaders
- [ ] Notifications push (Firebase)
- [ ] Internationalisation (Français/Anglais)

---

## 📅 Timeline Estimée

| Module | Temps | Progression |
|--------|-------|-------------|
| ✅ Auth | 2h | 100% |
| ✅ Clients | 3h | 100% |
| 🔄 Migration BDD | 3h | 0% |
| ⏳ Commandes | 5h | 0% |
| ⏳ Production | 6h | 0% |
| ⏳ Livraisons | 8h | 0% |
| ⏳ Stocks | 4h | 0% |
| ⏳ Finance | 5h | 0% |
| ⏳ Analytics | 4h | 0% |
| ⏳ Multi-users | 3h | 0% |

**Total estimé :** ~43 heures de développement

---

## 🎯 Objectifs de Sprint

### Sprint 2 (Cette semaine)
1. ✅ Installer PostgreSQL
2. ✅ Configurer Prisma
3. ✅ Migrer Auth + Clients vers BDD
4. ✅ Tests de persistance

### Sprint 3 (Semaine prochaine)
1. ⏳ Module Commandes complet
2. ⏳ Tests end-to-end

### Sprint 4
1. ⏳ Module Production complet
2. ⏳ Intégration avec Commandes

### Sprint 5
1. ⏳ Module Livraisons avec carte
2. ⏳ Optimisation d'itinéraires

---

## 🚀 Quelle est la Prochaine Étape ?

**Options disponibles :**

### Option A : Migration PostgreSQL (RECOMMANDÉ)
Résoudre le problème de persistance des données.

### Option B : Module Commandes
Continuer avec les features sans BDD (in-memory).

### Option C : Tester l'App
Installer Visual Studio et tester l'application actuelle.

### Option D : Déployer le Backend
Mettre l'API en ligne (Heroku, Railway, etc.).

---

**Que souhaitez-vous faire ensuite ?**

1. 🗄️ Migrer vers PostgreSQL + Prisma
2. 🛒 Développer le module Commandes
3. 🖥️ Installer Visual Studio et tester l'app Windows
4. 🌐 Déployer le backend en ligne
5. 📱 Configurer Android/iOS pour tester
6. 🎨 Améliorer l'UI/UX actuelle

**Recommandation :** Option 1 (Migration BDD) pour avoir une base solide avant de continuer.
