import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../guest_language.dart';

import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _accountType = AppUser.caregiverType;

  bool _obscurePassword = true;

  static const Color _primaryColor = Color(0xFF0F766E);
  static const Color _backgroundColor = Color(0xFFF6F8F5);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();

    if (auth.isLoading) {
      return;
    }

    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      accountType: _accountType,
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      debugPrint(auth.error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).authUi08)),
      );
    }

    // Successful registration is handled by the
    // authentication state listener in main.dart.
  }

  Widget _roleOption({
    required String value,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = _accountType == value;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFDCEFE9) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? _primaryColor : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: value,
        activeColor: _primaryColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        secondary: Icon(icon, color: _primaryColor, size: 28),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(description),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).authUi09),
        backgroundColor: _backgroundColor,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GuestLanguageSelector(enabled: !auth.isLoading),
                    const SizedBox(height: 16),
                    const Icon(
                      Icons.medication_liquid,
                      size: 65,
                      color: _primaryColor,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      AppLocalizations.of(context).authUi10,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF12302F),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      AppLocalizations.of(context).authUi11,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 30),

                    // Full name
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).authUi12,
                        prefixIcon: const Icon(Icons.person_outline),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? AppLocalizations.of(context).authUi13
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Email address
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).authUi01,
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(value.trim())) {
                          return AppLocalizations.of(context).authUi14;
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).authUi03,
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.length < 6
                          ? AppLocalizations.of(context).authUi15
                          : null,
                    ),

                    const SizedBox(height: 16),

                    // Confirm password
                    TextFormField(
                      controller: _confirmController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).authUi16,
                        prefixIcon: const Icon(Icons.lock_reset),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) => value != _passwordController.text
                          ? AppLocalizations.of(context).authUi17
                          : null,
                    ),

                    const SizedBox(height: 24),

                    // Account role selection
                    Text(
                      AppLocalizations.of(context).authUi18,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      AppLocalizations.of(context).authUi19,
                      style: const TextStyle(color: Colors.black54),
                    ),

                    const SizedBox(height: 12),

                    RadioGroup<String>(
                      groupValue: _accountType,
                      onChanged: (value) {
                        if (value != null && !auth.isLoading) {
                          setState(() {
                            _accountType = value;
                          });
                        }
                      },
                      child: Column(
                        children: [
                          _roleOption(
                            value: AppUser.caregiverType,
                            title: AppLocalizations.of(context).authUi20,
                            description: AppLocalizations.of(context).authUi23,
                            icon: Icons.shield_outlined,
                          ),

                          _roleOption(
                            value: AppUser.familyType,
                            title: AppLocalizations.of(context).authUi21,
                            description: AppLocalizations.of(context).authUi24,
                            icon: Icons.people_outline,
                          ),

                          _roleOption(
                            value: AppUser.seniorType,
                            title: AppLocalizations.of(context).authUi22,
                            description: AppLocalizations.of(context).authUi25,
                            icon: Icons.person_outline,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: auth.isLoading ? null : _register,
                        child: auth.isLoading
                            ? const CircularProgressIndicator()
                            : Text(AppLocalizations.of(context).authUi09),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      AppLocalizations.of(context).authUi26,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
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
