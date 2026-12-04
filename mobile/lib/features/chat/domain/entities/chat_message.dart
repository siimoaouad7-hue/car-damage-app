import 'package:equatable/equatable.dart';

enum ChatRole { user, assistant }

class ChatMessage extends Equatable {
  const ChatMessage({required this.role, required this.content});

  final ChatRole role;
  final String content;

  bool get isUser => role == ChatRole.user;

  @override
  List<Object?> get props => [role, content];
}
