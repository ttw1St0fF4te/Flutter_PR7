class Exercise {
  const Exercise({
    required this.name,
    required this.type,
    required this.muscle,
    required this.difficulty,
    required this.instructions,
    this.equipment,
  });

  final String name;
  final String type;
  final String muscle;
  final String difficulty;
  final String instructions;
  final String? equipment;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      name: (json['name'] as String?)?.trim() ?? 'Unknown',
      type: (json['type'] as String?)?.trim() ?? 'Unknown',
      muscle: (json['muscle'] as String?)?.trim() ?? 'Unknown',
      difficulty: (json['difficulty'] as String?)?.trim() ?? 'Unknown',
      instructions: (json['instructions'] as String?)?.trim() ?? '',
      equipment: (json['equipment'] as String?)?.trim(),
    );
  }
}
