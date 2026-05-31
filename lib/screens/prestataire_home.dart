import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'role_screen.dart';
import '../widgets/app_background.dart';
import '../widgets/app_logo.dart';

class PrestataireHome extends StatefulWidget {
  const PrestataireHome({super.key});

  @override
  State<PrestataireHome> createState() => _PrestataireHomeState();
}

class _PrestataireHomeState extends State<PrestataireHome> {
  String name = "";
  String city = "";
  String service = "";

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    final data = doc.data();
    if (!mounted) return;

    if (data != null) {
      setState(() {
        name = data["name"] ?? "";
        city = data["city"] ?? "";
        service = data["service"] ?? "";
      });
    }
  }

  // ================= MENU =================
  void openMenu() {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF0F2027),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (_) {
      return Wrap(
        children: [

          ListTile(
            leading: const Icon(Icons.person, color: Colors.white),
            title: const Text(
             "Mon Profil",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              openProfile();
            },
          ),

          ListTile(
            leading: const Icon(Icons.history, color: Colors.white),
            title: const Text(
               "Historique des demandes",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () {
              Navigator.pop(context);
              openHistory();
            },
          ),

          const Divider(color: Colors.white24),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Déconnexion",
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              confirmLogout();
            },
          ),
        ],
      );
    },
  );
}
void confirmLogout() {
  showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        backgroundColor: const Color(0xFF0F2027),
        title: const Text(
          "Déconnexion",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "Voulez-vous vraiment vous déconnecter ?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Non",
              style: TextStyle(color: Colors.white70),
            ),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pop(context); // ferme le dialog

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const RoleScreen()),
                (route) => false,
              );
            },
            child: const Text(
              "Oui",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );
}

  // ================= PROFILE =================
  void openProfile() async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    if (!mounted) return;

    final data = doc.data() ?? {};
    final availability =
        (data["availability"] as Map<String, dynamic>?) ?? {};

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            height: 650,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F2027), Color(0xFF203A43)],
              ),
              borderRadius: BorderRadius.circular(25),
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
                        fontWeight: FontWeight.bold),
                  ),

                  Text(
                    data["email"] ?? "",
                    style: const TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 15),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _badge(Icons.phone, data["phone"]),
                      _badge(Icons.location_city, data["city"]),
                      _badge(Icons.home, data["address"]),
                      _badge(Icons.cake, "${data["age"] ?? ""} ans"),
                      _badge(Icons.work, data["service"]),
                    ],
                  ),

                  const SizedBox(height: 15),

                  _section("Description", data["description"] ?? ""),

                  _section(
                    "Disponibilité",
                    "Jours: ${(availability["days"] ?? []).join(", ")}\n"
                        "Horaire: ${availability["start"] ?? ""} - ${availability["end"] ?? ""}",
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 210, 17, 168),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Fermer",
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _badge(IconData icon, String? text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(text ?? "",
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _section(String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  // ================= HISTORY =================
  void openHistory() {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            height: 500,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F2027), Color(0xFF203A43)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                .collection("requests")
.where("prestataireId", isEqualTo: uid)
.where("status", whereIn: [
  "completed",
  "refused"
])
.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data =
                        docs[index].data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("👤 ${data["clientName"]}",
                              style: const TextStyle(color: Colors.white)),
                          Text("📧 ${data["clientEmail"]}",
                              style: const TextStyle(color: Colors.white70)),
                          Text("📞 ${data["clientPhone"]}",
                              style: const TextStyle(color: Colors.white70)),
                          Text("📍 ${data["clientAddress"]}",
                              style: const TextStyle(color: Colors.white70)),
                          Text("🏙 ${data["clientCity"]}",
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(15),
                child: Stack(
                  children: [
                    const Align(
                      alignment: Alignment.center,
                      child: AppLogo(size: 90),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: const Icon(Icons.menu,
                            color: Colors.white, size: 32),
                        onPressed: openMenu,
                      ),
                    ),
                  ],
                ),
              ),

              Text("Bienvenue $name 👋",
                  style: const TextStyle(color: Colors.white70)),

              Text("$city • $service",
                  style: const TextStyle(color: Colors.white54)),

              const SizedBox(height: 20),

              const Text("Demandes en cours",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),

              const SizedBox(height: 10),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                 stream: FirebaseFirestore.instance
  .collection("requests")
.where("prestataireId", isEqualTo: uid)
.where("status", whereIn: [
  "pending",
  "accepted",
  "arrived",
  "confirmed"
])
.snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data =
                            docs[index].data() as Map<String, dynamic>;
                        final id = docs[index].id;

                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 8),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0F2027), Color(0xFF203A43)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("👤 ${data["clientName"]}",
                                  style: const TextStyle(color: Colors.white)),
                              Text("📧 ${data["clientEmail"]}",
                                  style: const TextStyle(color: Colors.white70)),
                              Text("📞 ${data["clientPhone"]}",
                                  style: const TextStyle(color: Colors.white70)),
                              Text("📍 ${data["clientAddress"]}",
                                  style: const TextStyle(color: Colors.white70)),
                              Text("🏙 ${data["clientCity"]}",
                                  style: const TextStyle(color: Colors.white70)),

                              const SizedBox(height: 10),

                              const SizedBox(height: 10),

if (data["status"] == "pending")
  Row(
    children: [
      Expanded(
        child: SizedBox(
          height: 32,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection("requests")
                  .doc(id)
                  .update({
                "status": "accepted",
              });
            },
            child: const Text(
              "Accepter",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: SizedBox(
          height: 32,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection("requests")
                  .doc(id)
                  .update({
                "status": "refused",
              });
            },
            child: const Text(
              "Refuser",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    ],
  ),

if (data["status"] == "accepted")
  SizedBox(
    width: double.infinity,
    height: 35,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
      ),
      onPressed: () {
        FirebaseFirestore.instance
            .collection("requests")
            .doc(id)
            .update({
          "status": "arrived",
        });
      },
      child: const Text(
        "Je suis arrivé",
        style: TextStyle(color: Colors.white),
      ),
    ),
  ),

if (data["status"] == "arrived")
  const Text(
    "⏳ En attente de confirmation du client",
    style: TextStyle(
      color: Colors.orange,
      fontWeight: FontWeight.bold,
    ),
  ),

if (data["status"] == "confirmed")
  SizedBox(
    width: double.infinity,
    height: 35,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
      ),
      onPressed: () {
        FirebaseFirestore.instance
            .collection("requests")
            .doc(id)
            .update({
          "status": "completed",
        });
      },
      child: const Text(
        "Mission terminée",
        style: TextStyle(color: Colors.white),
      ),
    ),
  ),

if (data["status"] == "completed")
  const Text(
    "✅ Mission terminée",
    style: TextStyle(
      color: Colors.green,
      fontWeight: FontWeight.bold,
    ),
  ),

if (data["status"] == "refused")
  const Text(
    "❌ Demande refusée",
    style: TextStyle(
      color: Colors.red,
      fontWeight: FontWeight.bold,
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