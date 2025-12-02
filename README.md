# 💸 SplitTheBill - Partage d'addition ultra simple

Application mobile Flutter pour partager facilement des additions au restaurant avec Stripe Connect.

## 🎯 Concept

**Le problème** : Partager une addition au restaurant est compliqué et chronophage.

**La solution** : Une app ultra smooth qui permet de :
1. Créer un compte Stripe Connect en 2 secondes
2. Générer un lien de paiement à partager
3. Tes amis paient avec Apple Pay/Google Pay/Carte **sans télécharger l'app**
4. L'argent arrive directement sur ton compte Stripe

## 🚀 Fonctionnalités

### ✅ Déjà implémenté

- **Création de compte Stripe Connect** : Compte Express pour recevoir des paiements
- **Payment Links** : Liens de paiement partageables avec support Apple Pay, Google Pay, carte
- **Partage natif** : Bouton de partage iOS/Android pour envoyer le lien à tes amis
- **Balance en temps réel** : Voir combien d'argent tu as reçu (disponible + en attente)
- **Historique des paiements** : Liste de tous les paiements reçus avec dates et montants
- **Interface française** : 100% en français
- **Multi-plateforme** : iOS, Android, Web, Desktop (Flutter)

### 🎨 Interface

1. **LoginScreen** : Création de compte avec nom + email
2. **CreateBillScreen** : Montant total + nombre de personnes → calcul automatique
3. **ShareScreen** : Partage du lien via SMS, WhatsApp, etc.
4. **BalanceScreen** : Balance disponible + historique des paiements

## 📱 Flow utilisateur

### Pour celui qui crée l'addition (toi)

1. **Télécharge l'app** → Compte Stripe créé automatiquement
2. **Entre le montant** : Ex: 100€ pour 4 personnes = 25€/personne
3. **Partage le lien** : Via SMS, WhatsApp, etc.
4. **Reçois l'argent** : Sur ton compte Stripe
5. **Consulte ta balance** : Dans l'app

### Pour tes amis (sans l'app)

1. **Cliquent sur le lien**
2. **Paient 25€** avec Apple Pay, Google Pay ou carte
3. **C'est tout** ! Pas d'app à télécharger

## 🛠 Stack technique

### Frontend
- **Flutter** : Framework multi-plateforme (iOS/Android/Web/Desktop)
- **Dart** : Langage de programmation
- **Packages** :
  - `http` : API calls
  - `url_launcher` : Ouvrir liens externes
  - `share_plus` : Partage natif

### Backend
- **Node.js** : Runtime JavaScript
- **Vercel** : Hébergement serverless
- **Stripe** : Paiements et Connect

### API Stripe
- **Stripe Connect Express** : Comptes utilisateurs
- **Payment Links** : Liens de paiement
- **Transfers** : Transferts vers comptes Connect

## 📦 Installation & Déploiement

### 1. Backend (Vercel)

```bash
cd app_backend
npm install
vercel --prod
```

Note l'URL Vercel retournée (ex: `https://ton-app.vercel.app`)

### 2. Configuration de l'app

Modifie `lib/config.dart` avec ton URL Vercel :

```dart
static const String backendUrl = "https://ton-app.vercel.app";
```

### 3. App Flutter

```bash
# Installer les dépendances
flutter pub get

# Lancer l'app (iOS)
flutter run -d ios

# Lancer l'app (Android)
flutter run -d android

# Build production
flutter build apk      # Android
flutter build ios      # iOS
```

## 🔑 Configuration Stripe

1. **Compte Stripe** : Créer un compte sur [stripe.com](https://stripe.com)
2. **Mode test** : Utilise les clés test pour développer
3. **Clé secrète** : Dans `app_backend/vercel.json` → `env.STRIPE_SECRET_KEY`
4. **Stripe Connect** : Activer dans le dashboard Stripe

### Clés API Stripe

- **Test** : `sk_test_...` (pour développement)
- **Production** : `sk_live_...` (pour l'app finale)

## 🌐 Endpoints API

| Endpoint | Méthode | Description |
|----------|---------|-------------|
| `/api/create_stripe_account` | POST | Créer un compte Stripe Connect |
| `/api/create_payment_link` | POST | Créer un lien de paiement |
| `/api/get_balance` | POST | Récupérer la balance d'un compte |
| `/api/get_payments` | POST | Historique des paiements |
| `/api/create_payout` | POST | Retirer l'argent vers un compte bancaire |

Documentation complète : [app_backend/README.md](app_backend/README.md)

## 💡 Améliorations futures possibles

- [ ] **Skip KYC au début** : Permettre de recevoir jusqu'à 500€ sans KYC
- [ ] **Notifications push** : Quand un paiement est reçu
- [ ] **Paiements récurrents** : Pour les colocs, abonnements, etc.
- [ ] **Groupes** : Gérer plusieurs personnes dans un même groupe
- [ ] **QR Code** : Scanner un QR pour payer
- [ ] **Pourboires** : Ajouter un pourboire optionnel
- [ ] **Multi-devises** : Support USD, GBP, etc.
- [ ] **Dark mode** : Thème sombre
- [ ] **Historique détaillé** : Graphiques, stats, export PDF
- [ ] **Authentification** : Login avec email/password ou OAuth

## 🔒 Sécurité

- ✅ Clé API Stripe en variable d'environnement (jamais dans le code)
- ✅ HTTPS obligatoire
- ✅ CORS configuré
- ✅ Validation des montants (minimum 0.50€)
- ✅ Stripe Connect pour séparer les comptes utilisateurs

## 📄 License

Projet privé - Tous droits réservés

## 🤝 Support

Pour toute question ou problème :
- Ouvrir une issue GitHub
- Email : support@splitthebill.app (à configurer)

---

**Made with ❤️ and Flutter**
