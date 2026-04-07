import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart'; 
import '../language_provider.dart';
import '../theme_provider.dart';
import 'login_screen.dart'; 
import 'profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentModel = "EXE.AI v1 (Turbo)";
  String _userName = "User"; 
  String? _profileImagePath;

  final List<Map<String, dynamic>> _cyberColors = [
    {"name": "Purple Neon", "color": Colors.purpleAccent},
    {"name": "Cyan Glitch", "color": Colors.cyanAccent},
    {"name": "Pink Cyber", "color": Colors.pinkAccent},
    {"name": "Green Matrix", "color": Colors.greenAccent},
    {"name": "Amber Retro", "color": Colors.orangeAccent},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData(); 
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? "User";
      _profileImagePath = prefs.getString('user_profile_image');
    });
  }

  void _showColorPickerSheet(ThemeProvider theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF141221),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 45, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 25),
            const Text("SYSTEM ACCENT COLOR", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
            const SizedBox(height: 20),
            ..._cyberColors.map((c) {
              final bool isSelected = theme.selectedColorName == c['name'];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
                leading: Container(
                  width: 20, height: 20, 
                  decoration: BoxDecoration(
                    color: c['color'], 
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: c['color'].withOpacity(0.4), blurRadius: 10, spreadRadius: 1)]
                  ),
                ),
                title: Text(c['name'], style: TextStyle(color: isSelected ? c['color'] : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                trailing: isSelected ? Icon(Icons.check_circle_rounded, color: c['color'], size: 22) : null,
                onTap: () {
                  theme.setAccentColor(c['color'], c['name']);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(LanguageProvider lang) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AlertDialog(
          backgroundColor: const Color(0xFF0D0B14).withOpacity(0.9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: BorderSide(color: Colors.redAccent.withOpacity(0.2))),
          title: Text(lang.t("logout") ?? "Logout", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          content: Text(lang.t("logout_confirm") ?? "Are you sure you want to terminate the session?", style: const TextStyle(color: Colors.white70, fontSize: 14)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(lang.t("no") ?? "Cancel", style: const TextStyle(color: Colors.white38))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.1), foregroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false),
              child: Text(lang.t("yes") ?? "Terminate"),
            ),
          ],
        ),
      ),
    );
  }

  void _showSelectionSheet(String title, List<String> options, String currentValue, Function(String) onSelect, Color accentColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 25),
        decoration: const BoxDecoration(color: Color(0xFF141221), borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 25),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 15),
            ...options.map((opt) => ListTile(
              title: Text(opt, style: TextStyle(color: opt == currentValue ? accentColor : Colors.white70)),
              onTap: () { onSelect(opt); Navigator.pop(context); },
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final theme = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF030306),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(lang.t("title") ?? "SETTINGS", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 2)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18), onPressed: () => Navigator.pop(context)),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF030306), Color(0xFF0D0B14)])),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          physics: const BouncingScrollPhysics(),
          children: [
            _buildSectionTitle(lang.t("account") ?? "Account", theme.accentColor),
            
            _buildSettingTile(
              theme: theme,
              icon: Icons.person_outline_rounded,
              title: lang.t("edit_profile") ?? "Edit Profile",
              subtitle: "$_userName | ${lang.t("pro_acc") ?? "Pro User"}", 
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                _loadUserData(); // Профайлаас буцаж ирэхэд нэрийг шинэчилнэ
              },
            ),

            const SizedBox(height: 25),
            _buildSectionTitle(lang.t("app_settings") ?? "System", theme.accentColor),
            
            _buildSettingTile(
              theme: theme,
              icon: Icons.palette_outlined,
              title: "Interface Color",
              subtitle: theme.selectedColorName,
              onTap: () => _showColorPickerSheet(theme),
            ),

            _buildSettingTile(
              theme: theme,
              icon: Icons.auto_awesome_outlined,
              title: lang.t("ai_model") ?? "AI Intelligence",
              subtitle: _currentModel,
              onTap: () => _showSelectionSheet(lang.t("ai_model") ?? "Model Selection", ["EXE.AI v1 (Turbo)", "EXE.AI v2 (Pro)"], _currentModel, (val) => setState(() => _currentModel = val), theme.accentColor),
            ),
            
            _buildSettingTile(
              theme: theme,
              icon: Icons.language_rounded,
              title: lang.t("language") ?? "Language",
              subtitle: lang.providerLanguage, 
              onTap: () => _showSelectionSheet(lang.t("language") ?? "Language Selection", ["English (US)", "Монгол хэл"], lang.providerLanguage, (val) => lang.changeLanguage(val), theme.accentColor),
            ),
            
            const SizedBox(height: 25),
            _buildSectionTitle(lang.t("support") ?? "Support", theme.accentColor),
            _buildSettingTile(
              theme: theme,
              icon: Icons.info_outline_rounded,
              title: "About System",
              subtitle: "Version 1.0.4",
              onTap: () => showAboutDialog(context: context, applicationName: "EXE.AI", applicationVersion: "1.0.4", applicationIcon: Icon(Icons.bolt_rounded, color: theme.accentColor, size: 40)),
            ),
            
            const SizedBox(height: 40),
            _buildLogoutButton(lang),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(title.toUpperCase(), style: TextStyle(color: color.withOpacity(0.5), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
    );
  }

  Widget _buildSettingTile({required ThemeProvider theme, required IconData icon, required String title, String? subtitle, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withOpacity(0.05))),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: theme.accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: theme.accentColor, size: 22),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
        subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12)) : null,
        trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white12, size: 12),
      ),
    );
  }

  Widget _buildLogoutButton(LanguageProvider lang) {
    return InkWell(
      onTap: () => _showLogoutDialog(lang),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.02), border: Border.all(color: Colors.redAccent.withOpacity(0.2)), borderRadius: BorderRadius.circular(22)),
        child: Center(child: Text(lang.t("logout") ?? "LOGOUT SESSION", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5))),
      ),
    );
  }
}