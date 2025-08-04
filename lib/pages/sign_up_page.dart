import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../routes/app_routes.dart';
import '../widgets/app_button.dart';
import '../widgets/app_textfield.dart';
import '../widgets/gradient_background.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';

class SignUpPage extends StatefulWidget {
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _authService = AuthService();

  String error = '';
  String info = ''; // <-- NEW: success/info message
  bool isLoading = false;

  bool isValidPassword(String password) {
    final regex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[\W_]).{8,}$');
    return regex.hasMatch(password);
  }

  void register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
        error = '';
        info = '';
      });
      try {
        final user = await _authService.signUp(
          emailCtrl.text.trim(),
          passwordCtrl.text.trim(),
        );
        if (user != null) {
          setState(() {
            info = '✅ Account created! Please sign in.';
          });
          await Future.delayed(Duration(seconds: 1)); // brief pause to show message
          Navigator.pushReplacementNamed(context, AppRoutes.signIn);
        }
      } catch (e) {
        setState(() => error = e.toString());
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  void googleSignIn() async {
    setState(() {
      isLoading = true;
      error = '';
      info = '';
    });
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  void facebookSignIn() async {
    setState(() {
      isLoading = true;
      error = '';
      info = '';
    });
    try {
      final user = await _authService.signInWithFacebook();
      if (user != null) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text('Sign Up')),
        body: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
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
                  SizedBox(height: AppConstants.paddingMedium),
                  AppTextField(
                    hintText: 'Confirm Password',
                    controller: confirmCtrl,
                    obscureText: true,
                  ),
                  SizedBox(height: AppConstants.paddingLarge),
                  if (isLoading)
                    CircularProgressIndicator()
                  else
                    AppButton(
                      text: 'Create Account',
                      onPressed: register,
                    ),
                  SizedBox(height: AppConstants.paddingMedium),
                  Text('or', style: AppStyles.body.copyWith(color: Colors.grey)),
                  SizedBox(height: AppConstants.paddingMedium),
                  if (!isLoading)
                    AppButton(
                      text: 'Sign up with Google',
                      onPressed: googleSignIn,
                      isFilled: false,
                    ),
                  SizedBox(height: AppConstants.paddingMedium),
                  if (!isLoading)
                    AppButton(
                      text: 'Sign up with Facebook',
                      onPressed: facebookSignIn,
                      isFilled: false,
                    ),
                  SizedBox(height: AppConstants.paddingMedium),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, AppRoutes.signIn);
                    },
                    child: Text('Already have an account? Sign In'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
