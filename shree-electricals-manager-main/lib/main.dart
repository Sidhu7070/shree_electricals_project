import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/cupertino.dart';

// Import Models
import 'package:estimation/models/project_model.dart';
import 'package:estimation/models/area_model.dart';
import 'package:estimation/models/material_item.dart';
import 'package:estimation/models/work_item.dart';
import 'package:estimation/models/bill_model.dart';
import 'package:estimation/models/note_model.dart';

// Import Services & Theme
import 'package:estimation/services/auth_service.dart';
import 'package:estimation/utils/color_theme.dart';

// Import Screens
import 'package:estimation/screens/shree_dashboard_screen.dart';
import 'package:estimation/screens/login_screen.dart';

// --- SEEDING FUNCTION ---
// Automatically fills the catalogs with your defaults if they are empty
void _seedCatalogs() {
  final materialBox = Hive.box<MaterialItem>('material_catalog');
  final workBox = Hive.box<WorkItem>('work_catalog');

  if (materialBox.isEmpty) {
    final defaultMaterials = [
      "Casing Modi", "Junction-1W", "Junction-2W", "Junction-3W", "Junction-4W", "Junction-LW",
      "Angle Holder", "Batten Holder", "Celling Rose", "Round Lates 5\"4", "Fan plate",
      "10×12 Sanmaike", "8×10 Sanmaike", "8×6 Sanmaike", "8×4 Sanmaike", "7×4 Sanmaike",
      "6×6 Sanmaike", "6×4 Sanmaike", "4×4 Sanmaike", "75×8 Screw", "60×8 Screw", "50×8 Screw",
      "45×8 Screw", "35×8 Screw", "30×8 Screw", "25×8 Screw", "32×6 Full Thread",
      "25×8 Full Thread", "25×6 Full Thread", "19×6 Full Thread", "13×8 Full Thread",
      "13×6 Full Thread", "13×4 Full Thread", "Raval Plug", "Ravel plug plastic", "6No.",
      "Rabari clip fan", "12W Panel", "8W Panel", "25mm Clip", "20mm Pipe MMS/Lms", "20mm Bend",
      "20mm COULAR", "20mm ELBBO", "ANCHAR FASANAR", "FAN PIPE", "BINDING TAR", "25mm Pipe Sadhi",
      "Fan Metal Box", "0.75mm WIRE(R)", "0.75mm WIRE(Y)", "0.75mm WIRE(B)", "0.75mm WIRE(G)",
      "0.75mm WIRE(BL)", "1mm WIRE(R)", "1mm WIRE(Y)", "1mm WIRE(B)", "1mm WIRE(G)", "1mm WIRE(BL)",
      "COMPANY", "1 WAY SWITCH", "2 WAY SWITCH", "6 Amp Socket", "FUSE", "INDICATOR", "TV Socket",
      "TEL Socket", "Blank Plater", "Single Pole Mcb", "2 Pin PLUG", "Bell Switch Durya",
      "6 Amp BELL SWITCH", "FAN DIMMER", "FAN Mini DIMMER", "16 AMP SWITCH", "16 AMP PLUG",
      "Foot lamp", "32 AMP DP", "POWER PLATE", "SS POWER PLATE", "18 WAY MOD.PLATE",
      "16 WAY MOD.PLATE", "12 WAY MOD.PLATE", "3 WAY MOD.PLATE W", "8 WAY MOD. PLATE",
      "9 WAY MOD. PLATE", "6 WAY MOD.PLATE", "4 WAY MOD.PLATE", "3 WAY MOD.PLATE", "2 WAY MOD.PLATE",
      "1 WAY MOD.PLATE", "18 WAY MOD. METAL BOX", "16 WAY MOD.METAL BOX", "12 WAY MOD.METAL BOX",
      "9 WAY MOD.METAL BOX", "8 WAY MOD. METALBOX W", "8 WAY MOD. METAL BOX H", "6 WAY MOD. METAL BOX",
      "4WAY MOD.METAL BOX", "3 WAY MOD.METAL BOX", "1/2 WAY MOD. METAL BOX", "2 WAY SURFACE BOX",
      "8 WAY SURFACE BOX"
    ];

    materialBox.addAll(
      defaultMaterials.map((item) => MaterialItem(name: item.trim())),
    );
  }

  if (workBox.isEmpty) {
    final defaultWorks = [
      "Bulb Point", "Fan Point", "Earthing Point", "TV Cable Point", "HDMI Cable Point",
      "AC Point", "Inverter Point", "Speaker Point", "Two Way Switch", "Zumbar Point", "Plug Point"
    ];

    workBox.addAll(
      defaultWorks.map((task) => WorkItem(name: task.trim(), quantity: 1, price: 0)),
    );
  }
}

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Hive.initFlutter();

    // Register Hive Adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ProjectAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(AreaAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(MaterialItemAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(SavedBillAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(AppNoteAdapter());
    if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(WorkItemAdapter());

    // Open all Boxes in parallel for faster startup
    await Future.wait([
      Hive.openBox<Project>('projects'),
      Hive.openBox<Area>('areas'),
      Hive.openBox<MaterialItem>('material_catalog'),
      Hive.openBox<WorkItem>('work_catalog'),
      Hive.openBox<SavedBill>('saved_bills'),
      Hive.openBox<AppNote>('app_notes'),
      Hive.openBox('user_auth'),
    ]);

    _seedCatalogs();

    final bool loggedIn = AuthService.isLoggedInSync();
    runApp(ShreeElectricalsApp(isLoggedIn: loggedIn));
  } catch (e) {
    debugPrint("App Initialization Error: $e");
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(child: Text("Startup Error: $e")),
      ),
    ));
  }
}

class ShreeElectricalsApp extends StatelessWidget {
  final bool isLoggedIn;
  const ShreeElectricalsApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: appPrimary,
      brightness: Brightness.light,
      surface: appSurface,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shree Electricals',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: appBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: appSurface,
          foregroundColor: appTextPrimary,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: appTextPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          iconTheme: IconThemeData(color: appTextPrimary),
        ),
        cardTheme: CardThemeData(
          color: appSurface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: appBorder),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: appSurface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: appBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: appBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: appPrimary, width: 1.6),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: appRed),
          ),
          labelStyle: const TextStyle(color: appTextSecondary, fontSize: 14),
          hintStyle: const TextStyle(color: appTextSecondary, fontSize: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: appPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: appSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: appBorder,
          thickness: 1,
          space: 1,
        ),
        pageTransitionsTheme:PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),
      home: isLoggedIn ? const ShreeDashboardScreen() : const LoginScreen(),
    );
  }
}
