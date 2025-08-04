import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/app_button.dart';
import '../widgets/app_textfield.dart';
import '../widgets/gradient_background.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';

class ProfileEditPage extends StatefulWidget {
  @override
  _ProfileEditPageState createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final nameCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  String gender = 'Male';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUserId).get();
    final data = doc.data();
    if (data != null) {
      nameCtrl.text = data['displayName'] ?? '';
      ageCtrl.text = data['age']?.toString() ?? '';
      gender = data['gender'] ?? 'Male';
    }
    setState(() => isLoading = false);
  }

  Future<void> saveProfile() async {
    setState(() => isLoading = true);
    await FirebaseFirestore.instance.collection('users').doc(currentUserId).update({
      'displayName': nameCtrl.text.trim(),
      'age': int.tryParse(ageCtrl.text.trim()) ?? 0,
      'gender': gender,
    });
    setState(() => isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text('Edit Profile')),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: SingleChildScrollView(
            child: Column(
              children: [
                AppTextField(
                  hintText: 'Display Name',
                  controller: nameCtrl,
                ),
                SizedBox(height: AppConstants.paddingMedium),
                AppTextField(
                  hintText: 'Age',
                  controller: ageCtrl,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: AppConstants.paddingMedium),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Gender', style: AppStyles.subtitle),
                ),
                SizedBox(height: AppConstants.paddingSmall),
                DropdownButton<String>(
                  value: gender,
                  isExpanded: true,
                  underline: Container(height: 1, color: Colors.grey),
                  items: ['Male', 'Female', 'Other']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) => setState(() => gender = val!),
                ),
                SizedBox(height: AppConstants.paddingLarge),
                AppButton(
                  text: 'Save Changes',
                  onPressed: saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
