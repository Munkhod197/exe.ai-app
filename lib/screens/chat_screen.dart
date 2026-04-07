import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../language_provider.dart';
import '../theme_provider.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Map<String, dynamic>> _allSessions = [];
  int _currentSessionIndex = 0;
  bool _isLoading = false;
  late GenerativeModel _model;

  String _userName = "User";
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    const apiKey = "AIzaSyBMAvGMISB6gC6yR30cuxjKxZJQbQbh_MM";

    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
      systemInstruction: Content.system(
        "Чи бол EXE.AI. Чи ухаалаг, туслах чадвартай, орчин үеийн Cyberpunk хэв маягтай AI юм. "
        "Монгол болон Англи хэлээр маш сайн ярьдаг. Хариултаа товч бөгөөд ойлгомжтой өгөөрэй."
      ),
    );

    _loadData();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedPath = prefs.getString('user_profile_image');
    final String savedName = prefs.getString('user_name') ?? "User";

    if (mounted) {
      setState(() {
        _userName = savedName;
        if (savedPath != null && File(savedPath).existsSync()) {
          _profileImagePath = savedPath;
        } else {
          _profileImagePath = null;
        }
      });
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('exe_ai_sessions', json.encode(_allSessions));
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedData = prefs.getString('exe_ai_sessions');
    setState(() {
      if (savedData != null) {
        _allSessions = List<Map<String, dynamic>>.from(json.decode(savedData));
        _currentSessionIndex = 0;
      } else {
        _createNewSession();
      }
    });
    _scrollToBottom();
  }

  void _createNewSession() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    setState(() {
      _allSessions.insert(0, {
        "title": "New Chat",
        "messages": [
          {"text": lang.t("welcome_msg") ?? "Hello! How can I help you?", "isUser": false}
        ]
      });
      _currentSessionIndex = 0;
    });
    _saveData();
  }

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty || _isLoading) return;
    String userText = _controller.text;
    setState(() {
      _allSessions[_currentSessionIndex]['messages'].add({"text": userText, "isUser": true});
      if (_allSessions[_currentSessionIndex]['title'] == "New Chat") {
        _allSessions[_currentSessionIndex]['title'] = userText.length > 20 ? "${userText.substring(0, 20)}..." : userText;
      }
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();

    try {
      final response = await _model.generateContent([Content.text(userText)]);
      setState(() {
        _allSessions[_currentSessionIndex]['messages'].add({
          "text": response.text ?? "EXE.AI: Холболт тасарлаа.",
          "isUser": false
        });
        _isLoading = false;
      });
      await _saveData();
    } catch (e) {
      setState(() {
        _allSessions[_currentSessionIndex]['messages'].add({"text": "System Error: Gemini API failure.", "isUser": false});
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Consumer<ThemeProvider>(
      builder: (context, theme, child) {
        final currentMessages = _allSessions.isNotEmpty ? _allSessions[_currentSessionIndex]['messages'] as List : [];

        return Scaffold(
          key: _scaffoldKey,
          extendBodyBehindAppBar: true,
          drawer: _buildPremiumDrawer(lang, theme),
          body: Container(
            decoration: const BoxDecoration(color: Color(0xFF030306)),
            child: Stack(
              children: [
                Positioned(top: -100, right: -50, child: _buildBlurCircle(theme.accentColor.withOpacity(0.12))),
                SafeArea(
                  child: Column(
                    children: [
                      _buildHeader(theme),
                      Expanded(child: _buildChatList(currentMessages, theme)),
                      _buildMessageInput(lang, theme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeProvider theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28), 
            onPressed: () {
              _loadProfileData(); 
              _scaffoldKey.currentState?.openDrawer();
            }
          ),
          _buildCyberLogo(theme),
          GestureDetector(
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
              _loadProfileData(); 
            },
            child: CircleAvatar(
              radius: 18,
              backgroundColor: theme.accentColor.withOpacity(0.1),
              backgroundImage: _profileImagePath != null ? FileImage(File(_profileImagePath!)) : null,
              child: _profileImagePath == null 
                  ? Text(_userName.isNotEmpty ? _userName[0].toUpperCase() : "U", 
                      style: TextStyle(color: theme.accentColor, fontSize: 12, fontWeight: FontWeight.bold)) 
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumDrawer(LanguageProvider lang, ThemeProvider theme) {
    return Drawer(
      backgroundColor: const Color(0xFF030306),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topRight: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.accentColor.withOpacity(0.15), Colors.transparent],
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    Navigator.pop(context); 
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                    _loadProfileData();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.accentColor.withOpacity(0.5), width: 1.5),
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFF141221),
                      backgroundImage: _profileImagePath != null ? FileImage(File(_profileImagePath!)) : null,
                      child: _profileImagePath == null 
                          ? Text(_userName.isNotEmpty ? _userName[0].toUpperCase() : "U", 
                              style: TextStyle(color: theme.accentColor, fontSize: 20, fontWeight: FontWeight.bold)) 
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName, 
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          "PRO ACCOUNT", 
                          style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: InkWell(
              onTap: () { _createNewSession(); Navigator.pop(context); },
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_rounded, color: theme.accentColor, size: 22),
                    const SizedBox(width: 12),
                    const Text("New Chat", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
          const Divider(color: Colors.white10, indent: 20, endIndent: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _allSessions.length,
              itemBuilder: (context, index) {
                bool isSelected = index == _currentSessionIndex;
                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? theme.accentColor.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.chat_bubble_outline_rounded, color: isSelected ? theme.accentColor : Colors.white24, size: 18),
                    title: Text(
                      _allSessions[index]['title'],
                      style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () { 
                      setState(() => _currentSessionIndex = index); 
                      Navigator.pop(context); 
                      _scrollToBottom(); 
                    },
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05)))),
            child: ListTile(
              leading: const Icon(Icons.settings_outlined, color: Colors.white54),
              title: const Text("Settings", style: TextStyle(color: Colors.white54, fontSize: 14)),
              onTap: () async {
                Navigator.pop(context); 
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                _loadProfileData();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatList(List messages, ThemeProvider theme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length) return _buildLoadingIndicator(theme);
        final m = messages[index];
        bool isUser = m["isUser"];
        return Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              color: isUser ? theme.accentColor.withOpacity(0.15) : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isUser ? 20 : 0),
                bottomRight: Radius.circular(isUser ? 0 : 20),
              ),
              border: Border.all(color: theme.accentColor.withOpacity(isUser ? 0.3 : 0.05)),
            ),
            child: SelectableText(m["text"], style: const TextStyle(color: Colors.white, fontSize: 15)),
          ),
        );
      },
    );
  }

  Widget _buildMessageInput(LanguageProvider lang, ThemeProvider theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 25),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: theme.accentColor.withOpacity(0.2))
        ),
        child: Row(
          children: [
            IconButton(icon: Icon(Icons.add_circle_outline_rounded, color: theme.accentColor), onPressed: () {}),
            Expanded(
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: lang.t("chat_hint") ?? "Ask anything...", hintStyle: const TextStyle(color: Colors.white24), border: InputBorder.none),
              )
            ),
            IconButton(icon: Icon(Icons.send_rounded, color: theme.accentColor), onPressed: _sendMessage),
          ],
        ),
      ),
    );
  }

  Widget _buildCyberLogo(ThemeProvider theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: theme.accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: theme.accentColor.withOpacity(0.5))),
      child: const Text("EXE.AI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
    );
  }

  Widget _buildBlurCircle(Color color) {
    return Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: color), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90), child: Container()));
  }

  Widget _buildLoadingIndicator(ThemeProvider theme) {
    return Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: theme.accentColor))));
  }
}