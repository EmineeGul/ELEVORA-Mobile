import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/task_list.dart';
import '../repositories/task_repository.dart';

class TaskListProvider extends ChangeNotifier {
  TaskListProvider(this._repository);

  final TaskRepository _repository;
  TaskFilters filters = const TaskFilters();
  String search = '';
  String sort = 'priority';
  TaskPage? page;
  List<TaskListItem> items = [];
  AuthFailure? failure;
  AuthFailure? nextFailure;
  bool loading = false;
  bool loadingNext = false;
  bool synchronizing = false;
  Timer? _debounce;
  int _generation = 0;

  void searchFor(String text) {
    search = text;
    _debounce?.cancel();
    _generation++;
    loading = true;
    loadingNext = false;
    synchronizing = false;
    failure = null;
    nextFailure = null;
    notifyListeners();
    _debounce = Timer(const Duration(milliseconds: 350), refresh);
  }

  void apply(TaskFilters value, {bool clearSearch = false}) {
    filters = value;
    if (clearSearch) search = '';
    refresh();
  }

  void order(String value) {
    sort = value;
    refresh();
  }

  Future<void> refresh() async {
    _debounce?.cancel();
    final generation = ++_generation;
    page = null;
    items = [];
    failure = null;
    nextFailure = null;
    loading = true;
    loadingNext = false;
    synchronizing = false;
    notifyListeners();
    await _load(0, generation);
  }

  Future<void> reloadAfterMutation() async {
    final lastPage = page?.page ?? 0;
    _debounce?.cancel();
    final generation = ++_generation;
    loadingNext = false;
    synchronizing = true;
    nextFailure = null;
    final records = <TaskListItem>[];
    final ids = <int>{};
    try {
      for (var index = 0; index <= lastPage; index++) {
        final result = await _fetch(index);
        if (generation != _generation) return;
        records.addAll(result.items.where((item) => ids.add(item.task.id)));
        if (index == lastPage || !result.hasNext) {
          page = result;
          items = records;
          failure = null;
          break;
        }
      }
    } catch (error) {
      if (generation != _generation) return;
      failure = error is AuthFailure ? error : AuthFailure.unexpected;
      page = null;
      items = [];
    } finally {
      if (generation == _generation) {
        loading = false;
        synchronizing = false;
        notifyListeners();
      }
    }
  }

  Future<void> more() async {
    final current = page;
    if (current == null ||
        !current.hasNext ||
        loading ||
        loadingNext ||
        synchronizing) {
      return;
    }
    loadingNext = true;
    nextFailure = null;
    notifyListeners();
    await _load(current.page + 1, _generation);
  }

  Future<void> _load(int index, int generation) async {
    try {
      final result = await _fetch(index);
      if (generation != _generation) return;
      final seen = items.map((item) => item.task.id).toSet();
      items = [
        ...items,
        ...result.items.where((item) => seen.add(item.task.id)),
      ];
      page = result;
    } catch (error) {
      if (generation != _generation) return;
      final problem = error is AuthFailure ? error : AuthFailure.unexpected;
      if (index == 0) {
        failure = problem;
      } else {
        nextFailure = problem;
      }
    } finally {
      if (generation == _generation) {
        loading = false;
        loadingNext = false;
        notifyListeners();
      }
    }
  }

  Future<TaskPage> _fetch(int index) => _repository.list({
    ...filters.query,
    'search': search.trim(),
    'sort': sort,
    'page': '$index',
  });

  Future<List<int>> customers(String search) =>
      _repository.customers(search.trim());

  @override
  void dispose() {
    _debounce?.cancel();
    _generation++;
    super.dispose();
  }
}
