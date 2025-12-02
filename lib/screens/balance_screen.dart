import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class BalanceScreen extends StatefulWidget {
  final String name;
  final String connectAccountId;

  const BalanceScreen({
    super.key,
    required this.name,
    required this.connectAccountId,
  });

  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  bool loading = true;
  String availableBalance = "0.00";
  String pendingBalance = "0.00";
  String totalBalance = "0.00";
  List<dynamic> payments = [];

  @override
  void initState() {
    super.initState();
    _loadBalance();
    _loadPayments();
  }

  Future<void> _loadBalance() async {
    try {
      final url = Uri.parse(AppConfig.getBalanceUrl);
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"connect_account_id": widget.connectAccountId}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          availableBalance = data["available_euros"] ?? "0.00";
          pendingBalance = data["pending_euros"] ?? "0.00";
          totalBalance = data["total_euros"] ?? "0.00";
          loading = false;
        });
      }
    } catch (e) {
      print("Erreur chargement balance: $e");
      setState(() => loading = false);
    }
  }

  Future<void> _loadPayments() async {
    try {
      final url = Uri.parse(AppConfig.getPaymentsUrl);
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "connect_account_id": widget.connectAccountId,
          "limit": 20,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          payments = data["payments"] ?? [];
        });
      }
    } catch (e) {
      print("Erreur chargement paiements: $e");
    }
  }

  Future<void> _refresh() async {
    await Future.wait([_loadBalance(), _loadPayments()]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bonjour ${widget.name}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Carte de balance
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade600, Colors.blue.shade400],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Balance totale",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "$totalBalance €",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Disponible",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    "$availableBalance €",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    "En attente",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    "$pendingBalance €",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Historique des paiements
                  const Text(
                    "Historique des paiements",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (payments.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          "Aucun paiement reçu pour le moment",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    )
                  else
                    ...payments.map((payment) {
                      final amount = payment["amount_euros"] ?? "0.00";
                      final date = payment["created_date"] ?? "";
                      final description =
                          payment["description"] ?? "Part d'addition";
                      final status = payment["status"] ?? "unknown";
                      final paid = payment["paid"] ?? false;

                      // Format de la date
                      String formattedDate = "";
                      try {
                        final dateTime = DateTime.parse(date);
                        formattedDate =
                            "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
                      } catch (e) {
                        formattedDate = date;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                paid ? Colors.green.shade100 : Colors.orange.shade100,
                            child: Icon(
                              paid ? Icons.check : Icons.pending,
                              color: paid ? Colors.green : Colors.orange,
                            ),
                          ),
                          title: Text(
                            "+$amount €",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(description),
                              Text(
                                formattedDate,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(
                              paid ? "Reçu" : status,
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor:
                                paid ? Colors.green.shade50 : Colors.orange.shade50,
                          ),
                        ),
                      );
                    }).toList(),
                ],
              ),
      ),
    );
  }
}
