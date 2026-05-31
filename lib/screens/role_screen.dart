import 'package:flutter/material.dart';

import '../widgets/app_background.dart';
import '../widgets/app_logo.dart';
import '../constants/app_colors.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

 void goToLogin(BuildContext context, String role) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => LoginScreen(role: role),
    ),
  );
}

void openRegister(BuildContext context, String role) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => RegisterScreen(role: role),
    ),
  );
}

  Widget roleCard({
  required IconData icon,
  required String title,
  required String subtitle,
  required Color color,
  required VoidCallback onTap,
}) {
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43)],
          ),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 10),
            Text(
              title.toUpperCase(),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    ),
  );
}

 Widget smallRoleCard({
  required IconData icon,
  required String title,
  required Color color,
  required VoidCallback onTap,
}) {
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43)],
          ),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 35),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  void showRegisterChoice(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF203A43),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Choisir un type de compte",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  smallRoleCard(
                    icon: Icons.person ,
                    title: "Client",
                    color: AppColors.clientBlue,
                    onTap: () {
                   
  Navigator.pop(context);
  Future.microtask(() {
    openRegister(context, "client");
  });

                    },
                  ),

                  const SizedBox(width: 15),

                  smallRoleCard(
                    icon: Icons.engineering,
                    title: "Prestataire",
                    color: AppColors.prestatairePink,
                    onTap: () {
                      Navigator.pop(context);
                      openRegister(context, "prestataire");
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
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
                const SizedBox(height: 20),

                const AppLogo(size: 100),

                const SizedBox(height: 20),

                const Text(
                  "Choisissez votre profil",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Client ou prestataire ?",
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 40),

                Row(
                  children: [
                    roleCard(
                      icon: Icons.person,
                      title: "Client",
                      subtitle: "Je cherche un service",
                      color: AppColors.clientBlue,
                      onTap: () => goToLogin(context, "client"),
                    ),

                    const SizedBox(width: 15),

                    roleCard(
                      icon: Icons.engineering,
                      title: "Prestataire",
                      subtitle: "Je propose mes services",
                      color: AppColors.prestatairePink,
                      onTap: () => goToLogin(context, "prestataire"),
                    ),
                  ],
                ),

                const Spacer(),

            Column(
  children: [
    const Text(
      "Nouveau sur Bayti DZ ?",
      style: TextStyle(
        color: Colors.white70,
        fontSize: 13,
      ),
    ),

    const SizedBox(height: 6),

    TextButton.icon(
      onPressed: () => showRegisterChoice(context),
      icon: const Icon(Icons.person_add, color: Colors.white70),
      label: const Text(
        "Créer un compte",
        style: TextStyle(color: Colors.white70),
      ),
    ),
  ],
)
              ],
            ),
          ),
        ),
      ),
    );
  }
}