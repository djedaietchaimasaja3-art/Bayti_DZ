import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/app_background.dart';
import '../widgets/app_logo.dart';
import '../constants/app_colors.dart';
import 'register_screen.dart';
import 'client_home.dart';
import 'prestataire_home.dart';

class LoginScreen extends StatefulWidget {
  final String role;

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool hidePassword = true;
  bool useEmail = true;

  Color get mainColor =>
      widget.role == "client"
          ? AppColors.clientBlue
          : AppColors.prestatairePink;

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF203A43),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void setLoading(bool value) {
    if (!mounted) return;
    setState(() => isLoading = value);
  }

  Future<void> resetPassword() async {
    final TextEditingController resetEmail = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF203A43),
          title: const Text(
            "Mot de passe oublié",
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: resetEmail,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Email",
              hintStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(
                    email: resetEmail.text.trim(),
                  );
                  Navigator.pop(context);
                  showMsg("Email envoyé");
                } catch (e) {
                  showMsg("Erreur: $e");
                }
              },
              child: const Text("Envoyer"),
            ),
          ],
        );
      },
    );
  }

  bool validate() {
    if (useEmail) {
      if (emailController.text.trim().isEmpty ||
          passwordController.text.isEmpty) {
        showMsg("Veuillez remplir tous les champs");
        return false;
      }
    } else {
      if (phoneController.text.trim().isEmpty ||
          passwordController.text.isEmpty) {
        showMsg("Veuillez remplir tous les champs");
        return false;
      }
    }
    return true;
  }

  Future<void> login() async {
    if (!validate()) return;

    setLoading(true);

    try {
      late UserCredential res;

      // ================= EMAIL LOGIN =================
      if (useEmail) {
        res = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }

      // ================= PHONE LOGIN =================
      else {
        final query = await FirebaseFirestore.instance
            .collection("users")
            .where("phone", isEqualTo: phoneController.text.trim())
            .limit(1)
            .get();

        if (query.docs.isEmpty) {
          showMsg("Utilisateur introuvable");
          setLoading(false);
          return;
        }

        final email = query.docs.first["email"];

        res = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: passwordController.text.trim(),
        );
      }

      final uid = res.user!.uid;

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      final data = doc.data();

      if (data == null) {
        showMsg("Compte introuvable");
        setLoading(false);
        return;
      }

      if (data["role"] != widget.role) {
        showMsg("Mauvais type de compte");
        setLoading(false);
        return;
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => widget.role == "client"
              ? const ClientHome()
              : const PrestataireHome(),
        ),
      );
    } catch (e) {
      showMsg("Erreur: $e");
    }

    setLoading(false);
  }

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.white24),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: mainColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: AppBackground(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const AppLogo(size: 90),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.role == "client"
                          ? Icons.person
                          : Icons.engineering,
                      color: mainColor,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      widget.role == "client"
                          ? "Connexion Client"
                          : "Connexion Prestataire",
                      style: TextStyle(
                        color: mainColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text("Email"),
                      selected: useEmail,
                      selectedColor: mainColor,
                      onSelected: (_) => setState(() => useEmail = true),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text("Téléphone"),
                      selected: !useEmail,
                      selectedColor: mainColor,
                      onSelected: (_) => setState(() => useEmail = false),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                if (useEmail)
                  TextField(
                    controller: emailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: inputStyle("Email"),
                  )
                else
                  TextField(
                    controller: phoneController,
                    style: const TextStyle(color: Colors.white),
                    decoration: inputStyle("Téléphone"),
                  ),

                const SizedBox(height: 20),

                TextField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputStyle("Mot de passe").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white70,
                      ),
                      onPressed: () =>
                          setState(() => hidePassword = !hidePassword),
                    ),
                  ),
                ),

                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: resetPassword,
                    child: const Text(
                      "Mot de passe oublié ?",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                isLoading
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: mainColor,
                          ),
                          onPressed: login,
                          child: const Text(
                            "Se connecter",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),

                const SizedBox(height: 20),

                Column(
                  children: [
                    const Text(
                      "Nouveau sur Bayti DZ ?",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RegisterScreen(role: widget.role),
                          ),
                        );
                      },
                      icon: const Icon(Icons.person_add,
                          color: Colors.white70),
                      label: const Text(
                        "Créer un compte",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}