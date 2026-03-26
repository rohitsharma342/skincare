import 'package:flutter/foundation.dart';
import '../models/routine.dart';
import '../models/step_item.dart';
import '../data/static_data.dart';

class RoutineProvider with ChangeNotifier {
  List<Routine> _myRoutines = [];
  List<Routine> _discoverRoutines = [];
  String _searchQuery = '';
  String? _selectedSkinType;
  String? _selectedConcern;
  String? _selectedRoutineType;

  RoutineProvider() {
    _loadRoutines();
  }

  List<Routine> get myRoutines => _filterRoutines(_myRoutines);
  List<Routine> get discoverRoutines => _filterRoutines(_discoverRoutines);
  String get searchQuery => _searchQuery;
  String? get selectedSkinType => _selectedSkinType;
  String? get selectedConcern => _selectedConcern;
  String? get selectedRoutineType => _selectedRoutineType;

  void _loadRoutines() {
    _myRoutines = StaticData.getMyRoutines();
    _discoverRoutines = StaticData.getDiscoverRoutines();
    notifyListeners();
  }

  List<Routine> _filterRoutines(List<Routine> routines) {
    return routines.where((routine) {
      final matchesSearch = _searchQuery.isEmpty ||
          routine.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          routine.skinType.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          routine.concerns.any((c) => c.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesSkinType = _selectedSkinType == null ||
          _selectedSkinType!.isEmpty ||
          routine.skinType.toLowerCase() == _selectedSkinType!.toLowerCase();

      final matchesConcern = _selectedConcern == null ||
          _selectedConcern!.isEmpty ||
          routine.concerns.any((c) => c.toLowerCase() == _selectedConcern!.toLowerCase());

      final matchesRoutineType = _selectedRoutineType == null ||
          _selectedRoutineType!.isEmpty ||
          routine.routineType.toLowerCase() == _selectedRoutineType!.toLowerCase();

      return matchesSearch && matchesSkinType && matchesConcern && matchesRoutineType;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSkinTypeFilter(String? skinType) {
    _selectedSkinType = skinType;
    notifyListeners();
  }

  void setConcernFilter(String? concern) {
    _selectedConcern = concern;
    notifyListeners();
  }

  void setRoutineTypeFilter(String? routineType) {
    _selectedRoutineType = routineType;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedSkinType = null;
    _selectedConcern = null;
    _selectedRoutineType = null;
    notifyListeners();
  }

  void addRoutine(Routine routine) {
    _myRoutines.insert(0, routine);
    notifyListeners();
  }

  void updateRoutine(Routine routine) {
    final index = _myRoutines.indexWhere((r) => r.id == routine.id);
    if (index != -1) {
      _myRoutines[index] = routine;
      notifyListeners();
    }
  }

  void deleteRoutine(String id) {
    _myRoutines.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void toggleRoutineActive(String routineId) {
    final index = _myRoutines.indexWhere((r) => r.id == routineId);
    if (index != -1) {
      final routine = _myRoutines[index];
      _myRoutines[index] = routine.copyWith(
        isActive: !routine.isActive,
        completedSteps: !routine.isActive ? 0 : routine.completedSteps,
      );
      notifyListeners();
    }
  }

  void toggleStepComplete(String routineId, String stepId) {
    final routineIndex = _myRoutines.indexWhere((r) => r.id == routineId);
    if (routineIndex != -1) {
      final routine = _myRoutines[routineIndex];
      final stepIndex = routine.steps.indexWhere((s) => s.id == stepId);
      if (stepIndex != -1) {
        final step = routine.steps[stepIndex];
        routine.steps[stepIndex] = step.copyWith(isCompleted: !step.isCompleted);
        
        final completedCount = routine.steps.where((s) => s.isCompleted).length;
        _myRoutines[routineIndex] = routine.copyWith(completedSteps: completedCount);
        notifyListeners();
      }
    }
  }

  void resetRoutineProgress(String routineId) {
    final index = _myRoutines.indexWhere((r) => r.id == routineId);
    if (index != -1) {
      final routine = _myRoutines[index];
      final resetSteps = routine.steps.map((s) => s.copyWith(isCompleted: false)).toList();
      _myRoutines[index] = routine.copyWith(
        steps: resetSteps,
        completedSteps: 0,
        isActive: false,
      );
      notifyListeners();
    }
  }

  void addRoutineFromDiscover(Routine routine) {
    final newRoutine = routine.copyWith(
      id: 'r${DateTime.now().millisecondsSinceEpoch}',
      isPublic: false,
      createdAt: DateTime.now(),
    );
    _myRoutines.insert(0, newRoutine);
    notifyListeners();
  }

  Routine? getRoutineById(String id) {
    try {
      return _myRoutines.firstWhere((r) => r.id == id);
    } catch (_) {
      try {
        return _discoverRoutines.firstWhere((r) => r.id == id);
      } catch (_) {
        return null;
      }
    }
  }
}