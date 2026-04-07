import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = "Монгол хэл";

  String get providerLanguage => _currentLanguage;

  LanguageProvider() {
    _loadLanguage(); 
  }

  final Map<String, Map<String, String>> _localizedText = {
    "English (US)": {
      "title": "Settings",
      "account": "Account",
      "edit_profile": "EDIT PROFILE",
      "pro_acc": "Pro Account",
      "notifications": "Notifications",
      "app_settings": "App Settings",
      "ai_model": "AI Model",
      "language": "Language",
      "logout": "Log Out",
      "logout_confirm": "Are you sure you want to log out?",
      "yes": "Yes",
      "no": "No",
      "welcome_back": "Welcome Back",
      "login_subtitle": "Welcome back to EXE.AI",
      "create_acc": "Create Account",
      "start_journey": "Start your new journey",
      "email": "Email Address",
      "full_name": "Full Name",
      "password": "Password",
      "login_btn": "Login",
      "register_btn": "Get Started",
      "no_acc": "Don't have an account? ",
      "have_acc": "Already have an account? ",
      "chat_hint": "Talk with EXE.AI...",
      "new_chat": "New Chat",
      "pick_img": "Pick Image",
      "pick_file": "Pick File",
      "save": "SAVE",
      "success_save": "Changes Saved Successfully", 
      "status": "ACCOUNT STATUS",
      "pro_active": "PRO PLAN ACTIVE",
      "manage": "MANAGE",
    },
    "Монгол хэл": {
      "title": "Тохиргоо",
      "account": "Бүртгэл",
      "edit_profile": "ПРОФАЙЛ ЗАСАХ",
      "pro_acc": "Про эрхтэй",
      "notifications": "Мэдэгдэл",
      "app_settings": "Апп тохиргоо",
      "ai_model": "AI Модель",
      "language": "Хэл",
      "logout": "Гарах",
      "logout_confirm": "Та системээс гарахдаа итгэлтэй байна уу?",
      "yes": "Тийм",
      "no": "Үгүй",
      "welcome_back": "Тавтай морил",
      "login_subtitle": "EXE.AI-д дахин тавтай морил",
      "create_acc": "Бүртгэл үүсгэх",
      "start_journey": "Өөрийн шинэ аяллаа эхлүүл",
      "email": "Имэйл хаяг",
      "full_name": "Овог нэр",
      "password": "Нууц үг",
      "login_btn": "Нэвтрэх",
      "register_btn": "Эхлүүлэх",
      "no_acc": "Аккаунт байхгүй юу? ",
      "have_acc": "Бүртгэлтэй юу? ",
      "chat_hint": "EXE.AI-тай ярилцах...",
      "new_chat": "Шинэ чат",
      "pick_img": "Зураг оруулах",
      "pick_file": "Файл оруулах",
      "save": "ХАДГАЛАХ",
      "success_save": "Амжилттай хадгалагдлаа",
      "status": "БҮРТГЭЛИЙН ТӨЛӨВ",
      "pro_active": "ПРО ЭРХ ИДЭВХТЭЙ",
      "manage": "УДИРДАХ",
    },
  };

  Future<void> changeLanguage(String newLang) async {
    _currentLanguage = newLang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', newLang);
    notifyListeners();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('app_language') ?? "Монгол хэл";
    notifyListeners();
  }

  String t(String key) => _localizedText[_currentLanguage]?[key] ?? key;
}