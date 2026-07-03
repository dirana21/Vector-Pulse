import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vector_pulse/features/main_menu/main_menu_screen.dart';
import 'package:vector_pulse/core/services/save_system.dart'; 
import 'package:vector_pulse/domain/models/character.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  await SaveSystem.init();
  selectedGlobalCharacter = gameCharacters.firstWhere(
    (character) =>
        character.name == SaveSystem.selectedCharacterName &&
        character.isUnlocked,
    orElse: () => gameCharacters.first,
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const VectorPulseApp());
}

class VectorPulseApp extends StatelessWidget {
  const VectorPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: SaveSystem.languageNotifier,
      builder: (context, languageCode, _) {
        return MaterialApp(
          key: ValueKey(languageCode),
          title: 'Vector Pulse', 
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: Colors.black,
          ),
          home: const MainMenuScreen(),
        );
      },
    );
  }
}
