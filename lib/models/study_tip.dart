class StudyTip {
  final String id;
  final String title;
  final String category;
  final String description;
  final String fullContent;
  final List<String> steps;
  final String scientificBasis;
  final int difficulty;
  final String duration;
  bool isFavorite;

  StudyTip({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.fullContent,
    required this.steps,
    required this.scientificBasis,
    required this.difficulty,
    required this.duration,
    this.isFavorite = false,
  });
}
