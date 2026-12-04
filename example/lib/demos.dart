// Run: flutter run -d web-server -t lib/demos.dart
import 'package:material_ui/material_ui.dart';

import 'gallery/app.dart';
export 'gallery/app.dart' show DemosApp;
export 'gallery/registry.dart' show DemoEntry, demoEntries, galleryEntries;

void main() => runApp(const DemosApp());
