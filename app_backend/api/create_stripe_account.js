const Stripe = require('stripe');

module.exports = async (req, res) => {
  // Configuration CORS pour permettre les requêtes depuis l'app mobile
  res.setHeader('Access-Control-Allow-Credentials', true);
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET,OPTIONS,PATCH,DELETE,POST,PUT');
  res.setHeader(
    'Access-Control-Allow-Headers',
    'X-CSRF-Token, X-Requested-With, Accept, Accept-Version, Content-Length, Content-MD5, Content-Type, Date, X-Api-Version'
  );

  // Gestion des requêtes OPTIONS pour CORS
  if (req.method === 'OPTIONS') {
    res.status(200).end();
    return;
  }

  // Vérification de la méthode HTTP
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const stripe = Stripe(process.env.STRIPE_SECRET_KEY);
    const { email } = req.body;

    // Validation de l'email
    if (!email) {
      return res.status(400).json({ error: 'Email is required' });
    }

    // Création d'un compte Stripe Connect Express
    // Express account = compte simplifié pour recevoir des paiements rapidement
    const account = await stripe.accounts.create({
      type: 'express',
      email: email,
      country: 'FR', // France par défaut
      capabilities: {
        card_payments: { requested: true },
        transfers: { requested: true },
      },
      business_type: 'individual',
      settings: {
        payouts: {
          schedule: {
            interval: 'manual', // Paiements manuels pour garder l'argent disponible
          },
        },
      },
    });

    // Création du lien d'onboarding Stripe Connect
    // Ce lien permet à l'utilisateur de compléter son profil Stripe
    const accountLink = await stripe.accountLinks.create({
      account: account.id,
      refresh_url: 'https://yourapp.com/reauth', // URL de réauthentification
      return_url: 'https://yourapp.com/return',   // URL de retour après onboarding
      type: 'account_onboarding',
    });

    // Retour des informations du compte
    return res.status(200).json({
      account_id: account.id,
      onboarding_url: accountLink.url,
      email: email,
    });

  } catch (error) {
    console.error('Erreur lors de la création du compte Stripe:', error);
    return res.status(500).json({
      error: 'Failed to create Stripe account',
      message: error.message
    });
  }
};
