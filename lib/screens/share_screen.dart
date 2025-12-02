import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'balance_screen.dart';

class ShareScreen extends StatelessWidget {
  final String paymentUrl;
  final double total;
  final double part;
  final int people;
  final String? name;
  final String? connectAccountId;

  const ShareScreen({
    super.key,
    required this.paymentUrl,
    required this.total,
    required this.part,
    required this.people,
    this.name,
    this.connectAccountId,
  });

  Future<void> openPaymentUrl() async {
    final uri = Uri.parse(paymentUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void sharePaymentLink(BuildContext context) {
    final message =
        "Hey ! On partage l'addition !\n\n"
        "Total: ${total.toStringAsFixed(2)} €\n"
        "Ta part: ${part.toStringAsFixed(2)} €\n\n"
        "Paye ici (Apple Pay / Carte) :\n$paymentUrl";

    Share.share(message, subject: "Partage d'addition 💸");
  }

  void copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: paymentUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Lien copié dans le presse-papier !"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Partager la note"),
        actions: [
          if (connectAccountId != null && name != null)
            IconButton(
              icon: const Icon(Icons.account_balance_wallet),
              tooltip: "Voir ma balance",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BalanceScreen(
                      name: name!,
                      connectAccountId: connectAccountId!,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Résumé de l'addition
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Résumé",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Total:", style: TextStyle(fontSize: 16)),
                        Text(
                          "${total.toStringAsFixed(2)} €",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Personnes:", style: TextStyle(fontSize: 16)),
                        Text(
                          "$people",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Part par personne:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${part.toStringAsFixed(2)} €",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Section de partage
            const Text(
              "Partager avec tes amis",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Bouton de partage principal
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => sharePaymentLink(context),
                icon: const Icon(Icons.share),
                label: const Text("Partager le lien"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Lien de paiement
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      paymentUrl,
                      style: const TextStyle(fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () => copyToClipboard(context),
                    tooltip: "Copier le lien",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bouton pour ouvrir le lien
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: openPaymentUrl,
                icon: const Icon(Icons.open_in_new),
                label: const Text("Ouvrir le lien"),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            const Spacer(),

            // Information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "Tes amis peuvent payer avec Apple Pay, Google Pay ou carte bancaire, sans télécharger l'app !",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
