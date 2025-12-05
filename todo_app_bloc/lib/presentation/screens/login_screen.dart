import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/core/utils/api_handler.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController usernameController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ApiHandler.executeAction(
                  context: context,
                  action: () {
                    final completer = Completer<void>();
                    context.read<AuthBloc>().add(
                          AuthLoginRequested(
                            usernameController.text,
                            passwordController.text,
                            completer: completer,
                          ),
                        );
                    return completer.future;
                  },
                  onSuccess: (_) {
                    // El redirect del GoRouter en NavigationService se encargará de movernos
                    // al Home al cambiar el estado a authenticated.
                    // No necesitamos navegación explícita aquí necesariamente, 
                    // pero si quisiéramos forzarla o mostrar mensaje:
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Bienvenido!')),
                    );
                  },
                  onError: (error) {
                    // El dialog ya muestra error visualmente.
                  },
                );
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}