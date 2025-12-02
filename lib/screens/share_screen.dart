import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareScreen extends StatelessWidget {
  final String paymentUrl;
  final double total;
  final double part;
  final int people;

  const ShareScreen({
    super.key,
    required this.paymentUrl,
    required this.total,
    required this.part,
    required this.people,
  });

  Future<void> openPaymentUrl() async {
    final uri = Uri.parse(paymentUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Partager la note"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Total: ${total.toStringAsFixed(2)} €",
                style: const TextStyle(fontSize: 20)),
            Text("Personnes: $people", style: const TextStyle(fontSize: 20)),
            Text("Part: ${part.toStringAsFixed(2)} €",
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),

            const Text("Lien de paiement:", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(paymentUrl, style: const TextStyle(fontSize: 15)),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: openPaymentUrl,
                child: const Text("Ouvrir le lien"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
