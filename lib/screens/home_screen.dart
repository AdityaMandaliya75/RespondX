import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'report_incident_screen.dart';
import 'incident_list_screen.dart';
import 'admin_dashboard_screen.dart';
import 'search_filter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _slideController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnim = CurvedAnimation(parent: _slideController, curve: Curves.easeOut);
    _slideController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background glow
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (context, _) => Stack(children: [
              Positioned(top: -80, right: -60, child: _glow(AppTheme.accentBlue, 250 * _pulseAnim.value)),
              Positioned(bottom: 100, left: -80, child: _glow(AppTheme.accentPurple, 200 * _pulseAnim.value)),
            ]),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 40),
                  _buildHeader(),
                  const SizedBox(height: 12),
                  const Text('Report incidents instantly, track responses\nin real-time, and keep your community safe.',
                      style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.6)),
                  const SizedBox(height: 48),
                  const Text('SELECT YOUR ROLE',
                      style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                  _RoleCard(title: 'User', subtitle: 'Report & track incidents',
                      icon: Icons.person_rounded, gradient: AppTheme.cyanGradient, glowColor: AppTheme.accentCyan,
                      onTap: () => _navigate(context, const IncidentListScreen(isAdmin: false))),
                  const SizedBox(height: 14),
                  _RoleCard(title: 'Admin', subtitle: 'Manage & prioritize cases',
                      icon: Icons.admin_panel_settings_rounded, gradient: AppTheme.primaryGradient, glowColor: AppTheme.accentPurple,
                      onTap: () => _navigate(context, const AdminDashboardScreen())),
                  const SizedBox(height: 32),
                  const Text('QUICK ACTIONS',
                      style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _QuickBtn(icon: Icons.add_alert_rounded, label: 'New Report', color: AppTheme.criticalRed,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportIncidentScreen())))),
                    const SizedBox(width: 12),
                    Expanded(child: _QuickBtn(icon: Icons.search_rounded, label: 'Search', color: AppTheme.accentCyan,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchFilterScreen())))),
                  ]),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glow(Color c, double size) => Container(width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: [c.withValues(alpha: 0.15), c.withValues(alpha: 0.0)])));

  Widget _buildHeader() => Row(children: [
        Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppTheme.accentBlue.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 4))]),
            child: const Icon(Icons.emergency_rounded, color: Colors.white, size: 28)),
        const SizedBox(width: 14),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('RespondX', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.5)),
          Text('Smart Emergency Response', style: TextStyle(fontSize: 13, color: AppTheme.accentCyan, fontWeight: FontWeight.w500)),
        ]),
      ]);

  void _navigate(BuildContext ctx, Widget page) {
    Navigator.push(ctx, PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => page,
        transitionsBuilder: (context, animation, secondaryAnim, child) => FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350)));
  }
}

class _RoleCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color glowColor;
  final VoidCallback onTap;
  const _RoleCard({required this.title, required this.subtitle, required this.icon, required this.gradient, required this.glowColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.cardDark, borderRadius: BorderRadius.circular(20),
            border: Border.all(color: glowColor.withValues(alpha: 0.15)),
            boxShadow: [BoxShadow(color: glowColor.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 8))]),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: glowColor.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Icon(icon, color: Colors.white, size: 28)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            Text(subtitle, style: TextStyle(fontSize: 13, color: glowColor, fontWeight: FontWeight.w500)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textMuted, size: 18),
        ])));
  }
}

class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Column(children: [
          Icon(icon, color: color, size: 26), const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w600)),
        ])));
  }
}
