# Guide de Test - Module Clients

## Prérequis

### Backend
- Node.js installé
- Backend démarré : `cd backend && npm run dev`
- Serveur tourne sur `http://localhost:3000`

### Frontend
- Flutter installé
- Dépendances installées : `flutter pub get`
- Device/émulateur connecté

## Compte de Test

```
Email: admin@glacier.ci
Mot de passe: admin123
```

---

## 1. Tests API Backend (avec curl)

### 1.1 Vérifier l'état du serveur

```bash
curl http://localhost:3000/api/health
```

**Résultat attendu :**
```json
{
  "status": "ok",
  "timestamp": "2025-12-15T18:00:00.000Z"
}
```

### 1.2 Connexion et obtention du token

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@glacier.ci","password":"admin123"}'
```

**Résultat attendu :**
```json
{
  "accessToken": "eyJhbGc...",
  "refreshToken": "eyJhbGc...",
  "user": {
    "id": "1",
    "email": "admin@glacier.ci",
    "role": "admin",
    "nom": "Administrateur"
  }
}
```

**Action :** Copier le `accessToken` pour les requêtes suivantes.

### 1.3 Récupérer tous les clients

```bash
curl -X GET http://localhost:3000/api/clients \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN"
```

**Résultat attendu :** 3 clients
- Restaurant Le Palmier (restaurant, 250 FCFA)
- Hôtel Ivoire (hotel, 300 FCFA)
- Café des Arts (cafe, 200 FCFA)

### 1.4 Filtrer par type

```bash
# Uniquement les restaurants
curl -X GET "http://localhost:3000/api/clients?type=restaurant" \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN"
```

**Résultat attendu :** 1 client (Restaurant Le Palmier)

### 1.5 Rechercher par nom

```bash
# Recherche "palmier"
curl -X GET "http://localhost:3000/api/clients?search=palmier" \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN"
```

**Résultat attendu :** 1 client (Restaurant Le Palmier)

### 1.6 Récupérer un client par ID

```bash
curl -X GET http://localhost:3000/api/clients/1 \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN"
```

**Résultat attendu :** Détails du Restaurant Le Palmier

### 1.7 Créer un nouveau client

```bash
curl -X POST http://localhost:3000/api/clients \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN" \
  -d '{
    "nom": "Bar La Terrasse",
    "type": "bar",
    "adresse": "Marcory, Zone 4",
    "lat": 5.2936,
    "lng": -3.9889,
    "contact": "+225 07 22 33 44 55",
    "email": "contact@laterrasse.ci",
    "prix_unitaire": 275
  }'
```

**Résultat attendu :**
- Status: 201 Created
- Client créé avec un ID unique (UUID)
- statut par défaut: "actif"

### 1.8 Modifier un client

```bash
curl -X PUT http://localhost:3000/api/clients/1 \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN" \
  -d '{
    "prix_unitaire": 275,
    "contact": "+225 07 00 11 22 99"
  }'
```

**Résultat attendu :**
- Client 1 modifié
- Prix passé de 250 à 275 FCFA
- Contact mis à jour

### 1.9 Supprimer un client

```bash
curl -X DELETE http://localhost:3000/api/clients/3 \
  -H "Authorization: Bearer VOTRE_ACCESS_TOKEN"
```

**Résultat attendu :**
```json
{
  "message": "Client supprimé avec succès"
}
```

### 1.10 Tester l'authentification (sans token)

```bash
curl -X GET http://localhost:3000/api/clients
```

**Résultat attendu :**
- Status: 401 Unauthorized
- Message: "Token requis"

---

## 2. Tests Frontend Flutter

### 2.1 Préparer l'application

```bash
# Installer les dépendances
flutter pub get

# Générer les fichiers .g.dart si nécessaire
dart run build_runner build --delete-conflicting-outputs

# Lancer l'app
flutter run
```

### 2.2 Test du Flow Complet

#### Étape 1 : Écran de Connexion

1. **Action :** Lancer l'app
2. **Vérification :**
   - Écran de login s'affiche avec logo Glacier Pro CI
   - Champs email et mot de passe visibles
   - Bouton "Connexion" visible

3. **Action :** Entrer des identifiants invalides
   ```
   Email: test@test.com
   Password: wrong
   ```
4. **Vérification :**
   - Message d'erreur s'affiche
   - Pas de navigation

5. **Action :** Entrer les bons identifiants
   ```
   Email: admin@glacier.ci
   Password: admin123
   ```
6. **Vérification :**
   - Loading indicator s'affiche pendant la requête
   - Navigation vers le Dashboard réussie

#### Étape 2 : Dashboard

1. **Vérification :**
   - Message de bienvenue : "Bienvenue, Administrateur! 👋"
   - Role affiché : "Role: admin"
   - 4 cartes de stats visibles :
     - Clients : **3** (clickable avec flèche)
     - Commandes : 0
     - Production : 0 cups
     - Livraisons : 0

2. **Action :** Cliquer sur la carte "Clients"
3. **Vérification :**
   - Navigation vers l'écran Liste des Clients

#### Étape 3 : Liste des Clients

1. **Vérification initiale :**
   - Titre : "Clients"
   - Barre de recherche visible
   - Bouton filtre visible
   - 3 clients affichés :
     - Restaurant Le Palmier (icône restaurant, badge vert "ACTIF")
     - Hôtel Ivoire (icône hotel)
     - Café des Arts (icône cafe)
   - Bouton "+" flottant en bas à droite

2. **Test Pull-to-Refresh :**
   - **Action :** Tirer vers le bas
   - **Vérification :**
     - Indicateur de chargement
     - Liste rafraîchie

3. **Test Recherche :**
   - **Action :** Taper "palmier" dans la recherche
   - **Vérification :**
     - 1 seul client affiché (Restaurant Le Palmier)
     - Chip "palmier" avec X visible sous la barre de recherche

   - **Action :** Cliquer sur le X du chip
   - **Vérification :**
     - Recherche effacée
     - 3 clients ré-affichés

4. **Test Filtres :**
   - **Action :** Cliquer sur l'icône filtre
   - **Vérification :**
     - Dialog de filtres s'affiche
     - Dropdown "Type" avec options : Tous, Restaurant, Hôtel, Café, Bar
     - Dropdown "Statut" avec options : Tous, Actif, Inactif, Prospect

   - **Action :** Sélectionner Type = "Restaurant" puis "Appliquer"
   - **Vérification :**
     - 1 client affiché (Restaurant Le Palmier)
     - Chip "restaurant" visible

   - **Action :** Cliquer sur le chip "restaurant"
   - **Vérification :**
     - Filtre supprimé
     - 3 clients ré-affichés

5. **Test Détails Client :**
   - **Action :** Observer les informations de chaque carte
   - **Vérification pour Restaurant Le Palmier :**
     - Icône restaurant (🍽️)
     - Nom : "Restaurant Le Palmier"
     - Badge vert "ACTIF"
     - Adresse : "Cocody, Angré 7ème tranche"
     - Téléphone : "+225 07 00 11 22 33"
     - Email : "contact@lepalmier.ci"
     - Prix : "250 FCFA / cup"

#### Étape 4 : Créer un Nouveau Client

1. **Action :** Cliquer sur le bouton "+" flottant
2. **Vérification :**
   - Formulaire "Nouveau client" s'affiche
   - Champs : Nom*, Type*, Adresse, Téléphone, Email, Prix unitaire
   - Boutons "Annuler" et "Enregistrer"

3. **Test Validation :**
   - **Action :** Cliquer sur "Enregistrer" sans remplir
   - **Vérification :**
     - Messages d'erreur sous les champs requis
     - "Le nom est requis"
     - "Le type est requis"

4. **Test Validation Téléphone :**
   - **Action :** Entrer "123456" dans Téléphone
   - **Vérification :**
     - Message d'erreur : "Numéro de téléphone invalide"

   - **Action :** Entrer "+225 07 88 99 00 11"
   - **Vérification :**
     - Pas d'erreur (format CI valide)

5. **Test Validation Email :**
   - **Action :** Entrer "invalidemail"
   - **Vérification :**
     - Message d'erreur : "Email invalide"

   - **Action :** Entrer "test@example.ci"
   - **Vérification :**
     - Pas d'erreur

6. **Test Validation Prix :**
   - **Action :** Entrer "-50"
   - **Vérification :**
     - Message d'erreur : "Le prix doit être positif"

   - **Action :** Entrer "abc"
   - **Vérification :**
     - Message d'erreur : "Le prix doit être un nombre"

7. **Création Réussie :**
   - **Action :** Remplir le formulaire complet
     ```
     Nom: Bar La Terrasse
     Type: Bar
     Adresse: Marcory, Zone 4
     Téléphone: +225 07 88 99 00 11
     Email: contact@laterrasse.ci
     Prix: 275
     ```
   - **Action :** Cliquer sur "Enregistrer"
   - **Vérification :**
     - Loading indicator
     - Message de succès : "Client créé avec succès"
     - Retour à la liste
     - **4 clients** maintenant affichés
     - "Bar La Terrasse" visible avec icône bar (🍺)

#### Étape 5 : Modifier un Client

1. **Action :** Trouver "Bar La Terrasse" et cliquer dessus
2. **Vérification :**
   - Formulaire "Modifier client" s'affiche
   - Tous les champs pré-remplis avec les valeurs actuelles
   - Champ "Statut" visible (absent en création)
   - Options statut : Actif, Inactif, Prospect

3. **Action :** Modifier le prix à "300" et statut à "Inactif"
4. **Action :** Cliquer sur "Enregistrer"
5. **Vérification :**
   - Message de succès : "Client modifié avec succès"
   - Retour à la liste
   - "Bar La Terrasse" affiche "300 FCFA / cup"
   - Badge rouge/gris "INACTIF"

#### Étape 6 : Supprimer un Client

1. **Action :** Sur la carte "Bar La Terrasse", cliquer sur le menu (⋮)
2. **Vérification :**
   - Menu popup avec option "Supprimer"

3. **Action :** Cliquer sur "Supprimer"
4. **Vérification :**
   - Dialog de confirmation s'affiche
   - Message : "Êtes-vous sûr de vouloir supprimer ce client ?"
   - Boutons "Annuler" et "Supprimer"

5. **Action :** Cliquer sur "Annuler"
6. **Vérification :**
   - Dialog fermé
   - Client toujours présent

7. **Action :** Ré-ouvrir le menu et cliquer sur "Supprimer"
8. **Action :** Cliquer sur "Supprimer" dans le dialog
9. **Vérification :**
   - Loading indicator
   - Message de succès : "Client supprimé avec succès"
   - Client disparu de la liste
   - **3 clients** affichés (retour à l'état initial)

#### Étape 7 : Test État Vide

1. **Action :** Rechercher "clientinexistant"
2. **Vérification :**
   - Icône de recherche vide affichée
   - Message : "Aucun client trouvé"
   - Sous-message : "Essayez avec d'autres critères de recherche"

#### Étape 8 : Déconnexion

1. **Action :** Retour au Dashboard (bouton retour)
2. **Action :** Cliquer sur l'icône logout en haut à droite
3. **Vérification :**
   - Dialog de confirmation
   - "Voulez-vous vraiment vous déconnecter ?"

4. **Action :** Cliquer sur "Déconnexion"
5. **Vérification :**
   - Retour à l'écran de login
   - Token supprimé (vérifiable en redémarrant l'app)

---

## 3. Tests de Cas Limites

### 3.1 Test Backend Arrêté

1. **Action :** Arrêter le backend (Ctrl+C)
2. **Action :** Dans l'app, essayer de charger les clients
3. **Vérification :**
   - Message d'erreur réseau affiché
   - Pas de crash de l'application

### 3.2 Test Token Expiré

1. **Action :** Attendre 15 minutes (expiration du token)
2. **Action :** Essayer de faire une requête (ex: charger clients)
3. **Vérification :**
   - Auto-refresh du token via refresh token
   - OU redirection vers login si refresh token aussi expiré

### 3.3 Test Connexion Réseau Lente

1. **Action :** Activer une simulation de réseau lent (Chrome DevTools proxy)
2. **Action :** Créer un client
3. **Vérification :**
   - Loading indicator visible pendant tout le temps
   - Pas de double soumission possible
   - Message de succès après completion

### 3.4 Test Données Invalides

#### Backend :
```bash
# Créer un client sans nom
curl -X POST http://localhost:3000/api/clients \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"type":"restaurant"}'
```
**Résultat attendu :** Status 400, message "Le nom et le type sont requis"

#### Frontend :
- La validation côté client empêche l'envoi

---

## 4. Checklist de Vérification

### Backend API ✅

- [ ] Serveur démarre sans erreur
- [ ] Endpoint health répond
- [ ] Login avec bon compte fonctionne
- [ ] Login avec mauvais compte échoue
- [ ] GET /clients retourne 3 clients
- [ ] GET /clients avec filtre type fonctionne
- [ ] GET /clients avec search fonctionne
- [ ] GET /clients/:id retourne le bon client
- [ ] GET /clients/:id avec ID invalide retourne 404
- [ ] POST /clients crée un nouveau client
- [ ] POST /clients sans nom/type retourne 400
- [ ] POST /clients avec nom existant retourne 409
- [ ] PUT /clients/:id modifie le client
- [ ] DELETE /clients/:id supprime le client
- [ ] Toutes les routes sans token retournent 401

### Frontend Flutter ✅

- [ ] App démarre sans erreur
- [ ] Login screen s'affiche en premier
- [ ] Login avec bon compte → Dashboard
- [ ] Login avec mauvais compte → erreur
- [ ] Dashboard affiche nom et role de l'utilisateur
- [ ] Dashboard affiche "3" sur la carte Clients
- [ ] Clic sur carte Clients → Navigation
- [ ] Liste clients affiche 3 clients
- [ ] Clients affichent toutes les informations (icône, nom, badge, détails)
- [ ] Pull-to-refresh fonctionne
- [ ] Recherche filtre les clients en temps réel
- [ ] Filtres par type/statut fonctionnent
- [ ] Chips de filtres actifs s'affichent et sont supprimables
- [ ] État vide (aucun résultat) s'affiche correctement
- [ ] Bouton "+" ouvre le formulaire de création
- [ ] Validation des champs fonctionne (nom, type, téléphone, email, prix)
- [ ] Création d'un client réussit et affiche le message de succès
- [ ] Nouveau client apparaît dans la liste
- [ ] Clic sur client ouvre formulaire d'édition
- [ ] Formulaire d'édition est pré-rempli
- [ ] Modification d'un client fonctionne
- [ ] Modifications s'affichent dans la liste
- [ ] Menu de suppression s'affiche
- [ ] Dialog de confirmation de suppression s'affiche
- [ ] Annulation de suppression fonctionne
- [ ] Suppression d'un client fonctionne
- [ ] Client supprimé disparaît de la liste
- [ ] Logout affiche dialog de confirmation
- [ ] Logout réussit et retourne au login

---

## 5. Résultats Attendus Globaux

### Performance
- **Temps de chargement liste :** < 500ms (in-memory storage)
- **Temps de création client :** < 200ms
- **Temps de modification client :** < 200ms
- **Temps de suppression client :** < 200ms

### Stabilité
- Aucun crash
- Aucune fuite mémoire
- Gestion correcte des erreurs réseau
- Messages d'erreur clairs et en français

### UX/UI
- Interface fluide et responsive
- Feedback visuel sur toutes les actions (loading, succès, erreur)
- Navigation intuitive
- Design cohérent avec Material Design 3
- Icônes appropriées pour chaque type de client
- Couleurs de badge intuitives (vert=actif, gris=inactif, bleu=prospect)

---

## 6. Problèmes Connus

### Limitations Actuelles

1. **Stockage In-Memory :**
   - Les données sont perdues au redémarrage du serveur
   - Pas de persistance
   - Solution future : Migration vers Prisma + PostgreSQL

2. **Pas de Pagination :**
   - Toutes les données chargées en une fois
   - OK pour <100 clients
   - Solution future : Implémenter pagination avec offset/limit

3. **Pas de Gestion des Doublons :**
   - Frontend ne vérifie pas si nom existe déjà avant soumission
   - Backend retourne 409 mais UX pourrait être améliorée

4. **Token Refresh :**
   - Implémenté dans DioClient mais non testé exhaustivement
   - À tester en condition réelle avec expiration

---

## 7. Prochaines Étapes

1. **Persistance des Données :**
   - Intégrer Prisma
   - Créer migration PostgreSQL
   - Remplacer stockage in-memory

2. **Tests Unitaires :**
   - Tests backend (Jest)
   - Tests Flutter (flutter_test)
   - Tests d'intégration

3. **Améliorer UX :**
   - Pagination
   - Infinite scroll
   - Cache local (Hive/Isar)
   - Mode offline

4. **Modules Suivants :**
   - Commandes
   - Production
   - Livraisons

---

## Contact Support

Pour tout problème ou question :
- Vérifier les logs backend : console du serveur
- Vérifier les logs Flutter : `flutter logs`
- Vérifier la connexion réseau
- Vérifier que le backend tourne sur le bon port (3000)
