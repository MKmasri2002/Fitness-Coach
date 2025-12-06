class MessageModel {
  final String content;
  final bool isUser;

  MessageModel({required this.content, required this.isUser});
}

enum Role {
  user,
  ai,
}