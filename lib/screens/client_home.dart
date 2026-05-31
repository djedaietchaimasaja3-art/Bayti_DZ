import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/app_background.dart';
import '../widgets/app_logo.dart';
import 'sub_services_screen.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});

  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  String userName = "Client";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void showRatingDialog(String requestId) {
    double rating = 3;
    TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF0F2027),
              title: const Text(
                "Noter le service",
                style: TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ⭐ STARS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < rating ? Icons.star : Icons.star_border,
                          color: Colors.orange,
                        ),
                        onPressed: () {
                          setState(() {
                            rating = index + 1;
                            commentController.text = autoComment(rating.toInt());
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  // COMMENTAIRE AUTO (modifiable)
                  TextField(
                    controller: commentController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Commentaire...",
                      hintStyle: TextStyle(color: Colors.white54),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Annuler"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection("requests")
                        .doc(requestId)
                        .update({
                      "rating": rating,
                      "comment": commentController.text,
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Envoyer"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String autoComment(int stars) {
    switch (stars) {
      case 5:
        return "Service excellent 👍";
      case 4:
        return "Très bon service";
      case 3:
        return "Service correct";
      case 2:
        return "Service moyen";
      default:
        return "Service mauvais";
    }
  }

  Future<void> loadUser() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();
    if (doc.exists) {
      setState(() {
        userName = doc["name"] ?? "Client";
      });
    }
  }

  void openMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F2027),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (_) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.person,
                color: Colors.white,
              ),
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
              leading: const Icon(
                Icons.history,
                color: Colors.white,
              ),
              title: const Text(
                "Historique des demandes",
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                openHistory();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.red,
              ),
              title: const Text(
                "Déconnexion",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        );
      },
    );
  }

  void openProfile() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();
    final data = doc.data() ?? {};
    if (!mounted) return;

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
                colors: [
                  Color(0xFF0F2027),
                  Color(0xFF203A43),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white10,
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  data["name"] ?? "",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "📧 ${data["email"] ?? ""}",
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  "📞 ${data["phone"] ?? ""}",
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  "📍 ${data["city"] ?? ""}",
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  "🏠 ${data["address"] ?? ""}",
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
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
        );
      },
    );
  }

  void openHistory() {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            height: 500,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0F2027),
                  Color(0xFF203A43),
                ],
              ),
            ),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("requests")
                  .where("clientId", isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (_, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "👷 ${data["prestataireName"] ?? ""}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "🛠 ${data["subService"] ?? ""}",
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            "📌 ${data["status"] ?? ""}",
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (data["status"] == "pending")
                            SizedBox(
                              width: double.infinity,
                              height: 40,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: () async {
                                  await FirebaseFirestore.instance
                                      .collection("requests")
                                      .doc(docs[index].id)
                                      .delete();
                                },
                                child: const Text(
                                  "Annuler la demande",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          if (data["status"] == "accepted")
                            const Text(
                              "✅ Demande acceptée",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          if (data["status"] == "arrived")
                            Column(
                              children: [
                                const Text(
                                  "🚗 Le prestataire est arrivé",
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                        onPressed: () {
                                          FirebaseFirestore.instance
                                              .collection("requests")
                                              .doc(docs[index].id)
                                              .update({
                                            "status": "confirmed",
                                          });
                                        },
                                        child: const Text(
                                          "Oui",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        onPressed: () {
                                          FirebaseFirestore.instance
                                              .collection("requests")
                                              .doc(docs[index].id)
                                              .update({
                                            "status": "accepted",
                                          });
                                        },
                                        child: const Text(
                                          "Non",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          if (data["status"] == "confirmed")
                            const Text(
                              "🛠 Intervention en cours",
                              style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          if (data["status"] == "completed")
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "✅ Mission terminée",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (data["rating"] == null)
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                    ),
                                    onPressed: () {
                                      showRatingDialog(docs[index].id);
                                    },
                                    child: const Text(
                                      "⭐ Noter le service",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  )
                                else
                                  Text(
                                    "⭐ ${data["rating"]} / 5\n💬 ${data["comment"]}",
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                              ],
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
        );
      },
    );
  }

  Widget serviceCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43)],
          ),
          border: Border.all(color: Colors.white24, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 45),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Bienvenue 👋",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              Text(
                userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const AppLogo(size: 45),
        IconButton(
          icon: const Icon(
            Icons.menu,
            color: Colors.white,
            size: 32,
          ),
          onPressed: openMenu,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                header(),
                const SizedBox(height: 30),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    children: [
                      serviceCard(
                        icon: Icons.cleaning_services,
                        title: "Ménage",
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubServicesScreen(
                                title: "Ménage",
                                services: [
                                  "femme de ménage",
                                  "entreprise de ménage",
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      serviceCard(
                        icon: Icons.build,
                        title: "Réparation",
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubServicesScreen(
                                title: "Réparation",
                                services: [
                                  "électricien",
                                  "plombier",
                                  "chauffagiste",
                                  "serrurier",
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      serviceCard(
                        icon: Icons.home_repair_service,
                        title: "Rénovation",
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubServicesScreen(
                                title: "Rénovation",
                                services: [
                                  "peinture",
                                  "carrelage",
                                  "maçonnerie",
                                  "déménagement",
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      serviceCard(
                        icon: Icons.more_horiz,
                        title: "Autres",
                        color: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SubServicesScreen(
                                title: "Autres",
                                services: [
                                  "soin à domicile",
                                  "babysitting",
                                  "promenade animaux",
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}