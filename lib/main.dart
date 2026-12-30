import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'app/app.dart';
import 'calculation/astronomy/calculation_isolate.dart';
import 'core/theme/app_theme.dart';
import 'data/database/app_database.dart';
import 'data/datasources/ephemeris_asset_loader.dart';
import 'data/repositories/panchangam_repository.dart';
import 'features/panchangam/application/panchangam_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const _PanchangamBootstrapApp());
}

/// Bootstraps offline IANA `tzdata`, extracts & SHA-256 verifies NASA JPL
/// `de440s.bsp`, opens Drift SQLite, and spawns the background worker isolate
/// with zero main-thread jank.
class _PanchangamBootstrapApp extends StatefulWidget {
  const _PanchangamBootstrapApp();

  @override
  State<_PanchangamBootstrapApp> createState() =>
      _PanchangamBootstrapAppState();
}

class _PanchangamBootstrapAppState extends State<_PanchangamBootstrapApp> {
  PanchangamRepository? _repository;
  AppDatabase? _db;
  CalculationIsolate? _worker;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() => _error = null);
    try {
      tzdata.initializeTimeZones();
      final kernel = await EphemerisAssetLoader.loadKernel();
      final db = AppDatabase();
      final worker = await CalculationIsolate.spawn(
        de440sPath: kernel.filePath,
        de440sBytes: kernel.bytes,
      );
      final repo = PanchangamRepository(db: db, worker: worker);
      if (!mounted) {
        worker.dispose();
        await db.close();
        return;
      }
      setState(() {
        _db = db;
        _worker = worker;
        _repository = repo;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = e);
      }
    }
  }

  @override
  void dispose() {
    _worker?.dispose();
    _db?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = _repository;
    if (repo != null) {
      return ProviderScope(
        overrides: [
          panchangamRepositoryProvider.overrideWithValue(repo),
        ],
        child: const TeluguPanchangamApp(),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: PanchangamTheme.dark(),
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF121830),
                Color(0xFF28193B),
                Color(0xFF53233A),
              ],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: _error == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: PanchangamTheme.diyaGlow
                                  .withValues(alpha: 0.55),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: PanchangamTheme.diyaGlow
                                    .withValues(alpha: 0.28),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/icon/app_icon.png',
                              width: 78,
                              height: 78,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const CircleAvatar(
                                radius: 39,
                                backgroundColor: PanchangamTheme.kumkuma,
                                child: Text(
                                  'పం',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'తెలుగు పంచాంగం',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFDE6A8),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Initializing NASA JPL DE440s Ephemeris...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: PanchangamTheme.diyaGlow,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFFDE6A8),
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Ephemeris Initialization Failed',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_error',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _bootstrap,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
