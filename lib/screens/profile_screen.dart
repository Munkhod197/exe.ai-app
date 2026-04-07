import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Шинээр нэмсэн
import '../language_provider.dart';
import '../theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _loadCurrentData(); // Одоо байгаа өгөгдлийг ачаалах
  }

  // --- ХАДГАЛАГДСАН МЭДЭЭЛЛИЙГ УНШИХ ---
  Future<void> _loadCurrentData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('user_name') ?? "Munkhod";
      _emailController.text = prefs.getString('user_email') ?? "munkhodm74@gmail.com";
      String? imagePath = prefs.getString('user_profile_image');
      if (imagePath != null && File(imagePath).existsSync()) {
        _image = File(imagePath);
      }
    });
  }

  // --- МЭДЭЭЛЛИЙГ ХАДГАЛАХ ---
  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _nameController.text);
    await prefs.setString('user_email', _emailController.text);
    if (_image != null) {
      await prefs.setString('user_profile_image', _image!.path);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final theme = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF030306),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          lang.t("edit_profile") ?? "EDIT PROFILE", 
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: () async {
                // 1. Өгөгдлийг SharedPreferences руу хадгалах
                await _saveProfile();

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(lang.t("success_save") ?? "Changes Saved"),
                      backgroundColor: theme.accentColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    )
                  );
                  // 2. Хадгалсны дараа буцах
                  Navigator.pop(context);
                }
              },
              child: Text(
                lang.t("save") ?? "SAVE", 
                style: TextStyle(color: theme.accentColor, fontWeight: FontWeight.w900)
              ),
            ),
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0B14), Color(0xFF030306)],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 120),
          child: Column(
            children: [
              _buildProfileAvatar(theme),
              const SizedBox(height: 45),
              _buildTextField(lang.t("full_name") ?? "Full Name", _nameController, Icons.person_outline_rounded, theme),
              const SizedBox(height: 24),
              _buildTextField(lang.t("email") ?? "Email Address", _emailController, Icons.alternate_email_rounded, theme),
              const SizedBox(height: 24),
              _buildPasswordField(lang, theme),
              const SizedBox(height: 40),
              _buildStatusCard(lang, theme),
            ],
          ),
        ),
      ),
    );
  }

  // --- Avatar, TextField, StatusCard хэсгүүдийг чиний өмнөх кодоор хэвээр үлдээнэ ---
  Widget _buildProfileAvatar(ThemeProvider theme) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 145, height: 145,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: theme.accentColor.withOpacity(0.15), blurRadius: 30, spreadRadius: 5)]
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [theme.accentColor, theme.accentColor.withOpacity(0.1), Colors.white24],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
          ),
          child: CircleAvatar(
            radius: 65,
            backgroundColor: const Color(0xFF13111C),
            backgroundImage: _image != null ? FileImage(_image!) : null,
            child: _image == null 
              ? Text("M", style: TextStyle(color: theme.accentColor.withOpacity(0.9), fontSize: 48, fontWeight: FontWeight.bold)) 
              : null,
          ),
        ),
        Positioned(
          bottom: 2, right: 2,
          child: GestureDetector(
            onTap: _pickImage,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.accentColor, shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF030306), width: 4),
              ),
              child: const Icon(Icons.camera_enhance_rounded, size: 20, color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, ThemeProvider theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 10),
          child: Text(label.toUpperCase(), style: const TextStyle(color: Colors.white30, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.8)),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: TextField(
              controller: controller,
              cursorColor: theme.accentColor,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: theme.accentColor.withOpacity(0.6), size: 20),
                filled: true,
                fillColor: Colors.white.withOpacity(0.04),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: theme.accentColor.withOpacity(0.5))),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(LanguageProvider lang, ThemeProvider theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 10),
          child: Text((lang.t("password") ?? "PASSWORD").toUpperCase(), style: const TextStyle(color: Colors.white30, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.8)),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: TextField(
              obscureText: _obscurePassword,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.lock_person_outlined, color: theme.accentColor.withOpacity(0.6)),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white24),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.04),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: theme.accentColor.withOpacity(0.5))),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(LanguageProvider lang, ThemeProvider theme) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.accentColor.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_rounded, color: theme.accentColor, size: 26),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lang.t("status") ?? "ACCOUNT STATUS", style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900)),
                Text(lang.t("pro_active") ?? "PRO ACTIVE", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}