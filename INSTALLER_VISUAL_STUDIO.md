# ⚠️ Erreur : Visual Studio Toolchain Manquant

## Problème

Vous avez rencontré cette erreur :

```
Error: Unable to find suitable Visual Studio toolchain.
Please run `flutter doctor` for more details.
```

## Cause

Flutter Windows Desktop nécessite **Visual Studio** (pas VSCode !) avec les composants C++ pour compiler les applications natives Windows.

---

## ✅ Solution : Installer Visual Studio

### Option 1 : Visual Studio 2022 Community (Recommandé - Gratuit)

**Téléchargement :**
https://visualstudio.microsoft.com/fr/downloads/

1. **Télécharger Visual Studio 2022 Community**
   - Cliquez sur "Téléchargement gratuit" sous "Community"
   - Taille : ~3-4 GB

2. **Installer avec les bons composants**

   Pendant l'installation, **sélectionnez obligatoirement** :

   ✅ **"Développement Desktop en C++"**

   Dans les détails de droite, assurez-vous d'avoir :
   - ✅ MSVC v143 - VS 2022 C++ x64/x86 build tools
   - ✅ Windows 10/11 SDK
   - ✅ C++ CMake tools for Windows

   **Important :** Décochez tout le reste si vous voulez gagner de l'espace !

3. **Installation**
   - Cliquez sur "Installer"
   - Temps : 10-30 minutes selon votre connexion
   - Espace requis : ~6-8 GB

4. **Vérification**
   ```bash
   flutter doctor -v
   ```

   Vous devriez voir :
   ```
   [✓] Visual Studio - develop for Windows (Visual Studio Community 2022 17.x.x)
       • Visual Studio at C:\Program Files\Microsoft Visual Studio\2022\Community
       • Visual Studio Community 2022 version 17.x.xxxxx.xxx
       • Windows 10 SDK version 10.0.xxxxx.x
   ```

---

## Alternative : Visual Studio Build Tools

Si vous ne voulez pas installer Visual Studio complet :

**Télécharger Build Tools :**
https://visualstudio.microsoft.com/fr/downloads/#build-tools-for-visual-studio-2022

1. Télécharger "Build Tools pour Visual Studio 2022"
2. Lancer l'installateur
3. Sélectionner **"Développement Desktop en C++"**
4. Installer

**Avantage :** Plus léger (~4 GB)
**Inconvénient :** Pas d'IDE Visual Studio

---

## Après Installation

### 1. Redémarrer votre ordinateur
Important pour que Windows détecte les nouveaux outils.

### 2. Vérifier Flutter Doctor

```bash
flutter doctor -v
```

**Avant :**
```
[✗] Visual Studio - develop for Windows
    ✗ Visual Studio not installed
```

**Après (attendu) :**
```
[✓] Visual Studio - develop for Windows
    • Visual Studio Community 2022
    • Windows 10 SDK installed
```

### 3. Nettoyer Flutter et Réessayer

```bash
flutter clean
flutter pub get
flutter run -d windows
```

---

## Vérification Détaillée

Pour voir exactement ce qui manque :

```bash
flutter doctor -v
```

Recherchez la section **Visual Studio** et vérifiez :
- ✅ Visual Studio installé
- ✅ Windows 10/11 SDK présent
- ✅ Visual Studio version 2019 ou 2022

---

## Alternatives si Vous Ne Pouvez Pas Installer Visual Studio

### Option A : Tester sur Android

```bash
# Installer un émulateur Android via Android Studio
flutter run -d <android_device>
```

### Option B : Tester sur Web (avec problème CORS)

```bash
# Lancer Chrome en mode dev (voir SOLUTION_CORS_FLUTTER_WEB.md)
flutter run -d chrome
```

### Option C : Tester sur Mobile Physique

```bash
# Connecter votre téléphone en USB avec le mode développeur activé
flutter run
```

---

## Configuration Minimale Requise

**Pour Windows Desktop Flutter :**
- Windows 10 ou 11
- Visual Studio 2019 ou 2022 (Community, Professional, ou Enterprise)
- Composants C++ installés
- Windows 10 SDK
- ~8-10 GB d'espace disque

---

## Commandes Utiles

### Vérifier l'état de Flutter
```bash
flutter doctor
flutter doctor -v  # Version détaillée
```

### Nettoyer et reconstruire
```bash
flutter clean
flutter pub get
flutter config --no-analytics  # Optionnel
```

### Lister les devices disponibles
```bash
flutter devices
```

### Forcer la détection de Visual Studio
```bash
flutter config --enable-windows-desktop
flutter doctor -v
```

---

## Temps d'Installation Estimé

| Étape | Temps |
|-------|-------|
| Téléchargement VS 2022 | 10-30 min |
| Installation | 10-20 min |
| Redémarrage | 2 min |
| Vérification Flutter | 1 min |
| **Total** | **~30-60 min** |

---

## En Cas de Problème

### Visual Studio installé mais pas détecté

1. **Redémarrer votre PC** (très important !)

2. **Vérifier le PATH**
   ```powershell
   echo $env:PATH
   ```
   Doit contenir quelque chose comme :
   ```
   C:\Program Files\Microsoft Visual Studio\2022\Community\...
   ```

3. **Réinstaller les composants C++**
   - Ouvrir Visual Studio Installer
   - Modifier l'installation
   - Vérifier "Développement Desktop en C++"

### Flutter ne trouve toujours pas VS

```bash
# Forcer la recherche
flutter doctor -v

# Nettoyer le cache Flutter
flutter clean
rm -r C:\Users\VOTRE_USER\AppData\Local\Pub\Cache
flutter pub get
```

---

## Une Fois Visual Studio Installé

**Vous pourrez :**
✅ Compiler des apps Windows natives
✅ Utiliser `flutter run -d windows`
✅ Créer des .exe distribuables
✅ Déboguer avec breakpoints
✅ Profiter des performances natives

---

## Lien Officiel

Documentation Flutter Windows :
https://docs.flutter.dev/get-started/install/windows#install-visual-studio

---

## 🎯 Résumé Rapide

1. ✅ Télécharger Visual Studio 2022 Community
2. ✅ Cocher "Développement Desktop en C++"
3. ✅ Installer (~30 min)
4. ✅ Redémarrer le PC
5. ✅ Lancer `flutter doctor -v`
6. ✅ Tester `flutter run -d windows`

---

**Une fois Visual Studio installé, votre application Glacier Pro CI tournera parfaitement sur Windows ! 🚀**
