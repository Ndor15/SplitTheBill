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
    const { amount_cents, connect_account_id, description } = req.body;

    // Validation des paramètres
    if (!amount_cents || !connect_account_id) {
      return res.status(400).json({
        error: 'Missing required parameters',
        required: ['amount_cents', 'connect_account_id']
      });
    }

    // Vérification que le montant est valide
    if (amount_cents < 50) { // Minimum 0.50€
      return res.status(400).json({
        error: 'Amount too low',
        message: 'Minimum amount is 50 cents'
      });
    }

    // Création d'un produit Stripe sur le compte Connect
    const product = await stripe.products.create(
      {
        name: description || 'Part d\'addition',
        description: `Paiement de ${(amount_cents / 100).toFixed(2)}€`,
      },
      {
        stripeAccount: connect_account_id, // Créer sur le compte Connect
      }
    );

    // Création d'un prix pour ce produit
    const price = await stripe.prices.create(
      {
        product: product.id,
        unit_amount: amount_cents,
        currency: 'eur',
      },
      {
        stripeAccount: connect_account_id,
      }
    );

    // Création du Payment Link directement sur le compte Connect
    const paymentLink = await stripe.paymentLinks.create(
      {
        line_items: [
          {
            price: price.id,
            quantity: 1,
          },
        ],
        // Support des moyens de paiement modernes
        payment_method_types: ['card'],
        // Message de succès
        after_completion: {
          type: 'hosted_confirmation',
          hosted_confirmation: {
            custom_message: 'Merci ! Ton paiement a bien été reçu 🎉',
          },
        },
      },
      {
        stripeAccount: connect_account_id, // Payment Link sur le compte Connect
      }
    );

    return res.status(200).json({
      url: paymentLink.url,
      payment_link_id: paymentLink.id,
      amount: amount_cents,
      currency: 'eur',
    });

  } catch (error) {
    console.error('Erreur lors de la création du payment link:', error);
    return res.status(500).json({
      error: 'Failed to create payment link',
      message: error.message
    });
  }
};
