import 'package:flutter/material.dart';
import '../widgets/app_background.dart';
import '../widgets/app_logo.dart';
import 'prestataires_list_screen.dart';

class SubServicesScreen extends StatelessWidget {
  final String title;
  final List<String> services;

  const SubServicesScreen({
    super.key,
    required this.title,
    required this.services,
  });

  // ================= ICONS =================
  IconData getIcon(String s) {
    switch (s) {
      case "femme de ménage":
        return Icons.cleaning_services;
      case "entreprise de ménage":
        return Icons.business;
      case "électricien":
        return Icons.flash_on;
      case "plombier":
        return Icons.water_drop;
      case "chauffagiste":
        return Icons.local_fire_department;
      case "serrurier":
        return Icons.vpn_key;
      case "peinture":
        return Icons.format_paint;
      case "carrelage":
        return Icons.grid_on;
      case "maçonnerie":
        return Icons.construction;
      case "déménagement":
        return Icons.local_shipping;
      case "soin à domicile":
        return Icons.medical_services;
      case "babysitting":
        return Icons.child_care;
      case "promenade animaux":
        return Icons.pets;
      default:
        return Icons.miscellaneous_services;
    }
  }

  // ================= COLORS =================
  Color getColor(String s) {
    switch (s) {
      case "femme de ménage":
        return Colors.blue;
      case "entreprise de ménage":
        return Colors.pink;
      case "électricien":
        return Colors.orange;
      case "plombier":
        return Colors.blueAccent;
      case "chauffagiste":
        return Colors.red;
      case "serrurier":
        return Colors.grey;
      case "peinture":
        return Colors.green;
      case "carrelage":
        return Colors.teal;
      case "maçonnerie":
        return Colors.brown;
      case "déménagement":
        return Colors.indigo;
      case "soin à domicile":
        return Colors.pink;
      case "babysitting":
        return Colors.purple;
      case "promenade animaux":
        return Colors.amber;
      default:
        return Colors.white;
    }
  }

  // ================= FIRESTORE CLEAN VALUE =================
  String firestoreValue(String s) {
    switch (s) {
      case "femme de ménage":
        return "femme_menage";
      case "entreprise de ménage":
        return "entreprise_menage";
      case "électricien":
        return "electricien";
      case "plombier":
        return "plombier";
      case "chauffagiste":
        return "chauffagiste";
      case "serrurier":
        return "serrurier";
      case "peinture":
        return "peinture";
      case "carrelage":
        return "carrelage";
      case "maçonnerie":
        return "maconnerie";
      case "déménagement":
        return "demenagement";
      case "soin à domicile":
        return "soins";
      case "babysitting":
        return "babysitting";
      case "promenade animaux":
        return "animaux";
      default:
        return s.toLowerCase().trim();
    }
  }

  // ================= CARD =================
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
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 45),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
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

  // ================= HEADER =================
  Widget header() {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const AppLogo(size: 40),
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
                const SizedBox(height: 20),

                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    children: services.map((s) {
                      final clean = firestoreValue(s);

                      return serviceCard(
                        icon: getIcon(s),
                        title: s,
                        color: getColor(s),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PrestatairesListScreen(
                                subService: clean,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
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