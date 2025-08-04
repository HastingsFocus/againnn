import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../routes/app_routes.dart';
import '../widgets/app_button.dart';
import '../widgets/app_textfield.dart';
import '../widgets/gradient_background.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';

class SignInPage extends StatefulWidget {
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  String error = '';
  String info = '';
  bool isLoading = false;

  void login() async {
    setState(() {
      error = '';
      info = '';
      isLoading = true;
    });
    if (_formKey.currentState!.validate()) {
      try {
        final user = await _authService.signIn(
          emailCtrl.text.trim(),
          passwordCtrl.text.trim(),
        );
        if (user != null) {
          final isSetup = await _authService.isProfileSetup(user.uid);
          if (isSetup) {
            Navigator.pushReplacementNamed(context, AppRoutes.home);
          } else {
            Navigator.pushReplacementNamed(context, AppRoutes.profileSetup);
          }
        }
      } catch (e) {
        setState(() => error = e.toString());
      } finally {
        setState(() => isLoading = false);
      }
    } else {
      setState(() => isLoading = false);
    }
  }

  void forgotPassword() async {
    setState(() {
      error = '';
      info = '';
    });
    if (emailCtrl.text.isEmpty || !emailCtrl.text.contains('@')) {
      setState(() {
        error = 'Please enter a valid email to reset password';
      });
      return;
    }
    try {
      await _authService.sendPasswordResetEmail(emailCtrl.text.trim());
      setState(() {
        info = 'Password reset email sent! Check your inbox.';
      });
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text('Sign In')),
        body: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
                        child: Text(error, style: TextStyle(color: Colors.red)),
                      ),
                    if (info.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
                        child: Text(info, style: TextStyle(color: Colors.green)),
                      ),
                    AppTextField(
                      hintText: 'Email',
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: AppConstants.paddingMedium),
                    AppTextField(
                      hintText: 'Password',
                      controller: passwordCtrl,
                      obscureText: true,
                    ),
                    SizedBox(height: AppConstants.paddingLarge),
                    if (isLoading)
                      CircularProgressIndicator()
                    else
                      AppButton(
                        text: 'Login',
                        onPressed: login,
                      ),
                    SizedBox(height: AppConstants.paddingMedium),
                    TextButton(
                      onPressed: forgotPassword,
                      child: Text('Forgot Password?', style: AppStyles.body),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, AppRoutes.signUp);
                      },
                      child: Text('Don\'t have an account? Sign Up', style: AppStyles.body),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
