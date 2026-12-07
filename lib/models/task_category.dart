enum TaskCategory {
  assignment,
  exam,
  project,
  extracurricular,
  personal,
  other,
}

String categoryLabel(TaskCategory c) {
  if (c == TaskCategory.assignment) return 'Assignment';
  if (c == TaskCategory.exam) return 'Exam';
  if (c == TaskCategory.project) return 'Project';
  if (c == TaskCategory.extracurricular) return 'Extracurricular';
  if (c == TaskCategory.personal) return 'Personal';
  return 'Other';
}
