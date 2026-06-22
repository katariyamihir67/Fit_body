import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _authService = AuthService();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  
  bool _otpSent = false;
  String _generatedOtp = '';
  bool _isLoading = false;

  void _sendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showError('Please enter your email.');
      return;
    }
    
    // Verify email belongs to current user or exists
    final currentEmail = await _authService.getCurrentUserEmail();
    if (currentEmail != email) {
      _showError('This email does not match your logged-in account.');
      return;
    }

    setState(() => _isLoading = true);
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    _generatedOtp = '7394'; // Simulated fixed OTP for demonstration
    setState(() {
      _otpSent = true;
      _isLoading = false;
    });

    if (!mounted) return;
    // Show simulated OTP to user since there's no real SMS gateway
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Simulated OTP'),
        content: Text('Your secure OTP code is: $_generatedOtp\n\n(This is shown because the app has no real SMS gateway backend)'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _verifyAndChangePassword() async {
    final otp = _otpController.text.trim();
    final newPassword = _newPasswordController.text.trim();

    if (otp.isEmpty || newPassword.isEmpty) {
      _showError('Please fill in all fields.');
      return;
    }

    if (otp != _generatedOtp) {
      _showError('Invalid OTP code.');
      return;
    }

    if (newPassword.length < 6) {
      _showError('Password must be at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);
    
    final email = _emailController.text.trim();
    final result = await _authService.resetPassword(email, newPassword);

    setState(() => _isLoading = false);

    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully!')),
      );
      Navigator.of(context).pop(); // Go back to settings
    } else {
      _showError(result ?? 'An error occurred.');
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.error));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_reset, size: 80, color: AppColors.primary),
                const SizedBox(height: 24),
                const Text(
                  'Securely update your password using OTP verification.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 32),
                
                CustomTextField(
                  hintText: 'Account Email',
                  prefixIcon: Icons.email_outlined,
                  controller: _emailController,

                ),
                const SizedBox(height: 24),
                
                if (!_otpSent) ...[
                  CustomButton(
                    text: 'Send OTP Code',
                    onPressed: _sendOtp,
                  ),
                ] else ...[
                  CustomTextField(
                    hintText: 'Enter 4-Digit OTP',
                    prefixIcon: Icons.message_outlined,

                    controller: _otpController,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    hintText: 'New Password',
                    prefixIcon: Icons.lock_outline,
                    controller: _newPasswordController,
                    isPassword: true,
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    text: 'Verify & Change Password',
                    onPressed: _verifyAndChangePassword,
                  ),
                ],
              ],
            ),
          ),
    );
  }
}
