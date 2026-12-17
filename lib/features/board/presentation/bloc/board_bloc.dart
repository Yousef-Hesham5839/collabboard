import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/network/websocket_service.dart';
import '../../domain/entities/sticky_note.dart';
import 'board_event.dart';
import 'board_state.dart';

class BoardBloc extends Bloc<BoardEvent, BoardState> {
  final WebSocketService _wsService;
  final _uuid = const Uuid();
  StreamSubscription<Map<String, dynamic>>? _msgSub;
  StreamSubscription<ConnectionStatus>? _statusSub;

  BoardBloc(this._wsService) : super(const BoardState()) {
    on<JoinBoardRoom>(_onJoinRoom);
    on<LeaveBoardRoom>(_onLeaveRoom);
    on<AddNote>(_onAddNote);
    on<MoveNote>(_onMoveNote);
    on<UpdateNoteContent>(_onUpdateNoteContent);
    on<DeleteNote>(_onDeleteNote);
    on<SetTypingStatus>(_onSetTypingStatus);
    on<RemoteMessageReceived>(_onRemoteMessage);
    on<ConnectionStatusChanged>(_onConnectionStatusChanged);
  }

  void _onJoinRoom(JoinBoardRoom event, Emitter<BoardState> emit) {
    final clientId = _uuid.v4();
    emit(
      state.copyWith(
        roomId: event.roomId,
        userName: event.userName,
        clientId: clientId,
        onlineUsers: [event.userName],
        notes: const [],
        typingUsers: const [],
      ),
    );

    _msgSub?.cancel();
    _statusSub?.cancel();

    _msgSub = _wsService.messages.listen(
      (msg) => add(RemoteMessageReceived(msg)),
    );
    _statusSub = _wsService.status.listen(
      (status) => add(ConnectionStatusChanged(status)),
    );

    _wsService.connect(event.wsUrl);
    _wsService.send({
      'type': 'join',
      'roomId': event.roomId,
      'clientId': clientId,
      'userName': event.userName,
    });
  }

  void _onLeaveRoom(LeaveBoardRoom event, Emitter<BoardState> emit) {
    _wsService.send({
      'type': 'leave',
      'roomId': state.roomId,
      'clientId': state.clientId,
      'userName': state.userName,
    });
    _wsService.disconnect();
    _msgSub?.cancel();
    _statusSub?.cancel();
    emit(const BoardState());
  }

  void _onAddNote(AddNote event, Emitter<BoardState> emit) {
    final note = StickyNote(
      id: _uuid.v4(),
      content: event.content,
      authorName: state.userName,
      colorValue: event.colorValue,
      x: 40.0 + (state.notes.length * 18) % 140,
      y: 60.0 + (state.notes.length * 22) % 220,
      updatedAt: DateTime.now(),
    );

    emit(state.copyWith(notes: [...state.notes, note]));
    _wsService.send({
      'type': 'note_add',
      'roomId': state.roomId,
      'clientId': state.clientId,
      'note': note.toJson(),
    });
  }

  void _onMoveNote(MoveNote event, Emitter<BoardState> emit) {
    final updated = state.notes.map((n) {
      if (n.id == event.noteId) {
        return n.copyWith(x: event.x, y: event.y, updatedAt: DateTime.now());
      }
      return n;
    }).toList();

    emit(state.copyWith(notes: updated));
    _wsService.send({
      'type': 'note_move',
      'roomId': state.roomId,
      'clientId': state.clientId,
      'noteId': event.noteId,
      'x': event.x,
      'y': event.y,
    });
  }

  void _onUpdateNoteContent(UpdateNoteContent event, Emitter<BoardState> emit) {
    final updated = state.notes.map((n) {
      if (n.id == event.noteId) {
        return n.copyWith(content: event.content, updatedAt: DateTime.now());
      }
      return n;
    }).toList();

    emit(state.copyWith(notes: updated));
    _wsService.send({
      'type': 'note_update',
      'roomId': state.roomId,
      'clientId': state.clientId,
      'noteId': event.noteId,
      'content': event.content,
    });
  }

  void _onDeleteNote(DeleteNote event, Emitter<BoardState> emit) {
    final updated = state.notes.where((n) => n.id != event.noteId).toList();
    emit(state.copyWith(notes: updated));
    _wsService.send({
      'type': 'note_delete',
      'roomId': state.roomId,
      'clientId': state.clientId,
      'noteId': event.noteId,
    });
  }

  void _onSetTypingStatus(SetTypingStatus event, Emitter<BoardState> emit) {
    _wsService.send({
      'type': 'typing',
      'roomId': state.roomId,
      'clientId': state.clientId,
      'userName': state.userName,
      'isTyping': event.isTyping,
    });
  }

  void _onRemoteMessage(RemoteMessageReceived event, Emitter<BoardState> emit) {
    final data = event.payload;
    if (data['roomId'] != state.roomId) return;
    if (data['clientId'] == state.clientId) return;

    switch (data['type']) {
      case 'join':
        final name = data['userName'] as String?;
        if (name != null && !state.onlineUsers.contains(name)) {
          emit(state.copyWith(onlineUsers: [...state.onlineUsers, name]));
        }
        break;
      case 'leave':
        final name = data['userName'] as String?;
        if (name != null) {
          emit(
            state.copyWith(
              onlineUsers: state.onlineUsers.where((u) => u != name).toList(),
              typingUsers: state.typingUsers.where((u) => u != name).toList(),
            ),
          );
        }
        break;
      case 'note_add':
        final noteJson = data['note'] as Map<String, dynamic>?;
        if (noteJson != null) {
          final note = StickyNote.fromJson(noteJson);
          if (!state.notes.any((n) => n.id == note.id)) {
            emit(state.copyWith(notes: [...state.notes, note]));
          }
        }
        break;
      case 'note_move':
        final noteId = data['noteId'] as String?;
        final x = (data['x'] as num?)?.toDouble();
        final y = (data['y'] as num?)?.toDouble();
        if (noteId != null && x != null && y != null) {
          emit(
            state.copyWith(
              notes: state.notes
                  .map((n) => n.id == noteId ? n.copyWith(x: x, y: y) : n)
                  .toList(),
            ),
          );
        }
        break;
      case 'note_update':
        final noteId = data['noteId'] as String?;
        final content = data['content'] as String?;
        if (noteId != null && content != null) {
          emit(
            state.copyWith(
              notes: state.notes
                  .map((n) => n.id == noteId ? n.copyWith(content: content) : n)
                  .toList(),
            ),
          );
        }
        break;
      case 'note_delete':
        final noteId = data['noteId'] as String?;
        if (noteId != null) {
          emit(
            state.copyWith(
              notes: state.notes.where((n) => n.id != noteId).toList(),
            ),
          );
        }
        break;
      case 'typing':
        final name = data['userName'] as String?;
        final isTyping = data['isTyping'] as bool? ?? false;
        if (name != null) {
          final next = List<String>.from(state.typingUsers);
          if (isTyping && !next.contains(name)) {
            next.add(name);
          } else if (!isTyping) {
            next.remove(name);
          }
          emit(state.copyWith(typingUsers: next));
        }
        break;
    }
  }

  void _onConnectionStatusChanged(
    ConnectionStatusChanged event,
    Emitter<BoardState> emit,
  ) {
    emit(state.copyWith(connectionStatus: event.status));
  }

  @override
  Future<void> close() {
    _msgSub?.cancel();
    _statusSub?.cancel();
    _wsService.dispose();
    return super.close();
  }
}
