import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/custom_text_field.dart';
import '../customer/customer_home_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _adminPasscodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();

  String _role = 'customer'; // 'customer', 'dealer', or 'admin'
  bool _isLoading = false;
  bool _obscurePassword = true;

  static const String _expectedAdminPasscode = 'ADMIN2026';

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_role == 'admin') {
      if (_adminPasscodeController.text.trim() != _expectedAdminPasscode) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(
              'Invalid Admin Passcode! Admin accounts are restricted to authorized personnel only.',
            ),
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final user = await _auth.registerUser(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        role: _role,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (user != null) {
        if (user.role == 'admin' || user.role == 'dealer') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text(
              'Registration failed: ${e.toString().replaceAll(RegExp(r'\[.*?\]'), '').trim()}',
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _adminPasscodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Join DealConnect',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Select your account type to get started',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Account Type Selection
                      const Text(
                        'Select Account Role:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              avatar: Icon(
                                Icons.person_search_outlined,
                                size: 18,
                                color: _role == 'customer'
                                    ? theme.colorScheme.primary
                                    : const Color(0xFF64748B),
                              ),
                              label: const Text('Customer'),
                              selected: _role == 'customer',
                              onSelected: (val) {
                                if (val) setState(() => _role = 'customer');
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              avatar: Icon(
                                Icons.storefront_outlined,
                                size: 18,
                                color: _role == 'dealer'
                                    ? theme.colorScheme.primary
                                    : const Color(0xFF64748B),
                              ),
                              label: const Text('Dealer'),
                              selected: _role == 'dealer',
                              onSelected: (val) {
                                if (val) setState(() => _role = 'dealer');
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              avatar: Icon(
                                Icons.security_rounded,
                                size: 18,
                                color: _role == 'admin'
                                    ? Colors.amber.shade900
                                    : const Color(0xFF64748B),
                              ),
                              label: const Text('Admin'),
                              selected: _role == 'admin',
                              onSelected: (val) {
                                if (val) setState(() => _role = 'admin');
                              },
                            ),
                          ),
                        ],
                      ),

                      // Admin Passcode prompt if Admin chosen
                      if (_role == 'admin') ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings_rounded,
                                    size: 18,
                                    color: Color(0xFFB45309),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Admin Security Verification',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Color(0xFF92400E),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Admin privileges are restricted. Enter the master key (ADMIN2026) or request your administrator to add you.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF78350F),
                                ),
                              ),
                              const SizedBox(height: 8),
                              CustomTextField(
                                controller: _adminPasscodeController,
                                label: 'Admin Security Passcode',
                                hintText: 'Enter ADMIN2026',
                                prefixIcon: Icons.key_rounded,
                                isPassword: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Form Inputs
                      CustomTextField(
                        controller: _nameController,
                        label: 'Full Name',
                        hintText: 'e.g. Rahul Sharma',
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        hintText: 'rahul@example.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        hintText: '+91 9876543210',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hintText: 'Minimum 6 characters',
                        prefixIcon: Icons.lock_outline,
                        isPassword: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: const Color(0xFF64748B),
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _register,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  'Create ${_role.toUpperCase()} Account',
                                  style: const TextStyle(fontSize: 15),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Already have an account? Sign In'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
