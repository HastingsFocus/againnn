import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/chat_service.dart';
import '../routes/app_routes.dart';
import '../services/notification_service.dart';
import '../widgets/gradient_background.dart';
import '../constants/app_styles.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final chatService = ChatService();

  @override
  void initState() {
    super.initState();
    // Initialize notifications
    NotificationService.initNotifications(context);
  }

  Future<String> getDisplayName() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUserId).get();
    return doc['displayName'] ?? 'Anonymous';
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, // to show gradient behind scaffold
        appBar: AppBar(
          leading: Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu), // three lines icon
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
          title: FutureBuilder<String>(
            future: getDisplayName(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Text('Loading...');
              }
              return Text('Hi, ${snapshot.data}');
            },
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.deepPurple),
                child: Text(
                  'Menu',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
              ListTile(
                leading: Icon(Icons.edit),
                title: Text('Edit Profile'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/edit-profile');
                },
              ),
              ListTile(
                leading: Icon(Icons.logout),
                title: Text('Logout'),
                onTap: () {
                  FirebaseAuth.instance.signOut();
                  Navigator.pushReplacementNamed(context, AppRoutes.signIn);
                },
              ),
            ],
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🟩 Top horizontal list of all users (except current)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where(FieldPath.documentId, isNotEqualTo: currentUserId)
                  .snapshots(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) {
                  return SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
                }

                final allUsers = userSnapshot.data!.docs;

                return SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: allUsers.length,
                    itemBuilder: (context, index) {
                      final user = allUsers[index];
                      final name = user['displayName'] ?? 'Unknown';
                      final otherUserId = user.id;

                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.chat,
                            arguments: {
                              'userId': otherUserId,
                              'displayName': name,
                            },
                          );
                        },
                        child: Container(
                          width: 80,
                          margin: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              name.length > 8 ? name.substring(0, 8) + '…' : name,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
              child: Text(
                'Recent Chats',
                style: AppStyles.subtitle.copyWith(fontWeight: FontWeight.bold),
              ),
            ),

            // 🟩 Recent chats vertical list
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('recentChats')
                    .doc(currentUserId)
                    .collection('chats')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, recentSnapshot) {
                  if (!recentSnapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final recentChats = recentSnapshot.data!.docs;

                  if (recentChats.isEmpty) {
                    return Center(child: Text('No recent chats yet.'));
                  }

                  return ListView.builder(
                    itemCount: recentChats.length,
                    itemBuilder: (context, index) {
                      final chat = recentChats[index];
                      final name = chat['displayName'] ?? 'Unknown';
                      final lastMessage = chat['lastMessage'] ?? '';
                      final otherUserId = chat.id;

                      return ListTile(
                        title: Text(name),
                        subtitle: Text(lastMessage),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.chat,
                            arguments: {
                              'userId': otherUserId,
                              'displayName': name,
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
