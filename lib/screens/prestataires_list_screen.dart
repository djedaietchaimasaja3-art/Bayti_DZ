import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/app_background.dart';

class PrestatairesListScreen extends StatelessWidget {
  final String subService;

  const PrestatairesListScreen({
    super.key,
    required this.subService,
  });

  // ================= NORMALISATION =================
  String normalize(String value) {
    return value.toLowerCase().trim();
  }

  // ================= CREATE REQUEST =================
  Future<void> createRequest(
      Map<String, dynamic> data, BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final clientDoc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    final client = clientDoc.data() ?? {};

    await FirebaseFirestore.instance.collection("requests").add({
      "clientId": uid,
      "clientName": client["name"] ?? "",
      "clientEmail": client["email"] ?? "",
      "clientPhone": client["phone"] ?? "",
      "clientAddress": client["address"] ?? "",
      "clientCity": client["city"] ?? "",

      "prestataireId": data["uid"] ?? "",
      "prestataireName": data["name"] ?? "",

      "service": data["service"] ?? "",
      "subService": data["subService"] ?? "",
      "status": "pending",
      "createdAt": FieldValue.serverTimestamp(),
    });

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Demande envoyée"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ================= PROFILE =================
  void showProfile(BuildContext context, Map<String, dynamic> data) {
    final availability =
        (data["availability"] as Map<String, dynamic>?) ?? {};

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                colors: [Color(0xFF0F2027), Color(0xFF203A43)],
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white10,
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    data["name"] ?? "",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _info("📍 Ville", data["city"]),
                  _info("📞 Téléphone", data["phone"]),
                  _info("📧 Email", data["email"]),
                  _info("🏠 Adresse", data["address"]),
                  _info("🛠 Service", data["service"]),
                  _info("🔧 Sous-service", data["subService"]),
                  _info("📝 Description", data["description"] ?? "Aucune"),
                  _info("🎂 Âge", data["age"]?.toString() ?? "Non défini"),

                  _info(
                    "📅 Disponibilité",
                    "Jours: ${(availability["days"] ?? []).join(", ")}\n"
                    "Horaire: ${availability["start"] ?? ""} - ${availability["end"] ?? ""}",
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Fermer",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _info(String title, dynamic value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        "$title : ${value ?? ""}",
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    final cleanSub = normalize(subService);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 15),

              Text(
                subService,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .where("role", isEqualTo: "prestataire")
                      .where("subService", isEqualTo: cleanSub)
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData) {
                      return const Center(child: Text("No data"));
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "Aucun prestataire trouvé",
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data =
                            docs[index].data() as Map<String, dynamic>;

                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 10),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF0F2027),
                                Color(0xFF203A43)
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [

                              Expanded(
                                child: GestureDetector(
                                  onTap: () => showProfile(context, data),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data["name"] ?? "",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        "📍 ${data["city"] ?? ""}",
                                        style: const TextStyle(
                                            color: Colors.white70),
                                      ),
                                      Text(
                                        "📞 ${data["phone"] ?? ""}",
                                        style: const TextStyle(
                                            color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () =>
                                    createRequest(data, context),
                                child: const Text(
                                  "Demander",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}