import 'package:flutter/foundation.dart';

import '../../core/errors/repository_exception.dart';
import '../../domain/models/organization.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task_item.dart';
import '../../domain/repositories/task_repository.dart';
import 'board_banner.dart';

/// Board state for one signed-in session.
///
/// Organization switches bump [_generation]. Any in-flight list or optimistic
/// write captures the generation it started with and drops the result when
/// the generation has moved on. That is the fix for the stale-tenant race
/// documented in `docs/CASE-STUDY-BUGFIX.md`.
class TaskBoardController extends ChangeNotifier {
  TaskBoardController({required this._repository, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskRepository _repository;
  final DateTime Function() _clock;

  int _generation = 0;
  bool _disposed = false;
  bool _bootstrapped = false;

  List<Organization> _organizations = const [];
  List<Project> _projects = const [];
  List<TaskItem> _tasks = const [];
  String? _organizationId;
  TaskStatus? _statusFilter;
  bool _loading = false;
  BoardBanner? _banner;
  bool _offlineSimulation = false;

  List<Organization> get organizations => _organizations;
  List<Project> get projects => _projects;
  List<TaskItem> get tasks => _tasks;
  String? get organizationId => _organizationId;
  TaskStatus? get statusFilter => _statusFilter;
  bool get loading => _loading;
  BoardBanner? get banner => _banner;
  bool get offlineSimulation => _offlineSimulation;
  bool get canSimulateOffline => _repository is OfflineSimulatingRepository;

  Organization? get currentOrganization {
    for (final organization in _organizations) {
      if (organization.id == _organizationId) return organization;
    }
    return null;
  }

  List<TaskItem> get visibleTasks {
    final filtered = _statusFilter == null
        ? _tasks
        : _tasks.where((task) => task.status == _statusFilter);
    return filtered.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<TaskItem> tasksFor(TaskStatus status) {
    return [
      for (final task in visibleTasks)
        if (task.status == status) task,
    ];
  }

  int countFor(TaskStatus status) {
    return _tasks.where((task) => task.status == status).length;
  }

  String projectName(String projectId) {
    for (final project in _projects) {
      if (project.id == projectId) return project.name;
    }
    return 'Project';
  }

  bool _isCurrent(int generation, String organizationId) {
    return !_disposed &&
        generation == _generation &&
        _organizationId == organizationId;
  }

  void _emit() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void reset() {
    _generation++;
    _bootstrapped = false;
    _organizations = const [];
    _projects = const [];
    _tasks = const [];
    _organizationId = null;
    _statusFilter = null;
    _loading = false;
    _banner = null;
    _emit();
  }

  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    _loading = true;
    _emit();
    try {
      final loaded = await _repository.listOrganizations();
      if (_disposed) return;
      _organizations = loaded;
      if (loaded.isEmpty) {
        _loading = false;
        _emit();
        return;
      }
      await selectOrganization(loaded.first.id);
    } on RepositoryException catch (error) {
      if (_disposed) return;
      _applyFailure(error);
      _loading = false;
      _emit();
    }
  }

  Future<void> selectOrganization(String id) async {
    if (id == _organizationId && _tasks.isNotEmpty && !_loading) return;
    final generation = ++_generation;
    _organizationId = id;
    // Drop the previous tenant immediately so a slow response cannot keep
    // another organization's cards on screen under the new name.
    _tasks = const [];
    _projects = const [];
    _loading = true;
    if (_banner?.kind == BoardBannerKind.error) _banner = null;
    _emit();
    try {
      final loadedTasks = await _repository.listTasks(organizationId: id);
      final loadedProjects = await _repository.listProjects(id);
      if (!_isCurrent(generation, id)) return;
      _tasks = loadedTasks;
      _projects = loadedProjects;
      if (_banner?.kind == BoardBannerKind.error) _banner = null;
    } on RepositoryException catch (error) {
      if (!_isCurrent(generation, id)) return;
      _applyFailure(error);
    } finally {
      if (_isCurrent(generation, id)) {
        _loading = false;
        _emit();
      }
    }
  }

  Future<void> refresh() async {
    final id = _organizationId;
    if (id == null) {
      _bootstrapped = false;
      await bootstrap();
      return;
    }
    final generation = _generation;
    try {
      final loadedTasks = await _repository.listTasks(organizationId: id);
      if (!_isCurrent(generation, id)) return;
      _tasks = loadedTasks;
      if (_banner?.kind == BoardBannerKind.error) _banner = null;
    } on RepositoryException catch (error) {
      if (!_isCurrent(generation, id)) return;
      _applyFailure(error);
    } finally {
      if (_isCurrent(generation, id)) {
        _loading = false;
        _emit();
      }
    }
  }

  Future<void> retry() => refresh();

  void setStatusFilter(TaskStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    _emit();
  }

  Future<bool> setStatus(String taskId, TaskStatus status) async {
    final generation = _generation;
    final organizationId = _organizationId;
    if (organizationId == null) return false;
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index < 0) return false;
    final current = _tasks[index];
    if (current.status == status) return true;
    if (current.organizationId != organizationId) return false;

    final snapshot = List<TaskItem>.of(_tasks);
    final optimistic = current.copyWith(
      status: status,
      updatedAt: _clock().toUtc(),
    );
    _tasks = [
      ..._tasks.sublist(0, index),
      optimistic,
      ..._tasks.sublist(index + 1),
    ];
    _emit();

    try {
      final saved = await _repository.updateTask(optimistic);
      if (!_isCurrent(generation, organizationId)) return false;
      _tasks = [
        for (final task in _tasks)
          if (task.id == saved.id) saved else task,
      ];
      _emit();
      return true;
    } on RepositoryException catch (error) {
      // A switch that happened while this write was in flight owns the board.
      // Restoring [snapshot] here would paint the previous organization again.
      if (!_isCurrent(generation, organizationId)) return false;
      _tasks = snapshot;
      _applyFailure(error);
      _emit();
      return false;
    }
  }

  Future<bool> saveTask(TaskDraft draft) async {
    final generation = _generation;
    final organizationId = _organizationId;
    if (organizationId == null) return false;
    final payload = draft.boundTo(organizationId);
    final title = payload.title.trim();
    if (title.isEmpty) {
      _banner = const BoardBanner(
        kind: BoardBannerKind.error,
        message: 'A title is required.',
      );
      _emit();
      return false;
    }

    try {
      if (payload.id == null) {
        final created = await _repository.createTask(payload);
        if (!_isCurrent(generation, organizationId)) return false;
        _tasks = [created, ..._tasks];
        _organizations = [
          for (final organization in _organizations)
            if (organization.id == organizationId)
              organization.copyWith(taskCount: organization.taskCount + 1)
            else
              organization,
        ];
        if (_banner?.kind == BoardBannerKind.error) _banner = null;
        _emit();
        return true;
      }

      TaskItem? existing;
      for (final task in _tasks) {
        if (task.id == payload.id) existing = task;
      }
      if (existing == null || existing.organizationId != organizationId) {
        _banner = const BoardBanner(
          kind: BoardBannerKind.error,
          message: 'That task is not in this workspace.',
        );
        _emit();
        return false;
      }
      final saved = await _repository.updateTask(
        existing.copyWith(
          projectId: payload.projectId,
          title: title,
          description: payload.description.trim(),
          status: payload.status,
          priority: payload.priority,
          updatedAt: _clock().toUtc(),
        ),
      );
      if (!_isCurrent(generation, organizationId)) return false;
      _tasks = [
        for (final task in _tasks)
          if (task.id == saved.id) saved else task,
      ];
      if (_banner?.kind == BoardBannerKind.error) _banner = null;
      _emit();
      return true;
    } on RepositoryException catch (error) {
      if (!_isCurrent(generation, organizationId)) return false;
      _applyFailure(error);
      _emit();
      return false;
    }
  }

  Future<void> setOfflineSimulation(bool value) async {
    final repository = _repository;
    if (repository is! OfflineSimulatingRepository) return;
    repository.simulateOffline = value;
    _offlineSimulation = value;
    if (value) {
      _banner = const BoardBanner(
        kind: BoardBannerKind.offline,
        message: 'Offline. Showing the last snapshot for this workspace. Changes are paused.',
      );
      _emit();
      return;
    }
    _banner = null;
    _emit();
    await refresh();
  }

  void _applyFailure(RepositoryException error) {
    _banner = BoardBanner(
      kind: error.offline ? BoardBannerKind.offline : BoardBannerKind.error,
      message: error.offline
          ? 'Offline. Showing the last snapshot for this workspace. Changes are paused.'
          : error.message,
    );
  }
}
