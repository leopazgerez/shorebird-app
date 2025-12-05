# Detalles de Implementación de Todo App Bloc

Este documento describe la arquitectura y las decisiones de diseño tomadas para la construcción de la aplicación `todo_app_bloc`.

## Propósito

La aplicación es un gestor de tareas simple diseñado para demostrar la implementación del patrón BLoC en Flutter siguiendo los principios de Clean Architecture.

## Arquitectura

La aplicación se estructura en tres capas bien definidas:

### 1. Capa de Dominio (`lib/domain`)
Esta es la capa más interna y no tiene dependencias externas (aparte de librerías puras de Dart como `equatable`).
-   **Entidades (`entities/todo.dart`):** Define el objeto `Todo` core.
-   **Repositorios (`repositories/todo_repository.dart`):** Define el contrato (interfaz) para acceder y manipular los datos de los todos.

### 2. Capa de Datos (`lib/data`)
Esta capa implementa las interfaces definidas en la capa de dominio.
-   **Modelos (`models/todo_model.dart`):** Extiende la entidad `Todo` para añadir funcionalidades de serialización (aunque no se use persistencia en disco en esta versión, está preparada para ello).
-   **Repositorios (`repositories/todo_repository_impl.dart`):** Implementación concreta de `TodoRepository`. Utiliza una lista en memoria (`List<Todo>`) para almacenar las tareas y simula operaciones asíncronas. Se utiliza el paquete `uuid` para generar identificadores únicos.

### 3. Capa de Presentación (`lib/presentation`)
Esta capa maneja la UI y la lógica de estado.
-   **BLoC (`bloc/`):**
    -   `todo_event.dart`: Define los eventos que pueden ocurrir (`LoadTodos`, `AddTodo`, `UpdateTodo`, `DeleteTodo`).
    -   `todo_state.dart`: Define los estados de la UI (`TodoInitial`, `TodoLoadInProgress`, `TodoLoadSuccess`, `TodoLoadFailure`).
    -   `todo_bloc.dart`: Maneja la lógica de negocio, reaccionando a eventos y emitiendo nuevos estados. Interactúa con el `TodoRepository`.
-   **Pantallas (`screens/todo_screen.dart`):** La interfaz de usuario principal. Utiliza `BlocBuilder` para reconstruir la UI reactivamente basada en el estado actual del BLoC.

## Inyección de Dependencias

Se utiliza `RepositoryProvider` y `BlocProvider` de `flutter_bloc` en `main.dart` para inyectar las dependencias necesarias en el árbol de widgets.

## Pruebas

El proyecto cuenta con una suite de pruebas completa:
-   **Unit Tests:** Para la entidad `Todo` y el `TodoRepositoryImpl`.
-   **Bloc Tests:** Para `TodoBloc`, verificando que emita los estados correctos en respuesta a los eventos.
-   **Widget Tests:** Para `TodoScreen`, asegurando que la UI se renderice correctamente y responda a las interacciones del usuario.
