// Configuration de l'application
class AppConfig {
  // URL du backend Vercel
  // ⚠️ Remplacez cette URL par celle de votre déploiement Vercel
  static const String backendUrl = "https://split-the-bill-14gbnr8i7-nils-projects-63fadea2.vercel.app";

  // Endpoints API
  static const String createAccountEndpoint = "/api/create_stripe_account";
  static const String createPaymentLinkEndpoint = "/api/create_payment_link";
  static const String getBalanceEndpoint = "/api/get_balance";
  static const String getPaymentsEndpoint = "/api/get_payments";
  static const String createPayoutEndpoint = "/api/create_payout";

  // URLs complètes
  static String get createAccountUrl => "$backendUrl$createAccountEndpoint";
  static String get createPaymentLinkUrl => "$backendUrl$createPaymentLinkEndpoint";
  static String get getBalanceUrl => "$backendUrl$getBalanceEndpoint";
  static String get getPaymentsUrl => "$backendUrl$getPaymentsEndpoint";
  static String get createPayoutUrl => "$backendUrl$createPayoutEndpoint";
}
