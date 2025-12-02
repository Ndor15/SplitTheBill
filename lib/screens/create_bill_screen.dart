import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'share_screen.dart';
import 'balance_screen.dart';
import '../config.dart';

class CreateBillScreen extends StatefulWidget {
  final String name;
  final String connectAccountId;

  const CreateBillScreen({
    super.key,
    required this.name,
    required this.connectAccountId,
  });

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final TextEditingController totalCtrl = TextEditingController();
  final TextEditingController peopleCtrl = TextEditingController(text: "2");

  bool loading = false;

  Future<void> createPaymentLink() async {
    final total = double.tryParse(totalCtrl.text) ?? 0;
    final people = int.tryParse(peopleCtrl.text) ?? 1;
    final part = total / people;

    final amountCents = (part * 100).round();

    setState(() => loading = true);

    final url = Uri.parse(AppConfig.createPaymentLinkUrl);

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "amount_cents": amountCents,
        "connect_account_id": widget.connectAccountId,
        "description": "Part d'addition",
      }),
    );

    setState(() => loading = false);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final paymentUrl = data["url"];

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ShareScreen(
            paymentUrl: paymentUrl,
            part: part,
            people: people,
            total: total,
            name: widget.name,
            connectAccountId: widget.connectAccountId,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur serveur: ${res.statusCode}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bonjour ${widget.name}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            tooltip: "Voir ma balance",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BalanceScreen(
                    name: widget.name,
                    connectAccountId: widget.connectAccountId,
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
          children: [
            const Text(
              "Nouvelle addition",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: totalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Montant total",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),

            TextField(
              controller: peopleCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nombre de personnes",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : createPaymentLink,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Créer le lien"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
