import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'domain/repositories/task_repository.dart';
import 'features/auth/auth_result.dart';
import 'features/auth/sign_in_page.dart';
import 'features/board/task_board_controller.dart';
import 'features/board/task_board_page.dart';

class TasksApp extends StatefulWidget {
  const TasksApp({
    super.key,
    required this.config,
    required this.repository,
    this.auth,
    this.semanticsHandle,
  });

  final AppConfig config;
  final TaskRepository repository;
  final TaskAuth? auth;

  /// Held for the life of the root widget so Flutter web keeps semantics on.
  final SemanticsHandle? semanticsHandle;

  @override
  State<TasksApp> createState() => _TasksAppState();
}

class _TasksAppState extends State<TasksApp> {
  late final TaskBoardController _controller = TaskBoardController(
    repository: widget.repository,
  );
  late bool _signedIn = widget.auth?.signedIn ?? true;
  StreamSubscription<bool>? _authSubscription;
  SemanticsHandle? _semanticsHandle;

  @override
  void initState() {
    super.initState();
    _semanticsHandle = widget.semanticsHandle;
    _authSubscription = widget.auth?.changes.listen((signedIn) {
      if (!mounted) return;
      if (!signedIn) _controller.reset();
      setState(() => _signedIn = signedIn);
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _semanticsHandle?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showBoard = widget.auth == null || _signedIn;
    return MaterialApp(
      title: 'Taskboard Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: showBoard
          ? TaskBoardPage(
              controller: _controller,
              demoMode: widget.config.demoMode,
              onSignOut: widget.auth == null
                  ? null
                  : () {
                      widget.auth!.signOut();
                    },
            )
          : SignInPage(auth: widget.auth!),
    );
  }
}
