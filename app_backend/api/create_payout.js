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
    const { connect_account_id, amount_cents } = req.body;

    // Validation
    if (!connect_account_id) {
      return res.status(400).json({
        error: 'Missing required parameter: connect_account_id'
      });
    }

    // Si amount_cents n'est pas spécifié, on retire tout le disponible
    let payoutAmount = amount_cents;

    if (!payoutAmount) {
      // Récupérer la balance disponible
      const balance = await stripe.balance.retrieve({
        stripeAccount: connect_account_id,
      });

      const eurBalance = balance.available.find(b => b.currency === 'eur');
      if (!eurBalance || eurBalance.amount === 0) {
        return res.status(400).json({
          error: 'No funds available for payout'
        });
      }

      payoutAmount = eurBalance.amount;
    }

    // Créer le payout
    const payout = await stripe.payouts.create(
      {
        amount: payoutAmount,
        currency: 'eur',
      },
      {
        stripeAccount: connect_account_id,
      }
    );

    return res.status(200).json({
      payout_id: payout.id,
      amount: payout.amount,
      currency: payout.currency,
      status: payout.status,
      arrival_date: payout.arrival_date,
      method: payout.method,
      amount_euros: (payout.amount / 100).toFixed(2),
    });

  } catch (error) {
    console.error('Erreur lors de la création du payout:', error);
    return res.status(500).json({
      error: 'Failed to create payout',
      message: error.message
    });
  }
};
