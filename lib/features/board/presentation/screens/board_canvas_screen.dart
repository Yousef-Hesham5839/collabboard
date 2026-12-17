import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/websocket_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/sticky_note.dart';
import '../bloc/board_bloc.dart';
import '../bloc/board_event.dart';
import '../bloc/board_state.dart';

class BoardCanvasScreen extends StatelessWidget {
  const BoardCanvasScreen({super.key});

  static const List<Color> _noteColors = [
    Color(0xFFFEF08A),
    Color(0xFFBBF7D0),
    Color(0xFFBFDBFE),
    Color(0xFFFBCFE8),
    Color(0xFFE9D5FF),
  ];

  void _showNoteDialog(
    BuildContext context, {
    StickyNote? existingNote,
  }) {
    final controller = TextEditingController(text: existingNote?.content ?? '');
    Color selectedColor = existingNote != null
        ? Color(existingNote.colorValue)
        : _noteColors.first;
    final bloc = context.read<BoardBloc>();

    bloc.add(const SetTypingStatus(true));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text(existingNote == null ? 'New Sticky Note' : 'Edit Note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 3,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Write your idea...',
                  filled: true,
                  fillColor: AppTheme.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (existingNote == null) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _noteColors.map((color) {
                    final isSelected =
                        color.toARGB32() == selectedColor.toARGB32();
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = color),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: color,
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.black,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                if (existingNote == null) {
                  bloc.add(
                    AddNote(
                      content: text,
                      colorValue: selectedColor.toARGB32(),
                    ),
                  );
                } else {
                  bloc.add(
                    UpdateNoteContent(noteId: existingNote.id, content: text),
                  );
                }
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    ).then((_) => bloc.add(const SetTypingStatus(false)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BoardBloc, BoardState>(
      builder: (context, state) {
        final isConnected =
            state.connectionStatus == ConnectionStatus.connected;

        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              context.read<BoardBloc>().add(const LeaveBoardRoom());
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(state.roomId, style: const TextStyle(fontSize: 18)),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: isConnected ? Colors.greenAccent : Colors.orange,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isConnected ? 'Live Sync' : 'Reconnecting...',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Chip(
                    backgroundColor: AppTheme.surface,
                    avatar: const Icon(
                      Icons.people_outline,
                      size: 16,
                      color: AppTheme.accent,
                    ),
                    label: Text(
                      '${state.onlineUsers.length} online',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              onPressed: () => _showNoteDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Note'),
            ),
            body: Column(
              children: [
                if (state.typingUsers.isNotEmpty)
                  Container(
                    width: double.infinity,
                    color: AppTheme.surface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Text(
                      '${state.typingUsers.join(', ')} typing...',
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                Expanded(
                  child: state.notes.isEmpty
                      ? const Center(
                          child: Text(
                            'Board is empty.\nTap + Add Note to collaborate!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      : Stack(
                          children: state.notes.map((note) {
                            return Positioned(
                              left: note.x,
                              top: note.y,
                              child: GestureDetector(
                                onPanUpdate: (details) {
                                  context.read<BoardBloc>().add(
                                        MoveNote(
                                          noteId: note.id,
                                          x: (note.x + details.delta.dx)
                                              .clamp(0.0, 260.0),
                                          y: (note.y + details.delta.dy)
                                              .clamp(0.0, 520.0),
                                        ),
                                      );
                                },
                                onTap: () => _showNoteDialog(
                                  context,
                                  existingNote: note,
                                ),
                                child: Container(
                                  width: 155,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Color(note.colorValue),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black38,
                                        blurRadius: 8,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              note.authorName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.black54,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => context
                                                .read<BoardBloc>()
                                                .add(
                                                  DeleteNote(noteId: note.id),
                                                ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 16,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        note.content,
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}