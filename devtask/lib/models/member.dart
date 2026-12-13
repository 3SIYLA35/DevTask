class Member {
  final String id;
  final String name;
  final String role;
  final int colorValue;

  const Member({
    required this.id,
    required this.name,
    this.role = 'Développeur',
    this.colorValue = 0xFF6E5BE4,
  });
}