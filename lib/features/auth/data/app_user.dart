/// The logged-in user, as Django's UserSerializer returns it.
class AppUser {
  const AppUser({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    required this.profileCompleted,
    this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        phone: json['phone'] as String,
        name: json['name'] as String? ?? '',
        email: json['email'] as String?,
        role: json['role'] as String,
        profileCompleted: json['profile_completed'] as bool? ?? false,
      );

  final String id;

  /// Always in +91XXXXXXXXXX form.
  final String phone;
  final String name;
  final String? email;

  /// customer, rider, restaurant or admin.
  final String role;

  /// False until a name is saved: the app then shows the profile screen.
  final bool profileCompleted;
}
