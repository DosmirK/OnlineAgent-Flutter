import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import 'login_screen.dart';
import 'main_navigation_screen.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  late Future<int?> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = _checkSession();
  }

  Future<int?> _checkSession() async {
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await ref
          .read(apiClientProvider)
          .dio
          .get('/auth/session');

      final data = Map<String, dynamic>.from(response.data as Map);
      final buyerTg = (data['tg_id'] as num).toInt();

      return buyerTg;
    } on DioException catch (error) {
      final code = error.response?.statusCode;

      if (code == 401 || code == 403) {
        await storage.deleteToken();
        return null;
      }

      rethrow;
    } on FormatException {
      rethrow;
    } on TypeError {
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int?>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Не удалось проверить авторизацию. '
                      'Проверьте подключение к интернету.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _sessionFuture = _checkSession();
                        });
                      },
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final buyerTg = snapshot.data;

        if (buyerTg != null) {
          return MainNavigationScreen(buyerTg: buyerTg);
        }

        return const LoginScreen();
      },
    );
  }
}