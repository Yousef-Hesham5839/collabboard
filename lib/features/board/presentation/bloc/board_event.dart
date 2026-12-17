import 'package:equatable/equatable.dart';
import '../../../../core/network/websocket_service.dart';

abstract class BoardEvent extends Equatable {
  const BoardEvent();

  @override
  List<Object?> get props => [];
}

class JoinBoardRoom extends BoardEvent {
  final String roomId;
  final String userName;
  final String wsUrl;

  const JoinBoardRoom({
    required this.roomId,
    required this.userName,
    this.wsUrl = 'wss://ws.postman-echo.com/raw',
  });

  @override
  List<Object?> get props => [roomId, userName, wsUrl];
}

class LeaveBoardRoom extends BoardEvent {
  const LeaveBoardRoom();
}

class AddNote extends BoardEvent {
  final String content;
  final int colorValue;

  const AddNote({required this.content, required this.colorValue});

  @override
  List<Object?> get props => [content, colorValue];
}

class MoveNote extends BoardEvent {
  final String noteId;
  final double x;
  final double y;

  const MoveNote({required this.noteId, required this.x, required this.y});

  @override
  List<Object?> get props => [noteId, x, y];
}

class UpdateNoteContent extends BoardEvent {
  final String noteId;
  final String content;

  const UpdateNoteContent({required this.noteId, required this.content});

  @override
  List<Object?> get props => [noteId, content];
}

class DeleteNote extends BoardEvent {
  final String noteId;

  const DeleteNote({required this.noteId});

  @override
  List<Object?> get props => [noteId];
}

class SetTypingStatus extends BoardEvent {
  final bool isTyping;

  const SetTypingStatus(this.isTyping);

  @override
  List<Object?> get props => [isTyping];
}

class RemoteMessageReceived extends BoardEvent {
  final Map<String, dynamic> payload;

  const RemoteMessageReceived(this.payload);

  @override
  List<Object?> get props => [payload];
}

class ConnectionStatusChanged extends BoardEvent {
  final ConnectionStatus status;

  const ConnectionStatusChanged(this.status);

  @override
  List<Object?> get props => [status];
}