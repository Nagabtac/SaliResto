class Review {
  final String id;
  final String restaurantId;
  final String userName;
  final String userEmail;
  final int rating; // 1-5 stars
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.restaurantId,
    required this.userName,
    required this.userEmail,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'userName': userName,
      'userEmail': userEmail,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      userName: json['userName'] as String,
      userEmail: json['userEmail'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
