class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.matricNumber,
    required this.department,
    required this.faculty,
    required this.level,
    required this.bio,
    required this.email,
    required this.phone,
    required this.githubHandle,
    required this.initials,
    required this.interests,
  });

  final String fullName;
  final String matricNumber;
  final String department;
  final String faculty;
  final String level;
  final String bio;
  final String email;
  final String phone;
  final String githubHandle;
  final String initials;
  final List<String> interests;
}

const defaultStudentProfile = StudentProfile(
  fullName: 'Your Full Name',
  matricNumber: 'TAU/SEN/00/0000',
  department: 'Software Engineering',
  faculty: 'Faculty of Computing & Applied Sciences',
  level: '300 Level',
  bio:
      'Software Engineering undergraduate at Thomas Adewumi University focused on mobile development, clean architecture, and solving everyday problems with software.',
  email: 'student@tau.edu.ng',
  phone: '+234 800 000 0000',
  githubHandle: '@your-github',
  initials: 'SE',
  interests: ['Flutter', 'Dart', 'UI Design', 'Algorithms'],
);
