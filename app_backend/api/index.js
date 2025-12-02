// Page d'accueil de l'API SplitTheBill
module.exports = (req, res) => {
  res.setHeader('Content-Type', 'application/json');

  res.status(200).json({
    name: 'SplitTheBill API',
    version: '1.0.0',
    status: 'running',
    endpoints: {
      'POST /api/create_stripe_account': 'Créer un compte Stripe Connect',
      'POST /api/create_payment_link': 'Créer un lien de paiement',
      'POST /api/get_balance': 'Récupérer la balance d\'un compte',
      'POST /api/get_payments': 'Historique des paiements',
      'POST /api/create_payout': 'Créer un payout vers compte bancaire',
    },
    documentation: 'https://github.com/Ndor15/SplitTheBill',
    message: '✅ Backend API is running correctly!'
  });
};
