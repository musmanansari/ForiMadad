import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String userId;
  final String userName;
  final int stars;
  final String comment;
  final DateTime? createdAt;

  const Review({
    required this.userId,
    required this.userName,
    required this.stars,
    required this.comment,
    this.createdAt,
  });

  factory Review.fromDoc(String id, Map<String, dynamic> data) {
    return Review(
      userId: id,
      userName: (data['userName'] as String?) ?? 'Customer',
      stars: (data['stars'] as num?)?.toInt() ?? 0,
      comment: (data['comment'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}