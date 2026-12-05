/// The logged-in customer, as stored in the `users` collection.
class AppUser {
  final String uid;
  final String email;
  final String name;
  final List<String> favoriteProviderIds;

  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.favoriteProviderIds,
  });

  factory AppUser.fromDoc(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] as String? ?? '',
      name: data['name'] as String? ?? 'Customer',
      favoriteProviderIds: ((data['favoriteProviderIds'] as List?) ??
              const <dynamic>[])
          .cast<String>(),
    );
  }

  bool isFavorite(String providerId) => favoriteProviderIds.contains(providerId);
}
