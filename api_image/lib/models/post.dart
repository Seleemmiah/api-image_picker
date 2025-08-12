class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    //this line handles conersion of the id from JSON to a dart int:
    //if the id is already an int, it uses it directly, otherwise it converts it to int
    id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
    userId: json['userId'] is int ? json['userId'] : int.parse(json['userId'].toString()),
    title: (json['title'] ?? '') as String,
    body: (json['body'] ?? '') as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'body': body,
  };
}
