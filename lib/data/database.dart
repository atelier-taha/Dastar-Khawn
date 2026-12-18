import 'package:sembast/sembast.dart';

import 'database_io.dart' if (dart.library.js_interop) 'database_web.dart';

/// Opens the on-device database (a file on mobile and desktop, IndexedDB on web).
Future<Database> openAppDatabase() => openPlatformDatabase('dastar_khawn.db');
