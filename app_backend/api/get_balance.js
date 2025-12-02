const Stripe = require('stripe');

module.exports = async (req, res) => {
  // Configuration CORS
  res.setHeader('Access-Control-Allow-Credentials', true);
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET,OPTIONS,PATCH,DELETE,POST,PUT');
  res.setHeader(
    'Access-Control-Allow-Headers',
    'X-CSRF-Token, X-Requested-With, Accept, Accept-Version, Content-Length, Content-MD5, Content-Type, Date, X-Api-Version'
  );

  if (req.method === 'OPTIONS') {
    res.status(200).end();
    return;
  }

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const stripe = Stripe(process.env.STRIPE_SECRET_KEY);
    const { connect_account_id } = req.body;

    // Validation
    if (!connect_account_id) {
      return res.status(400).json({
        error: 'Missing required parameter: connect_account_id'
      });
    }

    // Récupération de la balance du compte Connect
    const balance = await stripe.balance.retrieve({
      stripeAccount: connect_account_id,
    });

    // Récupération des informations du compte pour plus de détails
    const account = await stripe.accounts.retrieve(connect_account_id);

    // Calcul du total disponible et en attente
    let available = 0;
    let pending = 0;

    balance.available.forEach(bal => {
      if (bal.currency === 'eur') {
        available += bal.amount;
      }
    });

    balance.pending.forEach(bal => {
      if (bal.currency === 'eur') {
        pending += bal.amount;
      }
    });

    return res.status(200).json({
      account_id: connect_account_id,
      email: account.email,
      available_balance: available, // En centimes
      pending_balance: pending,     // En centimes
      available_euros: (available / 100).toFixed(2),
      pending_euros: (pending / 100).toFixed(2),
      total_euros: ((available + pending) / 100).toFixed(2),
      currency: 'eur',
      charges_enabled: account.charges_enabled,
      payouts_enabled: account.payouts_enabled,
    });

  } catch (error) {
    console.error('Erreur lors de la récupération de la balance:', error);
    return res.status(500).json({
      error: 'Failed to retrieve balance',
      message: error.message
    });
  }
};
