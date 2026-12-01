import 'package:flutter/material.dart';

import 'domain/bouquet_content.dart';
import 'presentation/bouquet_screen.dart';
import 'theme/bouquet_palette.dart';

void main() {
  runApp(PinkBouquetApp(config: BouquetExperienceConfig.forAki()));
}

/// Root Flutter Web application hosting Aki's handcrafted pink watercolor bouquet.
final class PinkBouquetApp extends StatelessWidget {
  const PinkBouquetApp({
    super.key,
    required this.config,
    this.startOpened = false,
  });

  final BouquetExperienceConfig config;
  final bool startOpened;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'For Aki',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: BouquetPalette.paperMid,
        colorScheme: const ColorScheme.light(
          primary: BouquetPalette.inkHeroRose,
          secondary: BouquetPalette.inkSoftPink,
          surface: BouquetPalette.paperMid,
        ),
        fontFamily: BouquetPalette.handwritingFont,
      ),
      home: BouquetScreen(config: config, startOpened: startOpened),
    );
  }
}
