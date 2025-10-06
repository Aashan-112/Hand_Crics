import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../providers/user_provider.dart';
import '../widgets/animated_background.dart';
import '../config/theme.dart';
import 'package:provider/provider.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _submitting = false;
  final _api = ApiService();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final res = await _api.createUser(
        username: _usernameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      final userId = res['_id'] as String;
      final provider = context.read<UserProvider>();
      await provider.save(id: userId, name: res['username'], mail: res['email']);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated background
          const AnimatedBackground(),
          
          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Back button
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.1),
                              padding: const EdgeInsets.all(12),
                            ),
                          ),
                        )
                          .animate()
                          .fadeIn(duration: const Duration(milliseconds: 300))
                          .slideX(begin: -0.3, duration: const Duration(milliseconds: 400)),
                        
                        const SizedBox(height: 24),
                        
                        // Title section
                        Column(
                          children: [
                            // Profile emoji with animation
                            const Text(
                              '🙋‍♂️',
                              style: TextStyle(fontSize: 80),
                            )
                              .animate(onPlay: (controller) => controller.repeat())
                              .scale(
                                begin: const Offset(1.0, 1.0),
                                end: const Offset(1.2, 1.2),
                                duration: const Duration(seconds: 1),
                              )
                              .then()
                              .scale(
                                begin: const Offset(1.2, 1.2),
                                end: const Offset(1.0, 1.0),
                                duration: const Duration(seconds: 1),
                              ),
                            
                            const SizedBox(height: 24),
                            
                            // Title
                            ShaderMask(
                              shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                              child: const Text(
                                'Create Your Profile',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                              .animate()
                              .fadeIn(delay: const Duration(milliseconds: 300))
                              .slideY(begin: 0.3, duration: const Duration(milliseconds: 600)),
                            
                            const SizedBox(height: 8),
                            
                            const Text(
                              'Set up your gaming profile to get started',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            )
                              .animate()
                              .fadeIn(delay: const Duration(milliseconds: 500))
                              .slideY(begin: 0.3, duration: const Duration(milliseconds: 600)),
                          ],
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Profile form card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.1),
                                Colors.white.withOpacity(0.05),
                              ],
                            ),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Username field
                              TextFormField(
                                controller: _usernameCtrl,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Username',
                                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
                                  prefixIcon: Icon(Icons.person_outlined, color: Colors.white.withOpacity(0.8)),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.05),
                                  helperText: 'This will be your display name in games',
                                  helperStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                                ),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a username' : null,
                              )
                                .animate()
                                .fadeIn(delay: const Duration(milliseconds: 700))
                                .slideX(begin: -0.3, duration: const Duration(milliseconds: 600)),
                              
                              const SizedBox(height: 20),
                              
                              // Email field
                              TextFormField(
                                controller: _emailCtrl,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
                                  prefixIcon: Icon(Icons.email_outlined, color: Colors.white.withOpacity(0.8)),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: Colors.red, width: 2),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.05),
                                  helperText: 'We\'ll use this to save your progress',
                                  helperStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) => (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,
                              )
                                .animate()
                                .fadeIn(delay: const Duration(milliseconds: 800))
                                .slideX(begin: 0.3, duration: const Duration(milliseconds: 600)),
                              
                              const SizedBox(height: 32),
                              
                              // Create Profile button
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: _submitting ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryBlue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 8,
                                    shadowColor: AppTheme.primaryBlue.withOpacity(0.4),
                                  ),
                                  child: _submitting
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.sports_cricket, size: 24),
                                            const SizedBox(width: 8),
                                            const Text(
                                              'Create Profile',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              )
                                .animate()
                                .fadeIn(delay: const Duration(milliseconds: 900))
                                .scale(
                                  begin: const Offset(0.9, 0.9),
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.bounceOut,
                                ),
                            ],
                          ),
                        )
                          .animate()
                          .fadeIn(delay: const Duration(milliseconds: 600))
                          .scale(
                            begin: const Offset(0.9, 0.9),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOut,
                          ),
                        
                        const SizedBox(height: 32),
                        
                        // Fun facts section
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: AppTheme.sunshineYellow.withOpacity(0.1),
                            border: Border.all(
                              color: AppTheme.sunshineYellow.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text('🏆', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Join thousands of players worldwide in the ultimate hand cricket experience!',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.sunshineYellow[200],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                          .animate()
                          .fadeIn(delay: const Duration(milliseconds: 1000))
                          .slideY(begin: 0.3, duration: const Duration(milliseconds: 400)),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
