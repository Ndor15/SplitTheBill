import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'create_bill_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();

  bool loading = false;

  Future<void> createStripeAccount() async {
    setState(() => loading = true);

    final url = Uri.parse("https://app-backend-hja8vrwxr-nils-projects-63fadea2.vercel.app/api/create_stripe_account");


    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": emailCtrl.text.trim()}),
    );

    setState(() => loading = false);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final onboardingUrl = data["onboarding_url"];
      final accountId = data["account_id"];

      if (onboardingUrl != null) {
        // Ouvre la page de KYC Stripe
        // Ici on ouvre dans le navigateur
        await launchUrlOnDevice(onboardingUrl);

        // Après onboard:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => CreateBillScreen(
                  name: nameCtrl.text,
                  connectAccountId: accountId,
                ),
          ),
        );
      } else {
        _showError("Réponse incorrecte du serveur");
      }
    } else {
      _showError("Erreur backend: ${res.statusCode}");
    }
  }

  Future<void> launchUrlOnDevice(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      print("Impossible d ouvrir $url");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Bienvenue",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Ton prénom",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Ton email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : createStripeAccount,
                  child:
                      loading
                          ? const CircularProgressIndicator()
                          : const Text("Créer mon compte"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
