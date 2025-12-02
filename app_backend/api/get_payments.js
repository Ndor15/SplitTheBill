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
    const { connect_account_id, limit = 10 } = req.body;

    // Validation
    if (!connect_account_id) {
      return res.status(400).json({
        error: 'Missing required parameter: connect_account_id'
      });
    }

    // Récupérer les charges (paiements reçus)
    const charges = await stripe.charges.list(
      {
        limit: limit,
      },
      {
        stripeAccount: connect_account_id,
      }
    );

    // Formater les données
    const payments = charges.data.map(charge => ({
      id: charge.id,
      amount: charge.amount,
      amount_euros: (charge.amount / 100).toFixed(2),
      currency: charge.currency,
      status: charge.status,
      paid: charge.paid,
      description: charge.description || 'Part d\'addition',
      created: charge.created,
      created_date: new Date(charge.created * 1000).toISOString(),
      payment_method: charge.payment_method_details?.type,
      receipt_url: charge.receipt_url,
    }));

    return res.status(200).json({
      payments: payments,
      has_more: charges.has_more,
      count: payments.length,
    });

  } catch (error) {
    console.error('Erreur lors de la récupération des paiements:', error);
    return res.status(500).json({
      error: 'Failed to retrieve payments',
      message: error.message
    });
  }
};
