import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/app_background.dart';
import '../widgets/app_logo.dart';
import '../constants/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  final String role;

  const RegisterScreen({super.key, required this.role});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final photoController = TextEditingController();
  final descriptionController = TextEditingController();
  final companyController = TextEditingController();

  bool isLoading = false;
  bool hidePassword = true;
  bool hideConfirmPassword = true;

  String? selectedCity;
  String? gender;
  String? service;
  String? subService;

  DateTime? birthDate;
  int? age;

  TimeOfDay? startTime;
  TimeOfDay? endTime;

  List<String> selectedDays = [];

  final List<String> cities = [
  "Adrar",
  "Chlef",
  "Laghouat",
  "Oum El Bouaghi",
  "Batna",
  "Béjaïa",
  "Biskra",
  "Béchar",
  "Blida",
  "Bouira",
  "Tamanrasset",
  "Tébessa",
  "Tlemcen",
  "Tiaret",
  "Tizi Ouzou",
  "Alger",
  "Djelfa",
  "Jijel",
  "Sétif",
  "Saïda",
  "Skikda",
  "Sidi Bel Abbès",
  "Annaba",
  "Guelma",
  "Constantine",
  "Médéa",
  "Mostaganem",
  "M'Sila",
  "Mascara",
  "Ouargla",
  "Oran",
  "El Bayadh",
  "Illizi",
  "Bordj Bou Arréridj",
  "Boumerdès",
  "El Tarf",
  "Tindouf",
  "Tissemsilt",
  "El Oued",
  "Khenchela",
  "Souk Ahras",
  "Tipaza",
  "Mila",
  "Aïn Defla",
  "Naâma",
  "Aïn Témouchent",
  "Ghardaïa",
  "Relizane",
  "El M'Ghair",
  "El Menia",
  "Ouled Djellal",
  "Bordj Badji Mokhtar",
  "Béni Abbès",
  "Timimoun",
  "Touggourt",
  "Djanet",
  "In Salah",
  "In Guezzam",
];
  

  final List<String> days = [
    "Lundi","Mardi","Mercredi","Jeudi","Vendredi","Samedi","Dimanche"
  ];

  Color get mainColor =>
      widget.role == "client"
          ? AppColors.clientBlue
          : AppColors.prestatairePink;

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.white30),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: mainColor),
      ),
    );
  }

  Widget space() => const SizedBox(height: 14);

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF203A43),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  // 📅 DATE DE NAISSANCE + AGE
  Future<void> pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );

    if (picked != null) {
      final today = DateTime.now();
      final calculatedAge = today.year - picked.year -
          ((today.month < picked.month ||
                  (today.month == picked.month && today.day < picked.day))
              ? 1
              : 0);

      setState(() {
        birthDate = picked;
        age = calculatedAge;
      });
    }
  }

  Future<void> pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStart) startTime = picked;
        else endTime = picked;
      });
    }
  }

 bool validate() {
  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');

  if (nameController.text.trim().isEmpty ||
      emailController.text.trim().isEmpty ||
      passwordController.text.isEmpty ||
      confirmPasswordController.text.isEmpty ||
      phoneController.text.trim().isEmpty ||
      addressController.text.trim().isEmpty ||
      selectedCity == null ||
      birthDate == null ||
      gender == null) {
    showError("Veuillez remplir tous les champs");
    return false;
  }

  if (!emailRegex.hasMatch(emailController.text.trim())) {
    showError("Email invalide");
    return false;
  }

  if (passwordController.text.length < 6) {
    showError("Mot de passe trop court (min 6 caractères)");
    return false;
  }

  if (passwordController.text != confirmPasswordController.text) {
    showError("Les mots de passe ne correspondent pas");
    return false;
  }

  if (age != null && age! < 18) {
    showError("Vous devez avoir au moins 18 ans");
    return false;
  }

  if (widget.role == "prestataire") {
    if (service == null || subService == null) {
      showError("Service obligatoire");
      return false;
    }
  }

  return true;
}

 Future<void> register() async {
  if (!validate()) return;

  if (!mounted) return;
setState(() => isLoading = true);

  try {
    final userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    final uid = userCredential.user!.uid;

    final userData = {
      "uid": uid,
      "name": nameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": phoneController.text.trim(),
      "address": addressController.text.trim(),
      "photo": photoController.text.trim().isEmpty
          ? null
          : photoController.text.trim(),
      "description": descriptionController.text.trim(),
      "city": selectedCity,
      "gender": gender,
      "birthDate": Timestamp.fromDate(birthDate!),
      "age": age,
      "role": widget.role,
      "service": service ?? "",
      "subService": subService ?? "",
      "companyName": companyController.text.trim().isEmpty
          ? null
          : companyController.text.trim(),
      "availability": {
        "days": selectedDays,
        "start": startTime != null
            ? "${startTime!.hour}:${startTime!.minute}"
            : null,
        "end": endTime != null
            ? "${endTime!.hour}:${endTime!.minute}"
            : null,
      },
      "createdAt": FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .set(userData);

    if (!mounted) return;
    Navigator.pop(context);
  } catch (e) {
    showError("Erreur: $e");
  }

  setState(() => isLoading = false);
}

  Widget buildDays() {
    return Wrap(
      spacing: 6,
      children: days.map((d) {
        final selected = selectedDays.contains(d);
        return FilterChip(
          label: Text(d),
          selected: selected,
          onSelected: (v) {
            setState(() {
              v ? selectedDays.add(d) : selectedDays.remove(d);
            });
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                const AppLogo(size: 90),
                space(),

                Text("Inscription ${widget.role}",
                    style: TextStyle(color: mainColor, fontSize: 22)),
                space(),

                TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: inputStyle("Nom complet")),
                space(),

                TextField(controller: emailController, style: const TextStyle(color: Colors.white), decoration: inputStyle("Email")),
                space(),

                TextField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputStyle("Mot de passe").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(Icons.visibility_off, color: Colors.white),
                      onPressed: () => setState(() => hidePassword = !hidePassword),
                    ),
                  ),
                ),
                space(),

                TextField(
                  controller: confirmPasswordController,
                  obscureText: hideConfirmPassword,
                  style: const TextStyle(color: Colors.white),
                  decoration: inputStyle("Confirmer mot de passe").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(Icons.visibility_off, color: Colors.white),
                      onPressed: () => setState(() => hideConfirmPassword = !hideConfirmPassword),
                    ),
                  ),
                ),
                space(),

                TextField(controller: phoneController, style: const TextStyle(color: Colors.white), decoration: inputStyle("Téléphone")),
                space(),

                TextField(controller: addressController, style: const TextStyle(color: Colors.white), decoration: inputStyle("Adresse")),
                space(),

                TextField(controller: photoController, style: const TextStyle(color: Colors.white), decoration: inputStyle("Photo URL")),
                space(),

                TextField(controller: descriptionController, style: const TextStyle(color: Colors.white), decoration: inputStyle("Description")),
                space(),

                GestureDetector(
                  onTap: pickBirthDate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white24),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      birthDate == null
                          ? "Date de naissance"
                          : "${birthDate!.day}/${birthDate!.month}/${birthDate!.year} (Âge: $age)",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                space(),

                DropdownButtonFormField<String>(
                  value: gender,
                  dropdownColor: const Color(0xFF203A43),
                  items: const [
                    DropdownMenuItem(value: "homme", child: Text("Homme", style: TextStyle(color: Colors.white))),
                    DropdownMenuItem(value: "femme", child: Text("Femme", style: TextStyle(color: Colors.white))),
                  ],
                  onChanged: (v) => setState(() => gender = v),
                  decoration: inputStyle("Sexe"),
                ),
                space(),

                DropdownButtonFormField<String>(
                  value: selectedCity,
                  dropdownColor: const Color(0xFF203A43),
                  items: cities.map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c, style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => selectedCity = v),
                  decoration: inputStyle("Ville"),
                ),

                if (widget.role == "prestataire") ...[
                  space(),

                 // ================= SERVICE =================
DropdownButtonFormField<String>(
  value: service,
  dropdownColor: const Color(0xFF203A43),
  items: const [
    DropdownMenuItem(
      value: "menage",
      child: Text("Ménage", style: TextStyle(color: Colors.white)),
    ),
    DropdownMenuItem(
      value: "reparation",
      child: Text("Réparation", style: TextStyle(color: Colors.white)),
    ),
    DropdownMenuItem(
      value: "renovation",
      child: Text("Rénovation", style: TextStyle(color: Colors.white)),
    ),
    DropdownMenuItem(
      value: "autres",
      child: Text("Autres", style: TextStyle(color: Colors.white)),
    ),
  ],
  onChanged: (v) {
    setState(() {
      service = v;
      subService = null;
    });
  },
  decoration: inputStyle("Service"),
),

space(),

// ================= MENAGE =================
if (service == "menage")
  DropdownButtonFormField<String>(
    value: subService,
    dropdownColor: const Color(0xFF203A43),
    items: const [
      DropdownMenuItem(
        value: "femme_menage",
        child: Text("Femme de ménage", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "entreprise_menage",
        child: Text("Entreprise de ménage", style: TextStyle(color: Colors.white)),
      ),
    ],
    onChanged: (v) => setState(() => subService = v),
    decoration: inputStyle("Sous-service"),
  ),

// 👉 NOM ENTREPRISE (IMPORTANT)
if (subService == "entreprise_menage") ...[
  space(),
  TextField(
    controller: companyController,
    style: const TextStyle(color: Colors.white),
    decoration: inputStyle("Nom de l'entreprise"),
  ),
],

space(),

// ================= REPARATION =================
if (service == "reparation")
  DropdownButtonFormField<String>(
    value: subService,
    dropdownColor: const Color(0xFF203A43),
    items: const [
      DropdownMenuItem(
        value: "electricien",
        child: Text("Électricien", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "plombier",
        child: Text("Plombier", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "serrurier",
        child: Text("Serrurier", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "chauffagiste",
        child: Text("Chauffagiste", style: TextStyle(color: Colors.white)),
      ),
    ],
    onChanged: (v) => setState(() => subService = v),
    decoration: inputStyle("Sous-service"),
  ),

// ================= RENOVATION =================
if (service == "renovation")
  DropdownButtonFormField<String>(
    value: subService,
    dropdownColor: const Color(0xFF203A43),
    items: const [
      DropdownMenuItem(
        value: "peinture",
        child: Text("Peinture", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "carrelage",
        child: Text("Carrelage", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "maconnerie",
        child: Text("Maçonnerie", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "demenagement",
        child: Text("Déménagement", style: TextStyle(color: Colors.white)),
      ),
    ],
    onChanged: (v) => setState(() => subService = v),
    decoration: inputStyle("Sous-service"),
  ),

// ================= AUTRES =================
if (service == "autres")
  DropdownButtonFormField<String>(
    value: subService,
    dropdownColor: const Color(0xFF203A43),
    items: const [
      DropdownMenuItem(
        value: "babysitting",
        child: Text("Babysitting", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "animaux",
        child: Text("Animaux", style: TextStyle(color: Colors.white)),
      ),
      DropdownMenuItem(
        value: "soins",
        child: Text("Soins", style: TextStyle(color: Colors.white)),
      ),
    ],
    onChanged: (v) => setState(() => subService = v),
    decoration: inputStyle("Sous-service"),
  ),

                  space(),
                  buildDays(),
                  space(),

                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => pickTime(true),
                        child: const Text("Début"),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () => pickTime(false),
                        child: const Text("Fin"),
                      ),
                    ],
                  ),
                ],

                space(),

                isLoading
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: mainColor),
                          child: const Text("Créer compte", style: TextStyle(color: Colors.white)),
                          onPressed: register,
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