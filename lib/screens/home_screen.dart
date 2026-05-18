import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'success_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _amountController = TextEditingController(text: "20000");
  final TextEditingController _phoneController = TextEditingController();
  
  String _fromWallet = "Wave (SN)";
  String _toWallet = "Orange Money (SN)";
  
  double _amount = 20000;
  double _saasFee = 200; // 1% de commission SaaS
  double _operatorFee = 100; // Frais fixes réseau
  
  void _calculateFees(String val) {
    double parsed = double.tryParse(val) ?? 0;
    setState(() {
      _amount = parsed;
      _saasFee = _amount * 0.01; // 1%
      _operatorFee = _amount > 0 ? 100 : 0; // Fixe pour l'exemple
    });
  }

  void _switchWallets() {
    setState(() {
      String temp = _fromWallet;
      _fromWallet = _toWallet;
      _toWallet = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    double totalToPay = _amount + _saasFee + _operatorFee;
    double receivedAmount = _amount;

    return Scaffold(
      appBar: AppBar(
        title: const Text("XpressTransfer", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Envoyer de l'argent",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // --- BLOC DEPART (FROM) ---
            _buildWalletSelector(
              label: "Depuis:",
              currentValue: _fromWallet,
              isWave: _fromWallet.contains("Wave"),
              onChanged: (val) => setState(() => _fromWallet = val!),
            ),
            
            // Bouton d'inversion des flèches
            Center(
              child: IconButton(
                icon: const Icon(Icons.swap_vert, size: 32, color: Colors.blue),
                onPressed: _switchWallets,
              ),
            ),

            // --- BLOC DESTINATION (TO) ---
            _buildWalletSelector(
              label: "Vers:",
              currentValue: _toWallet,
              isWave: _toWallet.contains("Wave"),
              onChanged: (val) => setState(() => _toWallet = val!),
            ),
            
            const SizedBox(height: 20),
            
            // --- CHAMP MONTANT ---
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Montant à transférer (FCFA)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.money),
              ),
              onChanged: _calculateFees,
            ),
            
            const SizedBox(height: 15),
            
            // --- CHAMP NUMERO DE TELEPHONE ---
           // --- CHAMP NUMERO DE TELEPHONE CORRIGÉ ---
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Numéro du destinataire",
                hintText: "Ex: 77XXXXXXX", // <-- Remplacé 'placeholder' par 'hintText'
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            
            const SizedBox(height: 25),
            
            // --- BLOC RECAPITULATIF DES FRAIS ---
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailRow("Frais XpressTransfer (1%)", "${_saasFee.toStringAsFixed(0)} FCFA"),
                    _buildDetailRow("Frais de transfert réseau", "${_operatorFee.toStringAsFixed(0)} FCFA"),
                    const Divider(),
                    _buildDetailRow("Montant net reçu", "${receivedAmount.toStringAsFixed(0)} FCFA", isBold: true),
                    _buildDetailRow("Total à déduire de votre compte", "${totalToPay.toStringAsFixed(0)} FCFA", isBold: true, color: Colors.red),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // --- BOUTON DE VALIDATION (LIÉ AU BACKEND) ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C3E4), // Couleur Cyan/Bleu Wave
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  // Vérification locale avant envoi
                  if (_phoneController.text.isEmpty || _amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Veuillez remplir correctement tous les champs")),
                    );
                    return;
                  }
                  
                  // 1. Afficher un indicateur de chargement (Pop-up Spinner)
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator()),
                  );

                  try {
                    // 2. Envoi de la requête HTTP au serveur SaaS
                    final response = await http.post(
                      Uri.parse('https://api.votre-saas.com/v1/transfer'), // À remplacer par votre URL de production
                      headers: {
                        'Content-Type': 'application/json',
                        'Authorization': 'Bearer VOTRE_CLE_API_SECURE', // Token de sécurité
                      },
                      body: jsonEncode({
                        'from_wallet': _fromWallet.contains("Wave") ? "WAVE" : "ORANGE_MONEY",
                        'to_wallet': _toWallet.contains("Wave") ? "WAVE" : "ORANGE_MONEY",
                        'amount': _amount,
                        'recipient_phone': _phoneController.text,
                      }),
                    );

                    // Fermer le chargement dès qu'on reçoit une réponse
                    if (mounted) Navigator.pop(context);

                    if (response.statusCode == 200 || response.statusCode == 201) {
                      // 3. Succès : Redirection vers l'écran de confirmation
                      if (mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SuccessScreen(
                              amount: _amount,
                              recipient: _phoneController.text,
                              from: _fromWallet,
                              to: _toWallet,
                            ),
                          ),
                        );
                      }
                    } else {
                      // Échec côté serveur (Ex: Solde API insuffisant, maintenance opérateur)
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Erreur serveur : ${response.body}")),
                        );
                      }
                    }
                  } catch (e) {
                    // Fermer le chargement en cas de problème de connexion (timeout, pas d'internet)
                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Erreur réseau (Vérifiez votre connexion) : $e")),
                      );
                    }
                  }
                },
                child: const Text(
                  "DÉMARRER LE TRANSFERT",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildWalletSelector({required String label, dynamic currentValue, required bool isWave, required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 15),
          Icon(Icons.account_balance_wallet, color: isWave ? Colors.blue : Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentValue,
                items: const [
                  DropdownMenuItem(value: "Wave (SN)", child: Text("Wave (SN)")),
                  DropdownMenuItem(value: "Orange Money (SN)", child: Text("Orange Money (SN)")),
                ],
                onChanged: onChanged,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        ],
      ),
    );
  }
}