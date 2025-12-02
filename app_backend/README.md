# SplitTheBill Backend

Backend Node.js pour l'application SplitTheBill, déployé sur Vercel.

## 🚀 Déploiement

### Installation Vercel CLI

```bash
npm install -g vercel
```

### Déployer sur Vercel

```bash
cd app_backend
vercel --prod
```

## 📡 Endpoints API

### 1. Créer un compte Stripe Connect

**POST** `/api/create_stripe_account`

Crée un compte Stripe Connect Express pour un utilisateur.

**Body:**
```json
{
  "email": "user@example.com"
}
```

**Response:**
```json
{
  "account_id": "acct_xxxxx",
  "onboarding_url": "https://connect.stripe.com/...",
  "email": "user@example.com"
}
```

### 2. Créer un lien de paiement

**POST** `/api/create_payment_link`

Crée un lien de paiement Stripe qui envoie l'argent vers le compte Connect.

**Body:**
```json
{
  "amount_cents": 2500,
  "connect_account_id": "acct_xxxxx",
  "description": "Part d'addition restaurant"
}
```

**Response:**
```json
{
  "url": "https://buy.stripe.com/...",
  "payment_link_id": "plink_xxxxx",
  "amount": 2500,
  "currency": "eur"
}
```

### 3. Récupérer la balance

**POST** `/api/get_balance`

Récupère la balance du compte Stripe Connect de l'utilisateur.

**Body:**
```json
{
  "connect_account_id": "acct_xxxxx"
}
```

**Response:**
```json
{
  "account_id": "acct_xxxxx",
  "email": "user@example.com",
  "available_balance": 25000,
  "pending_balance": 5000,
  "available_euros": "250.00",
  "pending_euros": "50.00",
  "total_euros": "300.00",
  "currency": "eur",
  "charges_enabled": true,
  "payouts_enabled": true
}
```

## 🔑 Configuration

### Variables d'environnement Vercel

Après avoir déployé sur Vercel, configure la clé API Stripe dans le dashboard Vercel :

1. Va sur [vercel.com](https://vercel.com) → ton projet
2. Settings → Environment Variables
3. Ajoute la variable :
   - **Name** : `STRIPE_SECRET_KEY`
   - **Value** : `sk_test_xxxxx` (ta clé secrète Stripe)
   - **Environments** : Production, Preview, Development

4. Redéploie le projet pour appliquer les changements

### Test local

Pour tester le backend en local :

```bash
export STRIPE_SECRET_KEY=sk_test_xxxxx
vercel dev
```

Ou pour tester le script de test :

```bash
STRIPE_SECRET_KEY=sk_test_xxxxx node test_api.js
```

## 💳 Flow de paiement

1. **Création de compte** : L'utilisateur crée un compte Stripe Connect Express
2. **Onboarding** : L'utilisateur complète le KYC Stripe (optionnel selon les montants)
3. **Création de lien** : L'app génère un payment link pour partager l'addition
4. **Paiement** : Les amis paient via le lien (Apple Pay, Google Pay, carte)
5. **Réception** : L'argent arrive sur le compte Connect de l'utilisateur
6. **Consultation** : L'utilisateur peut voir sa balance dans l'app

## 🎯 Moyens de paiement supportés

- 💳 Cartes bancaires (Visa, Mastercard, Amex)
- 🍎 Apple Pay
- 📱 Google Pay
- 🔗 Stripe Link

## 📝 Notes

- Les montants sont toujours en centimes (2500 = 25.00€)
- Currency: EUR (euros)
- Frais d'application: 1% (configurable dans create_payment_link.js)
- Payouts: manuel (l'utilisateur garde l'argent dans sa balance)
