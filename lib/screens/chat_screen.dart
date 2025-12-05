import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';

class ChatScreen extends StatefulWidget {
  final int conversationId;
  final String title;
  const ChatScreen({required this.conversationId, required this.title, super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Message> messages = [];
  Timer? _pollTimer;
  bool _sending = false;
  final ScrollController _scrollController = ScrollController();
  int? currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _fetchMessages();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _fetchMessages());
  }

  Future<void> _loadCurrentUser() async {
    // For demo, assume user id = 1. Ideally save userId on login
    setState(() => currentUserId = 1);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchMessages() async {
    try {
      final list = await ApiService.getMessages(widget.conversationId);
      list.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      setState(() => messages = list);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    } catch (e) {
      // optional snackbar
    }
  }

  Future<void> _onSend(String text) async {
    if (text.trim().isEmpty) return;
    setState(() => _sending = true);
    final ok = await ApiService.sendMessage(widget.conversationId, text.trim());
    setState(() => _sending = false);
    if (ok) await _fetchMessages();
    else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Send failed')));
  }

  String _formatTime(DateTime dt) => DateFormat('hh:mm a').format(dt);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(child: Text('No messages yet'))
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                final m = messages[i];
                final isMe = m.senderId == currentUserId;
                return Column(
                  crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    MessageBubble(text: m.text, isMe: isMe),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(_formatTime(m.timestamp), style: const TextStyle(fontSize: 10)),
                    ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          ChatInput(onSend: _onSend, sending: _sending),
        ],
      ),
    );
  }
}
