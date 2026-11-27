import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../widgets/login_form.dart';
import '../viewmodels/login_view_model.dart';
import 'main_navigation_screen.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(loginViewModelProvider);

    ref.listen(loginViewModelProvider.select((vm) => vm.status), (
      previous,
      next,
    ) {
      if (next == LoginStatus.success) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => MainNavigationScreen(
              buyerTg: viewModel.user!.tgId,
            ),
          ),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'OnlineAgent',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Войдите в аккаунт вашего магазина',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  LoginForm(
                    isLoading: viewModel.isLoading,
                    errorMessage: viewModel.errorMessage,
                    onSubmit: (login, password) async {
                      await ref
                          .read(loginViewModelProvider)
                          .login(login: login, password: password);
                    },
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