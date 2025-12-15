# ⚠️ Erreur : Mode Développeur Windows Requis

## Problème

Vous avez rencontré cette erreur :

```
Error: Building with plugins requires symlink support.

Please enable Developer Mode in your system settings. Run
  start ms-settings:developers
to open settings.
```

## Solution : Activer le Mode Développeur

### Méthode 1 : Commande Automatique (Recommandé)

**Exécutez cette commande dans PowerShell ou CMD :**

```powershell
start ms-settings:developers
```

Cela ouvrira directement les paramètres.

### Méthode 2 : Manuel

1. **Ouvrir les Paramètres Windows**
   - Appuyez sur `Windows + I`
   - OU Cliquez sur Démarrer > Paramètres

2. **Aller dans Mise à jour et sécurité**
   - Cliquez sur "Mise à jour et sécurité"
   - Dans le menu de gauche, cliquez sur "Pour les développeurs"

3. **Activer le Mode Développeur**
   - Basculez l'interrupteur "Mode développeur" sur **Activé**
   - Une fenêtre de confirmation apparaîtra, cliquez sur **Oui**

4. **Redémarrer** (optionnel mais recommandé)
   - Redémarrez votre ordinateur pour que les changements prennent effet

---

## Après Activation

Une fois le mode développeur activé, relancez Flutter :

```bash
flutter run -d windows
```

---

## Pourquoi le Mode Développeur ?

Flutter utilise des **liens symboliques (symlinks)** pour :
- Gérer les plugins
- Optimiser le build
- Partager du code entre plateformes

Windows requiert le Mode Développeur pour créer ces symlinks sans droits administrateur.

---

## Alternative : Lancer en Administrateur

Si vous ne pouvez pas activer le Mode Développeur :

1. Ouvrez **PowerShell en tant qu'administrateur**
   - Clic droit sur PowerShell > Exécuter en tant qu'administrateur

2. Naviguez vers le projet
   ```powershell
   cd c:\Users\ALLAH-PC\glacier_pro_ci
   ```

3. Lancez Flutter
   ```powershell
   flutter run -d windows
   ```

⚠️ **Note** : Cette méthode fonctionne mais n'est pas recommandée pour le développement quotidien.

---

## Vérification

Pour vérifier que tout fonctionne :

```bash
# Nettoyer le cache
flutter clean

# Récupérer les dépendances
flutter pub get

# Lancer l'app
flutter run -d windows
```

---

## En Cas de Problème Persistant

Si l'erreur persiste après activation :

1. **Redémarrez votre ordinateur**

2. **Vérifiez que le Mode Développeur est bien activé**
   ```powershell
   start ms-settings:developers
   ```

3. **Nettoyez complètement le projet**
   ```bash
   flutter clean
   rm -r build/
   flutter pub get
   flutter run -d windows
   ```

4. **Vérifiez les permissions**
   - Assurez-vous que votre utilisateur a les droits sur le dossier du projet

---

## Commande Rapide

**Tout en un (après activation du Mode Développeur) :**

```bash
flutter clean && flutter pub get && flutter run -d windows
```

---

✅ **Une fois le Mode Développeur activé, vous ne devriez plus avoir ce problème !**
