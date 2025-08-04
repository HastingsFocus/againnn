import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/chat_service.dart';
import '../widgets/gradient_background.dart';
import '../widgets/message_bubble.dart';
import '../widgets/app_textfield.dart';

class ChatPage extends StatefulWidget {
  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final messageCtrl = TextEditingController();
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;

  late String otherUserId;
  late String otherUserName;

  final chatService = ChatService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    otherUserId = args['userId'];
    otherUserName = args['displayName'];
  }

  void sendMessage() async {
    final text = messageCtrl.text.trim();
    if (text.isEmpty) return;

    await chatService.sendMessage(otherUserId, text);

    messageCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, // to show gradient behind scaffold
        appBar: AppBar(title: Text('Chat with $otherUserName')),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: chatService.getMessages(otherUserId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return Center(child: CircularProgressIndicator());

                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true, // newest messages at bottom
                    padding: const EdgeInsets.all(8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg['senderId'] == currentUserId;
                      final text = msg['message'] ?? msg['text'] ?? '';

                      return MessageBubble(
                        message: text,
                        isMe: isMe,
                      );
                    },
                  );
                },
              ),
            ),
            Divider(height: 1, color: Colors.white54),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: messageCtrl,
                      hintText: 'Type a message...',
                      // no border inside AppTextField by default
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send, color: Colors.white),
                    onPressed: sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
