# 🚀 Guide de Lancement - Application Windows Desktop

## Configuration Terminée ✅

Votre application Flutter est maintenant configurée pour Windows Desktop !

**Avantages de Windows Desktop :**
- ✅ Pas de problème CORS
- ✅ Performance native
- ✅ Accès complet aux API système
- ✅ Débogage facile

---

## Prérequis

### 1. Backend en cours d'exécution

Le backend doit tourner sur `http://localhost:3000`

**Dans un terminal :**
```bash
cd backend
npm run dev
```

**Vérification :**
```bash
curl http://localhost:3000/api/health
```

Résultat attendu : `{"status":"ok","timestamp":"..."}`

---

## Lancer l'Application Windows

### Méthode 1 : Ligne de Commande (Recommandé)

**Dans le terminal, à la racine du projet :**

```bash
flutter run -d windows
```

### Méthode 2 : Mode Release (Plus rapide)

```bash
flutter run -d windows --release
```

### Méthode 3 : VSCode

1. Ouvrir VSCode
2. En bas à droite, cliquer sur le device sélectionné
3. Choisir "Windows (desktop)"
4. Appuyer sur F5 ou cliquer sur "Run > Start Debugging"

---

## Première Utilisation

### 1. L'application démarre

- Un splash screen s'affiche avec le logo Glacier Pro CI
- Navigation automatique vers le login

### 2. Écran de Login

**Identifiants de test :**
- **Email :** `admin@glacier.ci`
- **Password :** `admin123`

Cliquez sur "Connexion"

### 3. Dashboard

Une fois connecté, vous verrez :
- Message de bienvenue : "Bienvenue, Administrateur! 👋"
- Votre rôle : "Role: admin"
- 4 cartes de statistiques :
  - **Clients : 3** ← Cliquez ici pour accéder au module
  - Commandes : 0
  - Production : 0 cups
  - Livraisons : 0

### 4. Module Clients

Cliquez sur la carte "Clients" pour accéder à la gestion des clients.

**Fonctionnalités disponibles :**

✅ **Voir la liste** : 3 clients pré-chargés
- Restaurant Le Palmier
- Hôtel Ivoire
- Café des Arts

✅ **Rechercher** : Taper dans la barre de recherche

✅ **Filtrer** :
- Par type (Restaurant, Hôtel, Café, Bar)
- Par statut (Actif, Inactif, Prospect)

✅ **Créer un client** : Bouton "+" en bas à droite

✅ **Modifier un client** : Cliquer sur une carte client

✅ **Supprimer un client** : Menu ⋮ > Supprimer

---

## Résolution de Problèmes

### ❌ Erreur "Connection refused" ou "Network Error"

**Cause :** Le backend n'est pas démarré

**Solution :**
```bash
cd backend
npm run dev
```

Attendez de voir :
```
✅ Server running on port 3000
🔗 API: http://localhost:3000/api
📊 Health: http://localhost:3000/api/health
```

### ❌ L'app ne démarre pas ou crash au lancement

**Solution :**
```bash
# Nettoyer le cache
flutter clean

# Récupérer les dépendances
flutter pub get

# Relancer
flutter run -d windows
```

### ❌ Erreur "No devices found"

**Solution :**
```bash
# Activer Windows Desktop
flutter config --enable-windows-desktop

# Vérifier
flutter devices
```

Vous devriez voir :
```
Windows (desktop) • windows • windows-x64 • Microsoft Windows [version ...]
```

### ❌ Erreur lors du login

**Vérifications :**
1. Backend tourne sur port 3000
2. Identifiants corrects :
   - Email: `admin@glacier.ci`
   - Password: `admin123`
3. Pas de firewall bloquant localhost

---

## Raccourcis Clavier

### Pendant le Développement

- **r** : Hot reload (recharger sans redémarrer)
- **R** : Hot restart (redémarrer l'app)
- **q** : Quitter
- **h** : Aide
- **d** : Détacher (continuer en arrière-plan)

### Dans l'Application

- **Ctrl+Q** : Quitter l'app
- **F11** : Plein écran (si activé)

---

## Build de Production

Pour créer un fichier .exe distribuable :

```bash
flutter build windows --release
```

L'exécutable sera dans :
```
build\windows\x64\runner\Release\glacier_pro_ci.exe
```

Vous pouvez le distribuer avec les DLL dans le même dossier.

---

## Commandes Utiles

### Vérifier la Configuration

```bash
flutter doctor -v
```

### Lister les Devices

```bash
flutter devices
```

### Voir les Logs en Temps Réel

```bash
flutter run -d windows -v
```

### Mode Debug avec DevTools

```bash
flutter run -d windows --observatory-port=8888
```

Puis ouvrir : `http://localhost:8888` dans le navigateur

---

## Performance

### Mode Debug (Développement)
- ⚠️ Plus lent, avec outils de debug
- Hot reload activé
- Logs détaillés

```bash
flutter run -d windows
```

### Mode Release (Production)
- ✅ Rapide et optimisé
- Pas de hot reload
- Taille réduite

```bash
flutter run -d windows --release
```

### Mode Profile (Analyse de Performance)
- Pour analyser les performances
- Profiling activé

```bash
flutter run -d windows --profile
```

---

## Tester le Module Clients

### Scénario de Test Complet

1. **Connexion**
   - Lancer l'app Windows
   - Login avec `admin@glacier.ci` / `admin123`
   - Vérifier navigation vers Dashboard

2. **Accéder aux Clients**
   - Cliquer sur carte "Clients"
   - Vérifier que 3 clients s'affichent

3. **Recherche**
   - Taper "palmier" dans la recherche
   - Vérifier qu'un seul client apparaît
   - Cliquer sur le X du chip pour effacer

4. **Filtres**
   - Cliquer sur l'icône filtre
   - Sélectionner Type = "Restaurant"
   - Appliquer
   - Vérifier qu'un seul client s'affiche

5. **Créer un Client**
   - Cliquer sur le bouton "+"
   - Remplir le formulaire :
     - Nom: Bar Test
     - Type: Bar
     - Téléphone: +225 07 88 99 00 11
     - Email: test@test.ci
     - Prix: 250
   - Enregistrer
   - Vérifier que le client apparaît dans la liste

6. **Modifier un Client**
   - Cliquer sur "Bar Test"
   - Modifier le prix à 300
   - Modifier le statut à "Inactif"
   - Enregistrer
   - Vérifier les modifications

7. **Supprimer un Client**
   - Menu ⋮ sur "Bar Test"
   - Supprimer
   - Confirmer
   - Vérifier la suppression

8. **Déconnexion**
   - Retour au Dashboard
   - Cliquer sur l'icône logout
   - Confirmer
   - Vérifier retour au login

---

## Configuration API

L'URL de l'API est définie dans :
```
lib/core/constants/app_constants.dart
```

```dart
static const String apiBaseUrl = 'http://localhost:3000/api';
```

**Pour changer le port du backend :**
1. Modifier `backend/.env` → `PORT=3001`
2. Modifier `app_constants.dart` → `http://localhost:3001/api`
3. Redémarrer backend et app

---

## Prochaines Étapes

Une fois le module Clients testé :

1. **Migration base de données** : Prisma + PostgreSQL
2. **Module Commandes** : Créer, gérer les commandes
3. **Module Production** : Suivi de production journalière
4. **Module Livraisons** : Carte Google Maps + itinéraires

---

## Documentation

- [MODULE_CLIENTS_COMPLETE.md](./MODULE_CLIENTS_COMPLETE.md) - Documentation module
- [GUIDE_TEST_MODULE_CLIENTS.md](./GUIDE_TEST_MODULE_CLIENTS.md) - Guide de test
- [README_PROJET.md](./README_PROJET.md) - Vue d'ensemble

---

## Commande Rapide de Lancement

**Tout en un :**

```bash
# Terminal 1 : Backend
cd backend && npm run dev

# Terminal 2 : Flutter Windows
flutter run -d windows
```

---

🎉 **L'application est prête à être testée sur Windows !**

Bonne exploration de Glacier Pro CI !
