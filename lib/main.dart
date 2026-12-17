import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/websocket_service.dart';
import 'core/theme/app_theme.dart';
import 'features/board/presentation/bloc/board_bloc.dart';
import 'features/board/presentation/screens/join_room_screen.dart';

void main() {
  runApp(const CollabBoardApp());
}

class CollabBoardApp extends StatelessWidget {
  const CollabBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BoardBloc(WebSocketService()),
      child: MaterialApp(
        title: 'CollabBoard',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const JoinRoomScreen(),
      ),
    );
  }
}