import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'src/screens/app_shell.dart';
import 'src/state/strack_store.dart';
import 'src/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => STrackStore()..load(),
      child: const STrackApp(),
    ),
  );
}

class STrackApp extends StatelessWidget {
  const STrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkMode = context.select<STrackStore, bool>((s) => s.darkMode);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'STrack — Student & Faculty Academic Suite',
      theme: STrackTheme.light(),
      darkTheme: STrackTheme.dark(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const STrackShell(),
    );
  }
}
