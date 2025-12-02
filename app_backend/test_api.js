// Script de test pour vérifier les endpoints API
// Usage: STRIPE_SECRET_KEY=sk_test_xxxxx node test_api.js

const stripeKey = process.env.STRIPE_SECRET_KEY;
if (!stripeKey) {
  console.error('❌ Erreur: La variable d\'environnement STRIPE_SECRET_KEY n\'est pas définie.');
  console.error('Usage: STRIPE_SECRET_KEY=sk_test_xxxxx node test_api.js');
  process.exit(1);
}

const stripe = require('stripe')(stripeKey);

async function testStripeConnection() {
  console.log('🧪 Test de la connexion Stripe...\n');

  try {
    // Test 1: Créer un compte Connect
    console.log('1️⃣ Test création compte Stripe Connect...');
    const account = await stripe.accounts.create({
      type: 'express',
      email: 'test@example.com',
      country: 'FR',
      capabilities: {
        card_payments: { requested: true },
        transfers: { requested: true },
      },
    });
    console.log('✅ Compte créé:', account.id);

    // Test 2: Créer un lien d'onboarding
    console.log('\n2️⃣ Test création lien d\'onboarding...');
    const accountLink = await stripe.accountLinks.create({
      account: account.id,
      refresh_url: 'https://example.com/reauth',
      return_url: 'https://example.com/return',
      type: 'account_onboarding',
    });
    console.log('✅ Lien créé:', accountLink.url.substring(0, 50) + '...');

    // Test 3: Créer un produit et prix
    console.log('\n3️⃣ Test création produit et prix...');
    const product = await stripe.products.create({
      name: 'Test Payment',
    });
    const price = await stripe.prices.create({
      product: product.id,
      unit_amount: 1000, // 10€
      currency: 'eur',
    });
    console.log('✅ Produit créé:', product.id);
    console.log('✅ Prix créé:', price.id);

    console.log('\n🎉 Tous les tests sont passés !');
    console.log('\n📝 Compte test créé:', account.id);
    console.log('⚠️  N\'oubliez pas de supprimer ce compte test si nécessaire.');

  } catch (error) {
    console.error('❌ Erreur:', error.message);
    process.exit(1);
  }
}

testStripeConnection();
