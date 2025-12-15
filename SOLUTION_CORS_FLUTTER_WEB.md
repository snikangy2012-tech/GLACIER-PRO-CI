# Solution : Erreur de Connexion Flutter Web

## Problème Identifié

Lorsque vous testez l'application avec **Flutter Web** (Chrome), vous obtenez cette erreur :

```
DioError ║ DioExceptionType.connectionError
The connection errored: The XMLHttpRequest onError callback was called.
This typically indicates an error on the network layer.
```

**Cause** : Le navigateur bloque les requêtes CORS de `http://localhost:XXXX` (Flutter Web) vers `http://localhost:3000` (Backend).

## Solutions

### ✅ Solution 1 : Tester sur Mobile/Desktop (RECOMMANDÉ)

Les applications natives Flutter (Android, iOS, Windows, macOS) **n'ont pas de problème CORS**.

```bash
# Lister les devices disponibles
flutter devices

# Android
flutter run -d <device_id>

# Windows Desktop
flutter run -d windows

# macOS
flutter run -d macos
```

### ✅ Solution 2 : Utiliser Chrome avec CORS Désactivé (Développement uniquement)

**Windows** :
```bash
# Fermer tous les Chrome ouverts d'abord
# Puis lancer :
"C:\Program Files\Google\Chrome\Application\chrome.exe" --user-data-dir="C:/Chrome dev session" --disable-web-security --disable-site-isolation-trials
```

Ensuite :
```bash
flutter run -d chrome
```

**⚠️ ATTENTION** : Ne jamais naviguer sur internet avec Chrome en mode --disable-web-security !

### ✅ Solution 3 : Configurer CORS Backend (Déjà fait !)

Le backend est déjà configuré pour accepter les requêtes CORS :

```javascript
// backend/src/index.js
app.use(cors({
  origin: process.env.CORS_ORIGIN?.split(',') || '*',
  credentials: true,
}));
```

Dans le fichier `.env` :
```env
CORS_ORIGIN=http://localhost:*,http://127.0.0.1:*
```

### ✅ Solution 4 : Utiliser 127.0.0.1 au lieu de localhost

Certains navigateurs différencient `localhost` de `127.0.0.1`.

**Modifier `lib/core/constants/app_constants.dart` :**

```dart
// AVANT
static const String apiBaseUrl = 'http://localhost:3000/api';

// APRÈS
static const String apiBaseUrl = 'http://127.0.0.1:3000/api';
```

Puis redémarrer l'app Flutter.

## Recommandation

Pour le développement Flutter :

1. **Priorité 1** : Utiliser un émulateur Android/iOS ou Windows Desktop
2. **Priorité 2** : Si Web obligatoire, utiliser Chrome avec --disable-web-security
3. **En production** : Déployer le backend avec un vrai domaine et configurer CORS proprement

## Vérification Backend

Le backend tourne-t-il correctement ?

```bash
# Test rapide
curl http://localhost:3000/api/health
```

Résultat attendu :
```json
{
  "status": "ok",
  "timestamp": "2025-12-15T18:00:00.000Z"
}
```

## Debug Flutter

Si le problème persiste :

```bash
# Voir les logs détaillés
flutter run -v

# Nettoyer et rebuild
flutter clean
flutter pub get
flutter run
```

## Configuration Actuelle

- ✅ Backend : Port 3000
- ✅ CORS : Configuré avec origin '*' (permissif en dev)
- ✅ API URL Flutter : `http://localhost:3000/api`

Le backend est opérationnel, c'est juste le navigateur qui bloque les requêtes CORS.

---

**Status** : Utilisez Flutter sur mobile/desktop pour éviter les problèmes CORS !
