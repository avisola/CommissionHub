import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../../services/app_data_service.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../main_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  final AppDataService dataService;
  final UserRole role;
  final String? phone;
  final bool isSignUp;
  final Uint8List? idFrontBytes;
  final Uint8List? idBackBytes;

  const PhoneAuthScreen({
    super.key,
    required this.dataService,
    required this.role,
    this.phone,
    this.isSignUp = false,
    this.idFrontBytes,
    this.idBackBytes,
  });

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  bool _codeSent = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.phone ?? '';
    _codeSent = widget.phone != null;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String? _validatedPhone() {
    final phone = _phoneController.text.replaceAll(RegExp(r'[\s()-]'), '');
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      return null;
    }
    return phone;
  }

  Future<void> _sendCode() async {
    final phone = _validatedPhone();
    if (phone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid phone number with country code, e.g. +639171234567.')),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await widget.dataService.requestPhoneSignInCode(phone);
      if (!mounted) return;
      setState(() => _codeSent = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('A sign-in code was sent to $phone.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send SMS code: $error'), backgroundColor: Colors.red.shade700),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _resendCode() async {
    final phone = _validatedPhone();
    if (phone == null) return;
    setState(() => _isSubmitting = true);
    try {
      await widget.dataService.resendPhoneCode(phone);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('A new code was sent to $phone.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not resend SMS code: $error'), backgroundColor: Colors.red.shade700),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _verifyCode() async {
    final phone = _validatedPhone();
    final code = _codeController.text.trim();
    if (phone == null || !RegExp(r'^\d{6}$').hasMatch(code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the six-digit SMS code sent to your phone.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.dataService.verifyPhoneCode(phone: phone, token: code);
      widget.dataService.setRole(widget.role);

      if (widget.isSignUp) {
        try {
          final identity = await SupabaseService().uploadIdentityDocuments(
            frontBytes: widget.idFrontBytes,
            backBytes: widget.idBackBytes,
          );
          await widget.dataService.savePrivateIdentityDocuments(identity);
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Account created, but ID upload failed: $error')),
            );
          }
        }
      }

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => MainScreen(dataService: widget.dataService),
          ),
          (_) => false,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Code verification failed: $error'), backgroundColor: Colors.red.shade700),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = _validatedPhone();
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: Text(widget.isSignUp ? 'Verify your phone' : 'Sign in with SMS')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppTheme.borderSubtle),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.08),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTheme.blueLight,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.sms_outlined, color: AppTheme.primaryBlue, size: 30),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    widget.isSignUp ? 'Verify your number' : 'Welcome back',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    _codeSent
                        ? 'Enter the code sent to ${widget.phone ?? phone ?? 'your phone'}.'
                        : 'We will text a secure one-time code to your phone.',
                    style: const TextStyle(color: AppTheme.textMedium, height: 1.4),
                  ),
                  const SizedBox(height: 22),
                  if (!_codeSent) ...[
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        hintText: '+639171234567',
                        prefixIcon: Icon(Icons.phone_android_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PrimaryAuthButton(
                      label: 'Send SMS code',
                      isLoading: _isSubmitting,
                      onPressed: _sendCode,
                    ),
                  ] else ...[
                    TextField(
                      controller: _phoneController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone_android_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: 'SMS verification code',
                        prefixIcon: Icon(Icons.password_outlined),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _PrimaryAuthButton(
                      label: 'Verify and continue',
                      isLoading: _isSubmitting,
                      onPressed: _verifyCode,
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: _isSubmitting ? null : _resendCode,
                        child: const Text('Resend code'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    'Standard message rates may apply. Your phone number is used for authentication.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: AppTheme.textLight),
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

class _PrimaryAuthButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const _PrimaryAuthButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}
