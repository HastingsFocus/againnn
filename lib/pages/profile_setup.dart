import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../routes/app_routes.dart';
import '../widgets/app_button.dart';
import '../widgets/app_textfield.dart';
import '../widgets/gradient_background.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';

class ProfileSetupPage extends StatefulWidget {
  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final nameCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  String gender = 'Male'; // default
  bool isLoading = false;
  String error = '';

  Future<void> saveProfile() async {
    if (nameCtrl.text.trim().isEmpty || ageCtrl.text.trim().isEmpty) {
      setState(() => error = 'Please fill all fields');
      return;
    }

    setState(() {
      isLoading = true;
      error = '';
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'displayName': nameCtrl.text.trim(),
        'age': ageCtrl.text.trim(),
        'gender': gender,
      });

      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      setState(() => error = 'Failed to save profile: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text('Set up your profile')),
        body: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
                    child: Text(error, style: TextStyle(color: Colors.red)),
                  ),
                AppTextField(
                  hintText: 'Your Name',
                  controller: nameCtrl,
                ),
                SizedBox(height: AppConstants.paddingMedium),
                AppTextField(
                  hintText: 'Your Age',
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
                  items: ['Male', 'Female', 'Other'].map((g) {
                    return DropdownMenuItem(value: g, child: Text(g));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => gender = value);
                  },
                  isExpanded: true,
                  underline: Container(
                    height: 1,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: AppConstants.paddingLarge),
                isLoading
                    ? CircularProgressIndicator()
                    : AppButton(
                  text: 'Save Profile',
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
