import 'package:flutter/material.dart';
import 'home_shell.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  bool _loginObscurePassword = true;

  final _registerNameController = TextEditingController();
  final _registerSurnameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();
  final _registerFormKey = GlobalKey<FormState>();
  bool _registerObscurePassword = true;
  bool _registerObscureConfirmPassword = true;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2, 
      vsync: this,
      animationDuration: const Duration(milliseconds: 300),
    );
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
    _tabController.dispose();
    _animationController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerSurnameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loginFormKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.login(_loginEmailController.text.trim(), _loginPasswordController.text);
      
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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeShell()),
        );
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

  Future<void> _register() async {
    if (_registerFormKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.register(
        _registerNameController.text.trim(),
        _registerEmailController.text.trim(),
        _registerPasswordController.text,
        surname: _registerSurnameController.text.trim(),
      );
      
      if (!mounted) return;
      setState(() => _isLoading = false);
      
      if (auth.loggedIn) {
        Provider.of<AppStateProvider>(context, listen: false).login();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.celebration_rounded, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Kayıt başarılı! Hoş geldin!'),
              ],
            ),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeShell()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(auth.error ?? 'Kayıt başarısız')),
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
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.spacingLg),
                    // Logo and title
                    _buildHeader(),
                    const SizedBox(height: AppTheme.spacingLg),
                    // Modern tab bar
                    _buildTabBar(),
              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildLoginTab(),
                    _buildRegisterTab(),
                  ],
                ),
              ),
            ],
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

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
      decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusXl),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: AppTheme.glowShadow(AppTheme.accentPurple),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textOnDarkMuted,
        labelStyle: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTheme.bodyLarge,
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(text: 'Giriş Yap'),
          Tab(text: 'Kayıt Ol'),
        ],
      ),
    );
  }

  Widget _buildLoginTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppTheme.spacingMd),
            // Welcome card
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusXl),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: AppTheme.greenGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      boxShadow: AppTheme.glowShadow(AppTheme.accentGreen),
                    ),
                    child: const Icon(
                      Icons.login_rounded,
                      size: 32,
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
                    'Hesabınıza giriş yaparak devam edin',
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
                    hint: 'E-posta adresinizi girin',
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
                    hint: 'Şifrenizi girin',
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
            const SizedBox(height: AppTheme.spacingMd),
            // Forgot password
            Center(
              child: TextButton(
                onPressed: () {
                  // TODO: Implement forgot password
                },
                child: Text(
                  'Şifremi Unuttum',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.accentPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Form(
        key: _registerFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppTheme.spacingMd),
            // Welcome card
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              decoration: AppTheme.glassDecoration(borderRadius: AppTheme.radiusXl),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: AppTheme.blueGradient,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      boxShadow: AppTheme.glowShadow(AppTheme.accentBlue),
                    ),
                    child: const Icon(
                      Icons.person_add_rounded,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  Text(
                    'Hesap Oluştur',
                    style: AppTheme.heading2.copyWith(color: AppTheme.textOnDark),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Text(
                    'Başarı yolculuğuna başlamak için kayıt ol',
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
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                    controller: _registerNameController,
                          label: 'Ad',
                          hint: 'Adınız',
                          icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ad gerekli';
                      }
                      if (value.length < 2) {
                              return 'En az 2 karakter';
                      }
                      return null;
                    },
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(
                        child: _buildTextField(
                    controller: _registerSurnameController,
                          label: 'Soyad',
                          hint: 'Soyadınız',
                          icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Soyad gerekli';
                      }
                      if (value.length < 2) {
                              return 'En az 2 karakter';
                      }
                      return null;
                    },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildTextField(
                    controller: _registerEmailController,
                    label: 'E-posta',
                    hint: 'E-posta adresinizi girin',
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
                    controller: _registerPasswordController,
                    label: 'Şifre',
                    hint: 'Şifrenizi girin',
                    icon: Icons.lock_outline,
                    isPassword: true,
                    obscureText: _registerObscurePassword,
                    onToggleObscure: () {
                      setState(() => _registerObscurePassword = !_registerObscurePassword);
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
                  const SizedBox(height: AppTheme.spacingMd),
                  _buildTextField(
                    controller: _registerConfirmPasswordController,
                    label: 'Şifre Tekrarı',
                    hint: 'Şifrenizi tekrar girin',
                    icon: Icons.lock_outline,
                    isPassword: true,
                    obscureText: _registerObscureConfirmPassword,
                    onToggleObscure: () {
                      setState(() => _registerObscureConfirmPassword = !_registerObscureConfirmPassword);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Şifre tekrarı gerekli';
                      }
                      if (value != _registerPasswordController.text) {
                        return 'Şifreler eşleşmiyor';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            // Register button
            _buildGradientButton(
              text: 'Kayıt Ol',
              gradient: AppTheme.blueGradient,
              onPressed: _register,
              icon: Icons.arrow_forward_rounded,
            ),
            const SizedBox(height: AppTheme.spacingMd),
            // Terms text
            Center(
              child: Text(
                'Kayıt olarak kullanım şartlarını kabul etmiş olursunuz',
                style: AppTheme.caption.copyWith(color: AppTheme.textOnDarkMuted),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppTheme.spacingLg),
          ],
        ),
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
