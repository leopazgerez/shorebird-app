import 'dart:async'; // Necesario para Completer

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/core/navigation/navigation_service.dart';
import 'package:todo_app_bloc/core/utils/api_handler.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';

class TodoDetailScreen extends StatefulWidget {
  final Todo? todo; // If null, creating new task

  const TodoDetailScreen({super.key, this.todo});

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  bool _canPop = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.todo?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    return _titleController.text != (widget.todo?.title ?? '') ||
        _descriptionController.text != (widget.todo?.description ?? '');
  }

  void _saveTodo() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }

    // Usamos el ApiHandler para gestionar la visualización (Loading -> Success/Error)
    ApiHandler.executeAction(
      context: context,
      action: () {
        // Creamos un Completer para enlazar el evento del Bloc con el futuro que espera el dialogo
        final completer = Completer<void>();
        
        if (widget.todo == null) {
          context.read<TodoBloc>().add(AddTodo(title, description, completer: completer));
        } else {
          context.read<TodoBloc>().add(
            UpdateTodo(
              widget.todo!.copyWith(title: title, description: description),
              completer: completer,
            ),
          );
        }
        
        return completer.future;
      },
      onSuccess: (_) {
        // Al terminar exitosamente, permitimos salir y volvemos
        setState(() {
          _canPop = true;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NavigationService.instance.goBack(result: true);
        });
      },
      onError: (error) {
        // Podemos mostrar un snackbar extra o simplemente dejar que el dialog muestre el error
        // El ApiHandler ya muestra visualmente que falló.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $error')),
        );
      },
    );
  }

  Future<void> _handleBack() async {
    if (_hasChanges) {
      final shouldPop = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('¿Descartar cambios?'),
              content: const Text(
                'Tienes cambios sin guardar. ¿Estás seguro de que quieres salir?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Salir'),
                ),
              ],
            ),
      );

      if (shouldPop == true) {
        setState(() {
          _canPop = true;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NavigationService.instance.goBack();
        });
      }
    } else {
      setState(() {
        _canPop = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        NavigationService.instance.goBack();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _canPop,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
          title: TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: 'Nueva tarea',
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.white70),
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            cursorColor: Colors.white,
          ),
          actions: [
            IconButton(onPressed: _saveTodo, icon: const Icon(Icons.check)),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _descriptionController,
            maxLines: null,
            expands: true,
            decoration: const InputDecoration(
              hintText: 'Escribe aquí...',
              border: InputBorder.none,
            ),
            style: const TextStyle(fontSize: 16),
            textAlignVertical: TextAlignVertical.top,
          ),
        ),
      ),
    );
  }
}