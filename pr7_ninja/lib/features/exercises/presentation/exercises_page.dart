import 'package:flutter/material.dart';

import '../../../di/service_locator.dart';
import '../data/exercise_model.dart';
import '../data/exercises_api_service.dart';

class ExercisesPage extends StatefulWidget {
  const ExercisesPage({super.key});

  @override
  State<ExercisesPage> createState() => _ExercisesPageState();
}

class _ExercisesPageState extends State<ExercisesPage> {
  static const List<String> _muscles = <String>[
    '',
    'abdominals',
    'biceps',
    'chest',
    'glutes',
    'hamstrings',
    'lats',
    'quadriceps',
    'triceps',
  ];

  static const List<String> _difficulties = <String>[
    '',
    'beginner',
    'intermediate',
    'expert',
  ];

  final ExercisesApiService _apiService = getIt<ExercisesApiService>();
  final TextEditingController _nameController = TextEditingController();

  String _selectedMuscle = '';
  String _selectedDifficulty = '';

  bool _isLoading = false;
  String? _errorMessage;
  List<Exercise> _exercises = const <Exercise>[];

  @override
  void initState() {
    super.initState();
    _searchExercises();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _searchExercises() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.fetchExercises(
        name: _nameController.text.trim(),
        muscle: _selectedMuscle,
        difficulty: _selectedDifficulty,
      );

      setState(() {
        _exercises = result;
      });
    } catch (_) {
      setState(() {
        _errorMessage =
            'Не удалось загрузить данные. Проверьте интернет и попробуйте снова.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ninja Exercises')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              _buildFilters(),
              const SizedBox(height: 12),
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      children: <Widget>[
        TextField(
          controller: _nameController,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _searchExercises(),
          decoration: const InputDecoration(
            labelText: 'Название упражнения',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedMuscle,
                items: _muscles
                    .map(
                      (String value) => DropdownMenuItem<String>(
                        value: value,
                        child: Text(value.isEmpty ? 'Все мышцы' : value),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (String? value) {
                  setState(() {
                    _selectedMuscle = value ?? '';
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Мышцы',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedDifficulty,
                items: _difficulties
                    .map(
                      (String value) => DropdownMenuItem<String>(
                        value: value,
                        child: Text(value.isEmpty ? 'Любая сложность' : value),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (String? value) {
                  setState(() {
                    _selectedDifficulty = value ?? '';
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Сложность',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isLoading ? null : _searchExercises,
            icon: const Icon(Icons.search),
            label: const Text('Найти упражнения'),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!, textAlign: TextAlign.center));
    }

    if (_exercises.isEmpty) {
      return const Center(
        child: Text('По выбранным фильтрам ничего не найдено.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _searchExercises,
      child: ListView.separated(
        itemCount: _exercises.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (BuildContext context, int index) {
          final exercise = _exercises[index];

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: <Widget>[
                      _InfoChip(label: 'Тип: ${exercise.type}'),
                      _InfoChip(label: 'Мышцы: ${exercise.muscle}'),
                      _InfoChip(label: 'Сложность: ${exercise.difficulty}'),
                      if ((exercise.equipment ?? '').isNotEmpty)
                        _InfoChip(label: 'Инвентарь: ${exercise.equipment}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(exercise.instructions),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label), visualDensity: VisualDensity.compact);
  }
}
