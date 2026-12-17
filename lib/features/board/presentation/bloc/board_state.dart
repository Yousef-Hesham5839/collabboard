import 'package:equatable/equatable.dart';
import '../../../../core/network/websocket_service.dart';
import '../../domain/entities/sticky_note.dart';

class BoardState extends Equatable {
  final String roomId;
  final String userName;
  final String clientId;
  final ConnectionStatus connectionStatus;
  final List<StickyNote> notes;
  final List<String> onlineUsers;
  final List<String> typingUsers;

  const BoardState({
    this.roomId = '',
    this.userName = '',
    this.clientId = '',
    this.connectionStatus = ConnectionStatus.disconnected,
    this.notes = const [],
    this.onlineUsers = const [],
    this.typingUsers = const [],
  });

  BoardState copyWith({
    String? roomId,
    String? userName,
    String? clientId,
    ConnectionStatus? connectionStatus,
    List<StickyNote>? notes,
    List<String>? onlineUsers,
    List<String>? typingUsers,
  }) {
    return BoardState(
      roomId: roomId ?? this.roomId,
      userName: userName ?? this.userName,
      clientId: clientId ?? this.clientId,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      notes: notes ?? this.notes,
      onlineUsers: onlineUsers ?? this.onlineUsers,
      typingUsers: typingUsers ?? this.typingUsers,
    );
  }

  @override
  List<Object?> get props => [
        roomId,
        userName,
        clientId,
        connectionStatus,
        notes,
        onlineUsers,
        typingUsers,
      ];
}