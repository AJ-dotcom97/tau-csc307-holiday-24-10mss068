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
  fullName: 'Joshua Olasubomi Adeosun',
  matricNumber: '24/10MSS068',
  department: 'Software Engineering',
  faculty: 'Faculty of Computing & Applied Sciences',
  level: '300 Level',
  bio:
      'Software Engineering undergraduate at Thomas Adewumi University focused on mobile development, clean architecture, and solving everyday problems with software.',
  email: 'adeosun.joshua@st.tau.edu.ng',
  phone: '08078300800',
  githubHandle: 'https://github.com/AJ-dotcom97',
  initials: 'JA',
  interests: ['Flutter', 'Dart', 'UI Design', 'Algorithms'],
);
