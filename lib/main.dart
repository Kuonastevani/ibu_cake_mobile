import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'models/user_model.dart';
import 'providers/app_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/kasir/kasir_shell_screen.dart';
import 'screens/owner/owner_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const RumahIbuCakeApp());
}

class RumahIbuCakeApp extends StatelessWidget {
  const RumahIbuCakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'Rumah Ibu Cake',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _SessionGateScreen(),
      ),
    );
  }
}

class _SessionGateScreen extends StatefulWidget {
  const _SessionGateScreen();

  @override
  State<_SessionGateScreen> createState() => _SessionGateScreenState();
}

class _SessionGateScreenState extends State<_SessionGateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSavedLogin());
  }

  Future<void> _checkSavedLogin() async {
    final provider = context.read<AppProvider>();
    final restored = await provider.restoreSession();
    if (!mounted) return;

    if (restored && provider.currentUser != null) {
      final isOwner = provider.currentUser!.role == UserRole.owner;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              isOwner ? const OwnerShellScreen() : const KasirShellScreen(),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Memuat Rumah Ibu Cake...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}