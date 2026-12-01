import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/chat_model.dart';
import '../providers/auth_provider.dart';
import '../services/chat_service.dart';
import '../utils/constants.dart';
import 'chat_room_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ChatService().chats(uid),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final chats = snap.data!.docs
              .map((d) => ChatSummary.fromDoc(d))
              .where((c) => c.lastMessage.isNotEmpty)
              .toList()
            ..sort((a, b) => (b.lastTime ?? DateTime(2000))
                .compareTo(a.lastTime ?? DateTime(2000)));

          if (chats.isEmpty) {
            return const Center(child: Text('Belum ada percakapan'));
          }
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final c = chats[i];
              final other = c.otherName(uid);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.navy,
                  child: Text(
                    other.isNotEmpty ? other[0].toUpperCase() : '?',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(other,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  '${c.reportName} • ${c.lastMessage}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  c.lastTime == null
                      ? ''
                      : DateFormat('HH:mm').format(c.lastTime!),
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatRoomScreen(
                      chatId: c.id,
                      title: other,
                      reportName: c.reportName,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}