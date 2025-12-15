# CAHIER DES CHARGES TECHNIQUE
## Plateforme Glacier Pro CI - Flutter

**Version** : 1.0 MVP  
**Date** : Décembre 2025  
**Stack** : Flutter 3.19+ • Node.js 20+ • PostgreSQL 15+

---

## 📑 TABLE DES MATIÈRES

1. [Présentation Générale](#présentation-générale)
2. [Spécifications Fonctionnelles](#spécifications-fonctionnelles)
3. [Architecture Technique](#architecture-technique)
4. [Spécifications Techniques Détaillées](#spécifications-techniques-détaillées)
5. [Exigences Non-Fonctionnelles](#exigences-non-fonctionnelles)
6. [Planning et Livrables](#planning-et-livrables)

---

## 1. PRÉSENTATION GÉNÉRALE

### 1.1 Contexte

**Glacier Pro CI** : Production et distribution B2B de glaçons en cups  
**Secteur** : CHR (Cafés, Hôtels, Restaurants) - Abidjan  
**Activité** : 500-1500 cups/jour | 10-30 clients | Livraisons matinales

### 1.2 Objectifs

**Digitaliser** :
- Prise de commande → Interface web/mobile
- Planning production → Automatique
- Livraisons → GPS + optimisation
- Facturation → Auto + suivi paiements
- Analytics → Dashboard temps réel

**Stack choisi : Flutter**
- ✅ Un seul codebase : Web + Android + iOS + Desktop
- ✅ 95%+ code partagé
- ✅ Performance native
- ✅ Coûts réduits

### 1.3 Périmètre

**3 Applications** :
1. **Dashboard Web Admin** (Flutter Web)
2. **App Mobile Livreur** (Flutter Android/iOS)
3. **Portail Client Web** (Flutter Web)

**8 Modules** :
CRM • Commandes • Production • Livraison • Stocks • Finance • Analytics • Portail Client

---

## 2. SPÉCIFICATIONS FONCTIONNELLES

### 2.1 Module CRM Client

**Description** : Gestion base clients B2B

**Fonctionnalités** :

| Fonction | Détails Techniques |
|----------|-------------------|
| **CRUD Clients** | • Create, Read, Update, Delete<br>• Validation Dart avec form_builder_validators<br>• État avec Riverpod StateNotifier |
| **Fiche Client** | • Nom, type établissement (dropdown)<br>• Adresse avec autocomplete Google Places<br>• GPS (lat/lng) avec google_maps_flutter<br>• Contact téléphone avec validation<br>• Photo établissement (image_picker) |
| **Contrats** | • Date début/fin (DatePicker)<br>• Prix unitaire personnalisé<br>• Upload PDF (file_picker)<br>• Alertes renouvellement (30 jours avant) |
| **Historique** | • Timeline Material 3<br>• Infinite scroll avec pagination API<br>• Filtres : date, statut, type |
| **Segmentation** | • Tags custom (chips Material)<br>• Filtres multi-critères<br>• Recherche Algolia-style |

**Screens Flutter** :
```dart
lib/features/clients/
├── presentation/
│   ├── screens/
│   │   ├── clients_list_screen.dart
│   │   ├── client_detail_screen.dart
│   │   ├── client_form_screen.dart
│   │   └── client_history_screen.dart
│   ├── widgets/
│   │   ├── client_card.dart
│   │   ├── client_filter_bottom_sheet.dart
│   │   └── client_stats_widget.dart
│   └── providers/
│       └── clients_provider.dart
├── data/
│   ├── repositories/
│   │   └── clients_repository.dart
│   └── models/
│       └── client_dto.dart
└── domain/
    ├── entities/
    │   └── client.dart
    └── use_cases/
        └── get_clients_use_case.dart
```

---

### 2.2 Module Commandes

**Description** : Gestion cycle de commande

**Workflow Statuts** :
```
Brouillon → Confirmée → En Production → En Livraison → Livrée → Facturée
```

**Fonctionnalités** :

| Fonction | Implémentation Flutter |
|----------|----------------------|
| **Prise Commande** | • Form avec flutter_form_builder<br>• Autocomplete client (typeahead)<br>• Quantité avec stepper<br>• Date livraison (calendar_date_picker2)<br>• Calcul prix auto |
| **Commandes Récurrentes** | • Switch "Récurrent"<br>• Fréquence (quotidien/hebdomadaire)<br>• Cron job backend génère à 18h<br>• Notification client pour confirmer |
| **Statuts** | • Enum CommandeStatut<br>• Stepper Material affichage progression<br>• Transitions automatiques (Riverpod listeners)<br>• Historique avec timeline |
| **Modifications** | • Édition si statut < "En production"<br>• Dialogue confirmation annulation<br>• Motif obligatoire (text field)<br>• Audit log automatique |
| **Notifications** | • SMS via API CI (à confirmer, départ, livrée)<br>• Email (confirmation, facture)<br>• Push avec firebase_messaging |

**Screens** :
```dart
lib/features/commandes/
├── presentation/
│   ├── screens/
│   │   ├── commandes_list_screen.dart      // Liste avec filtres
│   │   ├── commande_detail_screen.dart     // Détails + timeline
│   │   ├── commande_form_screen.dart       // Création/édition
│   │   └── commandes_recurrentes_screen.dart
│   └── widgets/
│       ├── commande_status_stepper.dart
│       └── commande_filter_chip.dart
```

---

### 2.3 Module Production

**Fonctionnalités** :

| Fonction | Implémentation |
|----------|---------------|
| **Planning Auto** | • Cron job 20h : `∑(commandes J+1) + 10%`<br>• Provider calcule quantités<br>• Alerte si > 600 cups (capacité max)<br>• Ajustement manuel possible |
| **Feuille Production** | • PDF avec package pdf<br>• Template : date, total, détail/client<br>• Checklist qualité interactive<br>• Signature avec signature package<br>• Génération + preview + print |
| **Suivi Progression** | • Saisie progressive (stepper)<br>• Linear progress indicator<br>• Estimation fin (heure actuelle + taux prod)<br>• Alerte retard (notification locale) |
| **Contrôle Qualité** | • Checklist 5 points (checkbox list)<br>• Photo obligatoire si anomalie (camera)<br>• Stockage Cloudinary<br>• Historique avec filtres |

**Widget Clé** :
```dart
class ProductionPlanningWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planning = ref.watch(productionPlanningProvider);
    
    return planning.when(
      loading: () => Shimmer.fromColors(...),
      data: (plan) => Column(
        children: [
          ProductionSummaryCard(plan),
          ProductionDetailsList(plan.commandes),
          ElevatedButton(
            onPressed: () => _generatePDF(plan),
            child: Text('Générer Feuille Production'),
          ),
        ],
      ),
      error: (e, s) => ErrorWidget(e),
    );
  }
}
```

---

### 2.4 Module Livraison

**App Mobile Livreur** (Flutter Android/iOS)

**Fonctionnalités GPS** :

| Fonction | Packages & Implémentation |
|----------|--------------------------|
| **Optimisation Tournée** | • google_maps_flutter : affichage carte<br>• Google Directions API : itinéraires<br>• flutter_polyline_points : tracer routes<br>• Algorithme : Nearest Neighbor + Google optimize |
| **Navigation** | • geolocator : position temps réel<br>• location : tracking background<br>• Bouton "Naviguer" → url_launcher (Google Maps app)<br>• Refresh position toutes les 30s |
| **Arrivée Client** | • Geofencing (100m radius)<br>• Notification auto "Arrivé"<br>• Timer début livraison<br>• Checklist pré-livraison |
| **Preuve Livraison** | • signature package : signature digitale<br>• camera : photo livraison<br>• Horodatage GPS + timestamp<br>• Upload Cloudinary async<br>• Retry logic si offline |
| **Mode Offline** | • Hive : cache local livraisons<br>• Queue sync automatique<br>• connectivity_plus : détection réseau<br>• Snackbar "Mode hors ligne" |

**Screens Mobile** :
```dart
lib/features/livraison/mobile/
├── screens/
│   ├── tournee_screen.dart           // Liste livraisons du jour
│   ├── map_navigation_screen.dart    // Carte + GPS
│   ├── livraison_detail_screen.dart  // Détails + actions
│   └── signature_screen.dart         // Capture signature
└── widgets/
    ├── livraison_card.dart
    ├── map_markers_widget.dart
    └── signature_pad.dart
```

**État Offline** :
```dart
final offlineQueueProvider = StateNotifierProvider<OfflineQueueNotifier, List<PendingAction>>((ref) {
  return OfflineQueueNotifier(
    ref.read(connectivityProvider),
    ref.read(livraisonRepositoryProvider),
  );
});

class OfflineQueueNotifier extends StateNotifier<List<PendingAction>> {
  // Stocke actions en local (Hive)
  // Sync auto quand connectivité revient
  void addPendingLivraison(LivraisonData data) {
    state = [...state, PendingAction(type: 'livraison', data: data)];
    _saveToHive();
    _attemptSync();
  }
}
```

---

### 2.5 Module Stocks

**Fonctionnalités** :

| Fonction | Détails |
|----------|---------|
| **Suivi Temps Réel** | • Articles : gobelets, films, étiquettes<br>• Card Material avec indicators<br>• Couleurs : vert (OK), orange (bas), rouge (critique)<br>• État Riverpod avec auto-refresh |
| **Mouvements** | • Types : entrée, sortie, ajustement<br>• Form avec type (dropdown), quantité, motif<br>• Consommation auto production (listener)<br>• DataTable avec tri/filtres |
| **Alertes** | • Vérification quotidienne (cron)<br>• Email si stock < minimum<br>• Calcul jours restants (ML moyenne consommation)<br>• Push notification mobile |
| **Inventaire** | • Scan mode (camera + ML Kit OCR optionnel)<br>• Saisie quantités réelles<br>• Comparaison théorique vs réel<br>• PDF rapport avec signature |

---

### 2.6 Module Finance

**Fonctionnalités** :

| Fonction | Implémentation |
|----------|---------------|
| **Facturation Auto** | • Trigger : livraison complétée<br>• Package pdf : template professionnel<br>• Numérotation : GPC-YYYY-NNNN<br>• TVA 18% Côte d'Ivoire<br>• Email auto avec SendGrid |
| **Suivi Paiements** | • Statuts : non_payee, payee, partiel, retard<br>• Form saisie paiement manuel<br>• Mode : espèces, virement, Orange Money, MTN<br>• Réconciliation auto si montant = total |
| **Relances Auto** | • J+7 : Email rappel aimable<br>• J+14 : SMS relance ferme<br>• J+21 : Email mise en demeure<br>• J+30 : Alerte admin suspension |
| **Rapports** | • CA mensuel avec graphiques (fl_chart)<br>• Créances par client<br>• DSO (Days Sales Outstanding)<br>• Export CSV pour compta |

**PDF Template** :
```dart
Future<pw.Document> generateInvoicePDF(Facture facture) async {
  final pdf = pw.Document();
  final logo = await loadAsset('assets/logo.png');
  
  pdf.addPage(
    pw.Page(
      build: (context) => pw.Column(
        children: [
          pw.Header(level: 0, child: pw.Text('FACTURE')),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('N° ${facture.numero}'),
              pw.Text('Date: ${facture.dateEmission}'),
            ],
          ),
          // ... détails facture
          pw.Table.fromTextArray(data: facture.lignes),
          pw.Row(
            children: [
              pw.Text('Total HT: ${facture.montantHT} FCFA'),
              pw.Text('TVA 18%: ${facture.montantTVA} FCFA'),
              pw.Text('Total TTC: ${facture.montantTTC} FCFA', 
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ],
      ),
    ),
  );
  
  return pdf;
}
```

---

### 2.7 Module Analytics

**Dashboard KPIs** avec **fl_chart**

**Métriques** :

| KPI | Calcul | Visualisation |
|-----|--------|---------------|
| **CA Journalier** | `∑(commandes livrées today)` | Card + évolution vs J-1 |
| **CA Mensuel** | `∑(commandes mois)` | LineChart tendance + objectif |
| **Clients Actifs** | `COUNT(commande < 7j)` | Number + badge |
| **Cups Produits** | Compteur quotidien | BarChart par jour |
| **Taux Livraison** | `Livrées avant 8h / Total × 100` | Circular gauge |
| **Créances** | `∑(factures impayées)` | Card rouge si > seuil |
| **Top 5 Clients** | CA par client (mois) | HorizontalBarChart |

**Widgets** :
```dart
lib/features/analytics/
├── widgets/
│   ├── kpi_card.dart
│   ├── revenue_chart.dart         // LineChart CA
│   ├── production_chart.dart      // BarChart cups
│   ├── delivery_gauge.dart        // Circular %
│   └── top_clients_chart.dart     // Horizontal bars
```

**Rapports Automatisés** :
- **Quotidien** : Email 18h avec résumé
- **Hebdomadaire** : Lundi 9h, performance semaine
- **Mensuel** : 1er du mois, CA détaillé

---

### 2.8 Portail Client

**Flutter Web** accessible aux clients B2B

**Fonctionnalités** :

| Feature | Détails |
|---------|---------|
| **Auth** | • Email/password avec JWT<br>• Récupération par email<br>• Session persistante (Hive) |
| **Commande Rapide** | • Form 3 champs : quantité, date, commentaire<br>• Auto-fill depuis récurrent<br>• Confirmation instantanée |
| **Suivi Commandes** | • Liste avec badges statut<br>• Real-time via WebSocket/Polling<br>• ETA livraison (Google Maps API) |
| **Historique** | • Infinite scroll<br>• Filtres : date, statut<br>• Export CSV |
| **Factures** | • Liste downloadable PDFs<br>• Statuts paiement<br>• Total impayé alert |
| **Support** | • Chat Firebase (firestore)<br>• Formulaire contact<br>• FAQ accordion |

---

## 3. ARCHITECTURE TECHNIQUE

### 3.1 Architecture Globale

```
┌─────────────────────────────────────────────┐
│           FLUTTER APPLICATIONS              │
│                                             │
│  ┌─────────────┐  ┌─────────────┐          │
│  │  Web Admin  │  │ Web Client  │          │
│  │  (Dashboard)│  │  (Portail)  │          │
│  └─────────────┘  └─────────────┘          │
│                                             │
│  ┌─────────────┐  ┌─────────────┐          │
│  │ Mobile      │  │  Desktop    │          │
│  │ Android/iOS │  │  (Optionnel)│          │
│  └─────────────┘  └─────────────┘          │
└─────────────────────────────────────────────┘
                     │
                     │ REST API (JSON)
                     ▼
┌─────────────────────────────────────────────┐
│          BACKEND API (Node.js)              │
│                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │  Express │  │  Prisma  │  │   JWT    │  │
│  │   /      │  │   ORM    │  │   Auth   │  │
│  │  NestJS  │  │          │  │          │  │
│  └──────────┘  └──────────┘  └──────────┘  │
└─────────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────┐
│        DATABASES & SERVICES                 │
│                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │PostgreSQL│  │  Redis   │  │ Firebase │  │
│  │   15+    │  │  Cache   │  │ Messaging│  │
│  └──────────┘  └──────────┘  └──────────┘  │
│                                             │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  │
│  │ Google   │  │   SMS    │  │ SendGrid │  │
│  │   Maps   │  │   API    │  │  Email   │  │
│  └──────────┘  └──────────┘  └──────────┘  │
└─────────────────────────────────────────────┘
```

### 3.2 Stack Détaillée

**Frontend (Flutter 3.19+)** :
```yaml
dependencies:
  # Core
  flutter_riverpod: ^2.5.0
  go_router: ^13.0.0
  
  # Network
  dio: ^5.4.0
  retrofit: ^4.0.0
  
  # Storage
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.0
  
  # UI
  flutter_screenutil: ^5.9.0
  google_fonts: ^6.1.0
  
  # Maps & Location
  google_maps_flutter: ^2.5.0
  geolocator: ^11.0.0
  
  # Media
  camera: ^0.10.5
  image_picker: ^1.0.5
  signature: ^5.4.0
  
  # Documents
  pdf: ^3.10.0
  printing: ^5.11.0
  
  # Charts
  fl_chart: ^0.68.0
  
  # Notifications
  firebase_messaging: ^14.7.0
  
  # Utils
  intl: ^0.19.0
  url_launcher: ^6.2.0
```

**Backend (Node.js 20+)** :
```json
{
  "dependencies": {
    "express": "^4.18.0",
    "@nestjs/core": "^10.3.0",
    "typescript": "^5.3.0",
    "@prisma/client": "^5.8.0",
    "jsonwebtoken": "^9.0.0",
    "bcrypt": "^5.1.0",
    "zod": "^3.22.0",
    "redis": "^4.6.0",
    "nodemailer": "^6.9.0",
    "node-cron": "^3.0.0"
  }
}
```

### 3.3 Modèle de Données (PostgreSQL)

**Schéma Principal** :

```sql
-- Users
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL, -- admin, livreur, client
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Clients
CREATE TABLE clients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  nom VARCHAR(255) NOT NULL,
  type VARCHAR(50), -- restaurant, hotel, cafe, bar
  adresse TEXT,
  lat DECIMAL(10, 8),
  lng DECIMAL(11, 8),
  contact VARCHAR(20),
  email VARCHAR(255),
  statut VARCHAR(50) DEFAULT 'actif', -- actif, inactif, prospect
  prix_unitaire DECIMAL(10, 2),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Commandes
CREATE TABLE commandes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  numero VARCHAR(50) UNIQUE NOT NULL, -- GPC-2025-0001
  client_id UUID REFERENCES clients(id),
  quantite INTEGER NOT NULL,
  prix_unitaire DECIMAL(10, 2),
  montant_total DECIMAL(10, 2),
  date_livraison DATE,
  statut VARCHAR(50) DEFAULT 'brouillon', -- brouillon, confirmee, en_production, en_livraison, livree, facturee
  commentaire TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Productions
CREATE TABLE productions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  date DATE NOT NULL,
  quantite_prevue INTEGER,
  quantite_produite INTEGER DEFAULT 0,
  heure_debut TIMESTAMP,
  heure_fin TIMESTAMP,
  operateur_id UUID REFERENCES users(id),
  statut VARCHAR(50) DEFAULT 'planifiee', -- planifiee, en_cours, terminee
  created_at TIMESTAMP DEFAULT NOW()
);

-- Livraisons
CREATE TABLE livraisons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  commande_id UUID REFERENCES commandes(id),
  livreur_id UUID REFERENCES users(id),
  heure_depart TIMESTAMP,
  heure_arrivee TIMESTAMP,
  heure_livraison TIMESTAMP,
  signature_url TEXT,
  photo_url TEXT,
  statut VARCHAR(50) DEFAULT 'planifiee', -- planifiee, en_route, arrivee, livree, incident
  created_at TIMESTAMP DEFAULT NOW()
);

-- Factures
CREATE TABLE factures (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  numero VARCHAR(50) UNIQUE NOT NULL, -- FACT-2025-0001
  commande_id UUID REFERENCES commandes(id),
  montant_ht DECIMAL(10, 2),
  taux_tva DECIMAL(5, 4) DEFAULT 0.18,
  montant_ttc DECIMAL(10, 2),
  date_emission DATE DEFAULT CURRENT_DATE,
  date_echeance DATE,
  statut VARCHAR(50) DEFAULT 'non_payee', -- non_payee, payee, partiellement_payee, en_retard
  pdf_url TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Stocks
CREATE TABLE stocks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article VARCHAR(100) NOT NULL, -- gobelets, films, etiquettes
  quantite_actuelle INTEGER DEFAULT 0,
  quantite_minimum INTEGER DEFAULT 1000,
  quantite_maximum INTEGER DEFAULT 10000,
  prix_unitaire DECIMAL(10, 2),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Mouvements Stock
CREATE TABLE mouvements_stock (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  stock_id UUID REFERENCES stocks(id),
  type VARCHAR(50) NOT NULL, -- entree, sortie, ajustement
  quantite INTEGER,
  motif TEXT,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMP DEFAULT NOW()
);
```

### 3.4 Sécurité

**Authentification** :
```dart
// Flutter - JWT Storage
class AuthService {
  final FlutterSecureStorage _storage = FlutterSecureStorage();
  
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }
  
  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }
  
  Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }
}

// Dio Interceptor
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await AuthService().getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
```

**Backend Security** :
- JWT avec access token (15 min) + refresh token (7 jours)
- Bcrypt hashing mots de passe (12 rounds)
- Rate limiting : 100 req/min par IP
- HTTPS obligatoire (Let's Encrypt)
- CORS configuré
- Validation Zod sur toutes les entrées
- SQL injection protection (Prisma ORM)

---

## 4. EXIGENCES NON-FONCTIONNELLES

### 4.1 Performance

| Métrique | Objectif |
|----------|----------|
| Temps réponse API | < 200ms (95e percentile) |
| Chargement page | < 2s (FCP) |
| Refresh dashboard | < 1s (cache) |
| Génération PDF | < 3s |
| Upload photo mobile | < 5s |

### 4.2 Disponibilité

- **Uptime** : 99.5% (43h downtime/an max)
- **Backups** : Quotidiens automatiques, rétention 30j
- **RTO** : < 4h (Recovery Time)
- **RPO** : < 1h (Recovery Point)

### 4.3 Scalabilité

- **Utilisateurs** : 50+ simultanés
- **Clients** : Architecture pour 500+ B2B
- **Commandes** : 10k+/mois
- **Livreurs** : 10+ simultanés
- **Stockage** : 100 Go images

### 4.4 Compatibilité

**Web** :
- Chrome/Edge 90+
- Firefox 88+
- Safari 14+

**Mobile** :
- Android 8.0+ (API 26+)
- iOS 13+ (Phase 3)

**Résolutions** :
- Mobile : 320px - 768px
- Tablet : 768px - 1024px
- Desktop : 1024px+

---

## 5. PLANNING ET LIVRABLES

### 5.1 Méthodologie

**Agile Scrum** :
- Sprints : 2 semaines
- Daily standups : 15 min
- Sprint review : Démo
- Sprint retro : Amélioration
- Tests continus
- CI/CD GitHub Actions

### 5.2 Planning MVP (8 semaines)

| Sprint | Objectifs | Livrables |
|--------|-----------|-----------|
| **S1-2** | Setup + Auth | ✓ Projet Flutter configuré<br>✓ Backend API auth<br>✓ Theme Material 3<br>✓ Navigation |
| **S3-4** | CRM + Commandes | ✓ Module CRM fonctionnel<br>✓ Formulaires commandes<br>✓ Workflow statuts |
| **S5-6** | Production + Livraison | ✓ Planning production<br>✓ App mobile livreur<br>✓ GPS + Signature |
| **S7-8** | Finance + Analytics | ✓ Facturation PDF<br>✓ Dashboard KPIs<br>✓ MVP en production |

### 5.3 Livrables Finaux

1. **Application Web** : Déployée sur Vercel
2. **App Mobile** : APK Android disponible
3. **API Backend** : Documentée (Swagger)
4. **Base de données** : Hébergée avec backups
5. **Documentation** : Guide utilisateur + technique
6. **Tests** : Suite automatisée (>70% coverage)
7. **Formation** : Session équipe (2h)
8. **Support** : 30 jours post-lancement

---

## 6. DÉPLOIEMENT

### 6.1 Environnements

**Dev** :
- Flutter : Local (Hot reload)
- Backend : Docker local
- DB : PostgreSQL local

**Staging** :
- Flutter Web : Vercel preview
- Backend : Railway staging
- DB : Supabase staging

**Production** :
- Flutter Web : Vercel
- Flutter Mobile : Google Play + TestFlight
- Backend : Railway/Render
- DB : Supabase prod

### 6.2 Commands

```bash
# Flutter Web
flutter build web --release
vercel deploy

# Flutter Android
flutter build apk --release
# Upload to Play Console

# Flutter iOS
flutter build ios --release
# Upload to TestFlight

# Backend
npm run build
npm run deploy
```

---

## 🎯 CONCLUSION

Ce cahier des charges constitue le référentiel technique complet pour le développement de la plateforme Glacier Pro CI avec Flutter.

**Avantages Flutter** :
✅ Un seul codebase pour toutes les plateformes  
✅ Développement rapide avec hot reload  
✅ Performance native  
✅ UI moderne Material Design 3  
✅ Écosystème riche (40k+ packages)  

**Prochaines étapes** :
1. Valider ce cahier des charges
2. Setup projet Flutter
3. Commencer Sprint 1

---

*Cahier des Charges - Version 1.0 - Flutter Edition*
