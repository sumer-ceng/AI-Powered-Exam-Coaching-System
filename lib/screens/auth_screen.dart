import 'package:flutter/material.dart';
import 'home_shell.dart';
import '../features/parent_panel/presentation/screens/parent_main_shell.dart';
import '../features/parent_panel/presentation/screens/parent_auth_screen.dart';
import '../features/teacher_panel/presentation/screens/teacher_main_shell.dart';
import '../features/teacher_panel/presentation/screens/super_admin_main_shell.dart';
import '../features/teacher_panel/presentation/screens/teacher_auth_screen.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  bool _loginObscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loginFormKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.login(
        _loginEmailController.text.trim(),
        _loginPasswordController.text,
        asParent: false,
      );
      
      if (!mounted) return;
      setState(() => _isLoading = false);
      
      if (auth.loggedIn) {
        Provider.of<AppStateProvider>(context, listen: false).login();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Giriş başarılı!'),
              ],
            ),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
        );
        if (auth.isSuperAdmin) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const SuperAdminMainShell()),
          );
        } else if (auth.isParent) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ParentMainShell()),
          );
        } else if (auth.isTeacher) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const TeacherMainShell()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeShell()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(auth.error ?? 'Giriş başarısız')),
              ],
            ),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.darkGradient,
        ),
        child: Stack(
          children: [
            // Decorative elements
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.accentPurple.withOpacity(0.3),
                      AppTheme.accentPurple.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.accentBlue.withOpacity(0.2),
                      AppTheme.accentBlue.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Main content
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
                  child: Column(
                    children: [
                      const SizedBox(height: AppTheme.spacingLg),
                      _buildHeader(),
                      const SizedBox(height: AppTheme.spacingLg),
                      _buildPortalSelector(context, 'student'),
                      const SizedBox(height: AppTheme.spacingLg),
                      _buildLoginForm(),
                      const SizedBox(height: AppTheme.spacingLg),
                    ],
                  ),
                ),
              ),
            ),
            // Loading overlay
            if (_isLoading)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusLg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentPurple),
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                        Text(
                          'Lütfen bekleyin...',
                          style: TextStyle(
                            color: AppTheme.textOnDark,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
          ),
          child: const Icon(
            Icons.school_rounded,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppTheme.spacingMd),
        Text(
          'CoMentor',
          style: AppTheme.heading1.copyWith(
            color: AppTheme.textOnDark,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppTheme.spacingXs),
        Text(
          'Yapay zeka destekli sınav koçun',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.textOnDarkMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildPortalSelector(BuildContext context, String currentPortal) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusXl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: _PortalChip(
              label: 'Öğrenci',
              icon: Icons.person_rounded,
              isActive: currentPortal == 'student',
              onTap: () {
                // Already on Student portal
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _PortalChip(
              label: 'Veli',
              icon: Icons.family_restroom_rounded,
              isActive: currentPortal == 'parent',
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const ParentAuthScreen()),
                );
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _PortalChip(
              label: 'Öğretmen',
              icon: Icons.school_rounded,
              isActive: currentPortal == 'teacher',
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const TeacherAuthScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Welcome card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusXl),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: AppTheme.greenGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    boxShadow: AppTheme.glowShadow(AppTheme.accentGreen),
                  ),
                  child: const Icon(
                    Icons.login_rounded,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                Text(
                  'Hoş Geldiniz!',
                  style: AppTheme.heading2.copyWith(color: AppTheme.textOnDark),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Text(
                  'Öğrenci hesabınızla giriş yapın',
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.textOnDarkMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          // Form fields
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusXl),
            child: Column(
              children: [
                _buildTextField(
                  controller: _loginEmailController,
                  label: 'E-posta',
                  hint: 'ogrenci@gmail.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'E-posta adresi gerekli';
                    }
                    if (!value.contains('@')) {
                      return 'Geçerli bir e-posta adresi girin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppTheme.spacingMd),
                _buildTextField(
                  controller: _loginPasswordController,
                  label: 'Şifre',
                  hint: 'ogrenci1234',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  obscureText: _loginObscurePassword,
                  onToggleObscure: () {
                    setState(() => _loginObscurePassword = !_loginObscurePassword);
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Şifre gerekli';
                    }
                    if (value.length < 6) {
                      return 'Şifre en az 6 karakter olmalı';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),
          // Login button
          _buildGradientButton(
            text: 'Giriş Yap',
            gradient: AppTheme.greenGradient,
            onPressed: _login,
            icon: Icons.arrow_forward_rounded,
          ),

        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isPassword && obscureText,
      validator: validator,
      style: AppTheme.bodyMedium.copyWith(color: AppTheme.textOnDark),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: AppTheme.bodySmall.copyWith(color: AppTheme.textOnDarkMuted),
        hintStyle: AppTheme.bodySmall.copyWith(color: AppTheme.textOnDarkMuted.withOpacity(0.5)),
        prefixIcon: Icon(icon, color: AppTheme.accentPurple, size: 22),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: AppTheme.textOnDarkMuted,
                  size: 22,
                ),
                onPressed: onToggleObscure,
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.accentPurple, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.error, width: 2),
        ),
        errorStyle: AppTheme.caption.copyWith(color: AppTheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: AppTheme.spacingMd,
        ),
      ),
    );
  }

  Widget _buildGradientButton({
    required String text,
    required LinearGradient gradient,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.glowShadow(gradient.colors.first),
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: AppTheme.bodyLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: AppTheme.spacingSm),
              Icon(icon, color: Colors.white, size: 22),
            ],
          ],
        ),
      ),
    );
  }
}

class _PortalChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _PortalChip({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive 
              ? const Color(0xFF6366F1).withOpacity(0.9)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : AppTheme.textOnDarkMuted,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : AppTheme.textOnDarkMuted,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
