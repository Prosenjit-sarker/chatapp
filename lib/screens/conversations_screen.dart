import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'chat_screen.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  List<Map<String, dynamic>> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final convos = await ApiService.getConversations();
      setState(() => _conversations = convos);
    } catch (e) {
      setState(() => _conversations = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversations'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _conversations.isEmpty
          ? const Center(child: Text('No conversations'))
          : ListView.builder(
        itemCount: _conversations.length,
        itemBuilder: (context, i) {
          final convo = _conversations[i];
          return ListTile(
            title: Text(convo['name'] ?? 'Unknown'),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    conversationId: convo['id'],
                    title: convo['name'] ?? 'Chat',
                  )));
            },
          );
        },
      ),
    );
  }
}
