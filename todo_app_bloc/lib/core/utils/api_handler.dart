import 'dart:async';
import 'package:flutter/material.dart';

class ApiHandler {
  static Widget buildLoadView<T>({
    required bool isLoading,
    required String? errorMessage,
    required Widget Function() onSuccess,
    VoidCallback? onRetry,
  }) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      );
    }

    return onSuccess();
  }

  static Future<void> executeAction<T>({
    required BuildContext context,
    required Future<T> Function() action,
    required Function(T data)? onSuccess,
    required Function(Object error)? onError,
  }) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _SmartLoadingDialog<T>(
          action: action,
          onSuccess: onSuccess,
          onError: onError,
        );
      },
    );
  }
}

class _SmartLoadingDialog<T> extends StatefulWidget {
  final Future<T> Function() action;
  final Function(T data)? onSuccess;
  final Function(Object error)? onError;

  const _SmartLoadingDialog({
    required this.action,
    this.onSuccess,
    this.onError,
  });

  @override
  State<_SmartLoadingDialog<T>> createState() => _SmartLoadingDialogState<T>();
}

class _SmartLoadingDialogState<T> extends State<_SmartLoadingDialog<T>> {
  int _state = 0;
  Object? _error;
  T? _data;

  @override
  void initState() {
    super.initState();
    _execute();
  }

  Future<void> _execute() async {
    try {
      final result = await widget.action();
      if (!mounted) return;
      setState(() {
        _state = 1;
        _data = result;
      });

      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onSuccess?.call(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = 2;
        _error = e;
      });

      await Future.delayed(const Duration(milliseconds: 1000));
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onError?.call(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: _buildContent(),
            ),
            const SizedBox(height: 16),
            Text(
              _getMessage(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_state) {
      case 0:
        return const SizedBox(
          height: 50,
          width: 50,
          child: CircularProgressIndicator(),
        );
      case 1:
        return const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 50,
          key: ValueKey('success'),
        );
      case 2:
        return const Icon(
          Icons.error,
          color: Colors.red,
          size: 50,
          key: ValueKey('error'),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  String _getMessage() {
    switch (_state) {
      case 0:
        return 'Procesando...';
      case 1:
        return '¡Éxito!';
      case 2:
        return 'Ocurrió un error';
      default:
        return '';
    }
  }
}
