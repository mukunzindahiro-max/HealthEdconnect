import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import 'email_verification_screen.dart';
import 'home_screen.dart';

enum UserType { patient, provider }

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  UserType _selectedUserType = UserType.patient;
  String? _selectedSpecialization;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  bool _submitted = false;

  final List<String> _specializations = [
    'General Practitioner',
    'Cardiologist',
    'Dermatologist',
    'Pediatrician',
    'Neurologist',
    'Psychiatrist',
    'Orthopedic Surgeon',
    'Gynecologist',
    'Oncologist',
    'Ophthalmologist',
    'ENT Specialist',
    'Dentist',
    'Pharmacist',
    'Nurse',
    'Physiotherapist',
    'Nutritionist',
    'Radiologist',
    'Urologist',
    'Pulmonologist',
    'Endocrinologist',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String value) {
    if (value.isEmpty) return 'Full name is required';
    if (value.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String value) {
    if (value.isEmpty) return 'Email is required';
    if (!value.contains('@') || !value.contains('.')) {
      return 'Enter a valid email (must contain @ and .)';
    }
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Must be at least 6 characters';
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Must contain a capital letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Must contain a number';
    }
    return null;
  }

  String? _validateConfirmPassword(String value) {
    if (value.isEmpty) return 'Please confirm your password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _handleSignUp() async {
    setState(() => _submitted = true);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    final nameErr = _validateName(name);
    final emailErr = _validateEmail(email);
    final passErr = _validatePassword(password);
    final confirmErr = _validateConfirmPassword(confirmPassword);

    setState(() {
      _nameError = nameErr;
      _emailError = emailErr;
      _passwordError = passErr;
      _confirmPasswordError = confirmErr;
    });

    if (nameErr != null || emailErr != null || passErr != null || confirmErr != null) {
      return;
    }

    if (_selectedUserType == UserType.provider && _selectedSpecialization == null) {
      _showError('Please select a specialization');
      return;
    }

    setState(() => _isLoading = true);

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.signUp(
      name: name,
      email: email,
      password: password,
      role: _selectedUserType == UserType.patient ? 'patient' : 'provider',
      specialization: _selectedSpecialization,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const EmailVerificationScreen()),
        (_) => false,
      );
    } else {
      _showError(result['message'] ?? 'Sign up failed');
    }
  }

  Future<void> _handleGoogleSignUp() async {
    setState(() => _isGoogleLoading = true);

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.signInWithGoogle();

    if (!mounted) return;
    setState(() => _isGoogleLoading = false);

    if (result['success'] == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else if (result['message'] != null && result['message'] != 'Google sign-in cancelled') {
      _showError(result['message']);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxFormWidth = constraints.maxWidth > 600 ? 480.0 : double.infinity;
            return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
          child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxFormWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back_ios, color: Color(0xFF4A55A2), size: 22),
              ),
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  'Create Account',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 28),
              _buildTextField(
                controller: _nameController,
                hint: 'Full Name',
                inputType: TextInputType.name,
                errorText: _nameError,
                onChanged: (v) {
                  if (_submitted) setState(() => _nameError = _validateName(v.trim()));
                },
              ),
              const SizedBox(height: 18),
              _buildTextField(
                controller: _emailController,
                hint: 'Enter E-mail',
                inputType: TextInputType.emailAddress,
                errorText: _emailError,
                onChanged: (v) {
                  if (_submitted) setState(() => _emailError = _validateEmail(v.trim()));
                },
              ),
              const SizedBox(height: 18),
              _buildTextField(
                controller: _passwordController,
                hint: 'Enter password',
                obscure: _obscurePassword,
                errorText: _passwordError,
                onChanged: (v) {
                  if (_submitted) {
                    setState(() {
                      _passwordError = _validatePassword(v);
                      if (_confirmPasswordController.text.isNotEmpty) {
                        _confirmPasswordError = _validateConfirmPassword(_confirmPasswordController.text);
                      }
                    });
                  }
                },
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey.shade400,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 18),
              _buildTextField(
                controller: _confirmPasswordController,
                hint: 'Confirm password',
                obscure: _obscureConfirm,
                errorText: _confirmPasswordError,
                onChanged: (v) {
                  if (_submitted) setState(() => _confirmPasswordError = _validateConfirmPassword(v));
                },
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey.shade400,
                  ),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sign up as:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildRoleOption(
                      label: 'Patient',
                      icon: Icons.person,
                      selected: _selectedUserType == UserType.patient,
                      onTap: () => setState(() {
                        _selectedUserType = UserType.patient;
                        _selectedSpecialization = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildRoleOption(
                      label: 'Care Provider',
                      icon: Icons.medical_services,
                      selected: _selectedUserType == UserType.provider,
                      onTap: () => setState(() => _selectedUserType = UserType.provider),
                    ),
                  ),
                ],
              ),
              if (_selectedUserType == UserType.provider) ...[
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSpecialization,
                  decoration: InputDecoration(
                    hintText: 'Select Specialization',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF4A55A2), width: 2),
                    ),
                  ),
                  items: _specializations.map((spec) {
                    return DropdownMenuItem(value: spec, child: Text(spec, style: const TextStyle(fontSize: 15)));
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedSpecialization = value),
                ),
              ],
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A55A2),
                    disabledBackgroundColor: const Color(0xFF4A55A2).withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Sign Up',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                ),
              ),
              if (_selectedUserType == UserType.patient) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Or', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: _isGoogleLoading ? null : _handleGoogleSignUp,
                    icon: _isGoogleLoading
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Image.network(
                            'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                            width: 22, height: 22,
                            errorBuilder: (_, _, _) => const Icon(Icons.g_mobiledata, size: 28),
                          ),
                    label: const Text(
                      'Sign up with Google',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'Log In',
                      style: TextStyle(color: Color(0xFF4A55A2), fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
          ),
          ),
        );
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType inputType = TextInputType.text,
    bool obscure = false,
    Widget? suffixIcon,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: inputType,
      obscureText: obscure,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
        suffixIcon: suffixIcon,
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF4A55A2), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }

  Widget _buildRoleOption({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4A55A2) : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4A55A2), width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: selected ? Colors.white : const Color(0xFF4A55A2)),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF4A55A2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
