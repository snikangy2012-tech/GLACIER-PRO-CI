# DOCUMENT DE FONCTIONNALITÉS
## Glacier Pro CI - Flutter
### User Stories & Critères d'Acceptation

**Version** : 1.0 MVP  
**Date** : Décembre 2025

---

## 📋 STRUCTURE DU DOCUMENT

1. [Module CRM Client](#1-module-crm-client)
2. [Module Commandes](#2-module-commandes)
3. [Module Production](#3-module-production)
4. [Module Livraison](#4-module-livraison)
5. [Module Stocks](#5-module-stocks)
6. [Module Finance](#6-module-finance)
7. [Module Analytics](#7-module-analytics)
8. [Portail Client](#8-portail-client)
9. [Packages Flutter Requis](#9-packages-flutter-requis)

---

## 1. MODULE CRM CLIENT

### US-CRM-001 : Créer un client

**En tant qu'** admin  
**Je veux** créer une fiche client  
**Afin de** gérer ma base clients B2B

**Critères d'acceptation** :
- ✅ Form avec validation :
  - Nom (obligatoire, 3-100 caractères)
  - Type établissement (dropdown : restaurant, hôtel, café, bar)
  - Adresse avec autocomplete Google Places
  - Position GPS (lat/lng) via google_maps_flutter
  - Contact téléphone (format CI : +225 XX XX XX XX XX)
  - Email (format valide)
  - Prix unitaire personnalisé (FCFA)
- ✅ Upload photo établissement (image_picker)
- ✅ Bouton "Enregistrer" disabled si form invalide
- ✅ Snackbar succès après création
- ✅ Navigation automatique vers détails client

**Packages Flutter** :
```yaml
flutter_form_builder: ^9.1.0
form_builder_validators: ^9.1.0
google_places_flutter: ^2.0.0
google_maps_flutter: ^2.5.0
image_picker: ^1.0.5
```

---

### US-CRM-002 : Visualiser liste clients

**En tant qu'** admin  
**Je veux** voir tous mes clients  
**Afin de** avoir une vue d'ensemble

**Critères d'acceptation** :
- ✅ Liste avec cards Material 3
- ✅ Affichage : photo, nom, type, adresse, statut
- ✅ Badge couleur selon statut (actif=vert, inactif=gris)
- ✅ Barre recherche en temps réel
- ✅ Filtres : statut, type établissement
- ✅ Tri : nom, date création, CA
- ✅ Infinite scroll avec pagination (20/page)
- ✅ Pull-to-refresh
- ✅ Skeleton loader pendant chargement

**Packages** :
```yaml
infinite_scroll_pagination: ^4.0.0
skeletonizer: ^1.0.1
```

---

### US-CRM-003 : Modifier un client

**En tant qu'** admin  
**Je veux** modifier les infos d'un client  
**Afin de** maintenir les données à jour

**Critères d'acceptation** :
- ✅ Form pré-rempli avec données existantes
- ✅ Même validation que création
- ✅ Historique modifications (audit log)
- ✅ Confirmation avant sauvegarde
- ✅ Rollback si erreur

---

### US-CRM-004 : Voir historique client

**En tant qu'** admin  
**Je veux** voir l'historique d'un client  
**Afin de** analyser notre relation

**Critères d'acceptation** :
- ✅ Timeline Material avec icônes
- ✅ Types événements : commande, livraison, paiement, note
- ✅ Filtres : type, période
- ✅ Total CA client
- ✅ Nombre commandes
- ✅ Dernière commande

**Packages** :
```yaml
timeline_tile: ^2.0.0
```

---

## 2. MODULE COMMANDES

### US-CMD-001 : Créer une commande

**En tant qu'** admin  
**Je veux** créer une commande  
**Afin de** enregistrer la demande d'un client

**Critères d'acceptation** :
- ✅ Autocomplete client avec recherche
- ✅ Affichage prix unitaire client
- ✅ Quantité avec stepper (+/- buttons)
- ✅ Date livraison avec calendar_date_picker2
- ✅ Heure livraison (default 6h00)
- ✅ Calcul prix total auto
- ✅ Commentaire optionnel
- ✅ Validation stock disponible
- ✅ Vérification capacité production

**Packages** :
```yaml
calendar_date_picker2: ^1.0.0
flutter_typeahead: ^5.0.0
```

---

### US-CMD-002 : Suivre statut commande

**En tant qu'** admin/client  
**Je veux** voir le statut d'une commande  
**Afin de** suivre sa progression

**Critères d'acceptation** :
- ✅ Stepper Material affichant 6 étapes :
  1. Brouillon
  2. Confirmée
  3. En Production
  4. En Livraison
  5. Livrée
  6. Facturée
- ✅ Étape active en couleur
- ✅ Timestamp pour chaque transition
- ✅ Refresh auto toutes les 30s si en_livraison
- ✅ Badge statut couleur

---

### US-CMD-003 : Configurer commande récurrente

**En tant qu'** client  
**Je veux** configurer une commande récurrente  
**Afin de** ne pas commander tous les jours

**Critères d'acceptation** :
- ✅ Switch "Commande récurrente"
- ✅ Fréquence : quotidien, hebdomadaire
- ✅ Jours de la semaine (si hebdomadaire)
- ✅ Quantité par défaut
- ✅ Génération auto à 18h (backend cron)
- ✅ Notification confirmation à client
- ✅ Possibilité modifier/annuler avant 20h

**Packages** :
```yaml
flutter_local_notifications: ^17.0.0
```

---

### US-CMD-004 : Annuler une commande

**En tant qu'** admin  
**Je veux** annuler une commande  
**Afin de** gérer les imprévus

**Critères d'acceptation** :
- ✅ Bouton "Annuler" si statut < "En Production"
- ✅ Dialogue confirmation avec motif obligatoire
- ✅ Raisons prédéfinies + option "Autre"
- ✅ Notification client par SMS/Email
- ✅ Historique annulation visible

---

## 3. MODULE PRODUCTION

### US-PROD-001 : Générer planning production

**En tant qu'** admin  
**Je veux** un planning auto  
**Afin de** savoir combien produire

**Critères d'acceptation** :
- ✅ Cron job backend à 20h
- ✅ Calcul : `∑(commandes J+1) + 10% buffer`
- ✅ Liste détaillée par client
- ✅ Alerte si quantité > 600 cups (capacité max)
- ✅ Possibilité ajustement manuel
- ✅ Génération PDF feuille production

**Packages** :
```yaml
pdf: ^3.10.0
printing: ^5.11.0
```

---

### US-PROD-002 : Suivre production en temps réel

**En tant qu'** opérateur production  
**Je veux** saisir la progression  
**Afin de** suivre l'avancement

**Critères d'acceptation** :
- ✅ Saisie progressive toutes les 2h
- ✅ LinearProgressIndicator
- ✅ Pourcentage affiché (ex: 24%)
- ✅ Estimation heure fin basée sur taux
- ✅ Alerte si retard prévu
- ✅ Bouton "Terminer production"

---

### US-PROD-003 : Contrôle qualité

**En tant qu'** opérateur  
**Je veux** faire un contrôle qualité  
**Afin d'** assurer la qualité des cups

**Critères d'acceptation** :
- ✅ Checklist 5 points :
  - Température frigo (-18°C)
  - Qualité eau (claire, purifiée)
  - Emballage intact
  - Étiquettes correctes
  - Propreté machine
- ✅ Photo obligatoire si anomalie
- ✅ Upload Cloudinary
- ✅ Notification admin si 2+ anomalies/semaine

**Packages** :
```yaml
camera: ^0.10.5
cloudinary_flutter: ^1.0.0
```

---

## 4. MODULE LIVRAISON

### US-LIV-001 : Optimiser tournée

**En tant qu'** admin  
**Je veux** optimiser les tournées  
**Afin de** réduire le temps/carburant

**Critères d'acceptation** :
- ✅ Affichage carte google_maps_flutter
- ✅ Markers pour chaque livraison
- ✅ Algorithme TSP (Nearest Neighbor)
- ✅ Polylines affichant itinéraire optimal
- ✅ Distance totale calculée
- ✅ Temps estimé
- ✅ Export itinéraire vers Google Maps app

**Packages** :
```yaml
google_maps_flutter: ^2.5.0
flutter_polyline_points: ^2.0.0
url_launcher: ^6.2.0
```

---

### US-LIV-002 : Navigation GPS livreur

**En tant que** livreur  
**Je veux** naviguer vers les clients  
**Afin de** livrer efficacement

**Critères d'acceptation** :
- ✅ Liste livraisons triée par ordre optimal
- ✅ Card par livraison : nom, adresse, quantité
- ✅ Bouton "Naviguer" → ouvre Google Maps
- ✅ Geofencing 100m → auto "Arrivé"
- ✅ Tracking GPS temps réel (refresh 30s)
- ✅ Mode offline avec Hive

**Packages** :
```yaml
geolocator: ^11.0.0
location: ^5.0.0
hive_flutter: ^1.1.0
connectivity_plus: ^5.0.0
```

---

### US-LIV-003 : Capturer preuve livraison

**En tant que** livreur  
**Je veux** capturer la signature  
**Afin d'** avoir une preuve

**Critères d'acceptation** :
- ✅ Écran signature_pad
- ✅ Bouton "Effacer" et "Valider"
- ✅ Prise photo livraison (optionnel)
- ✅ Horodatage GPS automatique
- ✅ Upload async Cloudinary
- ✅ Retry automatique si fail
- ✅ Mise à jour statut → "Livrée"

**Packages** :
```yaml
signature: ^5.4.0
camera: ^0.10.5
cloudinary_flutter: ^1.0.0
```

---

### US-LIV-004 : Gérer incident livraison

**En tant que** livreur  
**Je veux** signaler un incident  
**Afin d'** informer l'admin

**Critères d'acceptation** :
- ✅ Bouton "Signaler incident"
- ✅ Types : client absent, adresse erronée, refus
- ✅ Photo obligatoire
- ✅ Commentaire
- ✅ Notification push admin instantanée
- ✅ Workflow résolution (rappel client, nouvelle livraison)

---

## 5. MODULE STOCKS

### US-STK-001 : Voir niveaux stocks

**En tant qu'** admin  
**Je veux** voir mes stocks  
**Afin de** anticiper réapprovisionnement

**Critères d'acceptation** :
- ✅ Cards par article (gobelets, films, étiquettes)
- ✅ Quantité actuelle vs min/max
- ✅ Indicateur couleur :
  - Vert : > 50% stock max
  - Orange : entre min et 50%
  - Rouge : < min
- ✅ Jours restants (ML moyenne consommation)
- ✅ Valeur stock en FCFA

---

### US-STK-002 : Enregistrer mouvement stock

**En tant qu'** admin  
**Je veux** enregistrer entrées/sorties  
**Afin de** suivre les mouvements

**Critères d'acceptation** :
- ✅ Form : type (entrée/sortie/ajustement)
- ✅ Article (dropdown)
- ✅ Quantité (stepper)
- ✅ Motif obligatoire
- ✅ Mise à jour stock auto
- ✅ Historique avec DataTable

**Packages** :
```yaml
data_table_2: ^2.5.0
```

---

### US-STK-003 : Recevoir alertes stock bas

**En tant qu'** admin  
**Je veux** être alerté stock bas  
**Afin de** commander à temps

**Critères d'acceptation** :
- ✅ Vérification quotidienne (cron 9h)
- ✅ Email si stock < minimum
- ✅ Push notification mobile
- ✅ Calcul quantité recommandée
- ✅ Liste fournisseurs avec prix

**Packages** :
```yaml
firebase_messaging: ^14.7.0
flutter_local_notifications: ^17.0.0
```

---

## 6. MODULE FINANCE

### US-FIN-001 : Générer facture automatique

**En tant qu'** admin  
**Je veux** une facture auto après livraison  
**Afin de** gagner du temps

**Critères d'acceptation** :
- ✅ Trigger : commande statut = "Livrée"
- ✅ Numérotation auto : FACT-2025-0001
- ✅ Template PDF professionnel :
  - Logo Glacier Pro CI
  - Infos société
  - Infos client
  - Détails commande
  - Montant HT
  - TVA 18%
  - Total TTC
- ✅ Email auto avec PDF attaché
- ✅ Stockage PDF Cloudinary

**Packages** :
```yaml
pdf: ^3.10.0
printing: ^5.11.0
mailer: ^6.0.0
```

---

### US-FIN-002 : Enregistrer paiement

**En tant qu'** admin  
**Je veux** enregistrer un paiement  
**Afin de** suivre mes encaissements

**Critères d'acceptation** :
- ✅ Form : facture (autocomplete)
- ✅ Montant (pré-rempli avec montant dû)
- ✅ Mode : espèces, virement, Orange Money, MTN
- ✅ Date paiement (date picker)
- ✅ Preuve upload (photo/scan)
- ✅ Réconciliation auto si montant = total
- ✅ Mise à jour statut facture

---

### US-FIN-003 : Voir tableau de bord financier

**En tant qu'** admin  
**Je veux** un dashboard financier  
**Afin de** piloter mon activité

**Critères d'acceptation** :
- ✅ KPIs :
  - CA du mois en cours
  - Créances totales
  - Factures en retard (nombre + montant)
  - DSO (Days Sales Outstanding)
- ✅ Graphique CA mensuel (LineChart)
- ✅ Graphique créances par client (BarChart)
- ✅ Liste factures impayées
- ✅ Export CSV pour compta

**Packages** :
```yaml
fl_chart: ^0.68.0
csv: ^6.0.0
```

---

## 7. MODULE ANALYTICS

### US-ANA-001 : Dashboard KPIs temps réel

**En tant qu'** admin  
**Je veux** voir mes KPIs  
**Afin de** suivre la performance

**Critères d'acceptation** :
- ✅ Refresh auto toutes les 60s
- ✅ KPI Cards :
  - CA journalier (+ évolution vs J-1)
  - CA mensuel (+ objectif)
  - Clients actifs
  - Cups produits aujourd'hui
  - Taux livraison à temps
  - Créances
- ✅ Graphiques fl_chart :
  - LineChart CA 30 derniers jours
  - BarChart production hebdomadaire
  - PieChart répartition CA par type client
  - Gauge taux satisfaction

**Packages** :
```yaml
fl_chart: ^0.68.0
syncfusion_flutter_gauges: ^25.1.35
```

---

### US-ANA-002 : Générer rapports automatisés

**En tant qu'** admin  
**Je veux** des rapports auto  
**Afin de** gagner du temps

**Critères d'acceptation** :
- ✅ Rapport quotidien (email 18h) :
  - Résumé jour : CA, commandes, livraisons
  - Incidents
  - Stocks critiques
- ✅ Rapport hebdomadaire (lundi 9h) :
  - Performance semaine
  - Top 5 clients
  - Alertes
- ✅ Rapport mensuel (1er du mois) :
  - CA détaillé
  - Rentabilité
  - Objectifs vs réalisé
  - Recommandations

---

## 8. PORTAIL CLIENT

### US-CLI-001 : Commander en ligne

**En tant que** client  
**Je veux** commander en ligne  
**Afin de** ne pas téléphoner

**Critères d'acceptation** :
- ✅ Auth simple : email + password
- ✅ Form commande rapide : quantité, date, commentaire
- ✅ Prix affiché automatiquement
- ✅ Confirmation instantanée
- ✅ Email récapitulatif

---

### US-CLI-002 : Suivre mes commandes

**En tant que** client  
**Je veux** suivre mes commandes  
**Afin de** savoir quand elles arrivent

**Critères d'acceptation** :
- ✅ Liste commandes avec badges statut
- ✅ Détails commande : quantité, date, prix
- ✅ Tracking temps réel si "En Livraison"
- ✅ ETA (Estimated Time Arrival)
- ✅ Notification SMS arrivée livreur

---

### US-CLI-003 : Télécharger factures

**En tant que** client  
**Je veux** télécharger mes factures  
**Afin de** les archiver

**Critères d'acceptation** :
- ✅ Liste factures avec statuts
- ✅ Filtres : période, statut
- ✅ Bouton télécharger PDF
- ✅ Total impayé affiché
- ✅ Historique paiements

---

## 9. PACKAGES FLUTTER REQUIS

### 9.1 Packages Principaux

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0

  # Navigation
  go_router: ^13.0.0

  # Network
  dio: ^5.4.0
  retrofit: ^4.0.0
  retrofit_generator: ^8.0.0
  dio_cache_interceptor: ^3.5.0
  dio_cache_interceptor_hive_store: ^3.2.0
  pretty_dio_logger: ^1.3.1

  # Storage
  hive: ^2.2.0
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.0
  flutter_secure_storage: ^9.0.0
  drift: ^2.14.0

  # Forms & Validation
  flutter_form_builder: ^9.1.0
  form_builder_validators: ^9.1.0

  # UI Components
  flutter_screenutil: ^5.9.0
  google_fonts: ^6.1.0
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  skeletonizer: ^1.0.1
  flutter_svg: ^2.0.9
  badges: ^3.1.2
  
  # Maps & Location
  google_maps_flutter: ^2.5.0
  google_maps_flutter_web: ^0.5.5
  google_places_flutter: ^2.0.0
  geolocator: ^11.0.0
  location: ^5.0.0
  flutter_polyline_points: ^2.0.0
  geocoding: ^2.1.1

  # Media
  camera: ^0.10.5
  image_picker: ^1.0.5
  signature: ^5.4.0
  image_cropper: ^5.0.0
  flutter_image_compress: ^2.1.0

  # PDF & Documents
  pdf: ^3.10.0
  printing: ^5.11.0
  flutter_pdfview: ^1.3.0

  # Charts
  fl_chart: ^0.68.0
  syncfusion_flutter_charts: ^25.1.35
  syncfusion_flutter_gauges: ^25.1.35

  # Notifications
  firebase_core: ^2.24.0
  firebase_messaging: ^14.7.0
  flutter_local_notifications: ^17.0.0

  # Date & Time
  intl: ^0.19.0
  calendar_date_picker2: ^1.0.0
  time_range_picker: ^2.2.0

  # Utils
  url_launcher: ^6.2.0
  share_plus: ^7.2.0
  connectivity_plus: ^5.0.0
  permission_handler: ^11.2.0
  package_info_plus: ^5.0.0
  device_info_plus: ^9.1.0
  
  # UI Helpers
  flutter_typeahead: ^5.0.0
  infinite_scroll_pagination: ^4.0.0
  pull_to_refresh: ^2.0.0
  timeline_tile: ^2.0.0
  data_table_2: ^2.5.0
  dropdown_search: ^5.0.6
  
  # Loading & Progress
  flutter_spinkit: ^5.2.0
  percent_indicator: ^4.2.3
  
  # Error Handling
  sentry_flutter: ^7.14.0

  # JSON
  json_annotation: ^4.8.1
  freezed_annotation: ^2.4.1

  # Cloud Storage
  cloudinary_flutter: ^1.0.0
  
  # CSV Export
  csv: ^6.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter

  # Code Generation
  build_runner: ^2.4.6
  riverpod_generator: ^2.3.0
  retrofit_generator: ^8.0.0
  json_serializable: ^6.7.1
  freezed: ^2.4.6
  hive_generator: ^2.0.1
  drift_dev: ^2.14.0

  # Linting
  flutter_lints: ^3.0.1
  very_good_analysis: ^5.1.0

  # Testing
  mocktail: ^1.0.1
  integration_test:
    sdk: flutter
```

### 9.2 Organisation des Packages

**State Management** :
- `flutter_riverpod` : État global
- `riverpod_annotation` : Code generation

**Network** :
- `dio` : HTTP client
- `retrofit` : API type-safe
- `dio_cache_interceptor` : Cache HTTP

**Storage** :
- `hive` : NoSQL rapide
- `shared_preferences` : Key-value
- `flutter_secure_storage` : Tokens sécurisés
- `drift` : SQL si besoin

**Maps** :
- `google_maps_flutter` : Cartes
- `geolocator` : GPS
- `location` : Background tracking

**Media** :
- `camera` : Photos
- `signature` : Signature digitale
- `image_picker` : Galerie

**PDF** :
- `pdf` : Génération
- `printing` : Impression

**Charts** :
- `fl_chart` : Gratuit, moderne
- `syncfusion_flutter_charts` : Pro (payant en prod)

---

## 🎯 CONCLUSION

Ce document détaille **toutes les fonctionnalités** du MVP avec :
- ✅ User stories claires
- ✅ Critères d'acceptation précis
- ✅ Packages Flutter requis
- ✅ Exemples de code

**Prochaines étapes** :
1. Valider ces user stories
2. Prioriser pour sprints
3. Créer tasks techniques
4. Commencer développement

---

*Document de Fonctionnalités - Version 1.0 - Flutter Edition*
