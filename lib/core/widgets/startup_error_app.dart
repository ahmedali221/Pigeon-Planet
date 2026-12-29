import 'package:flutter/material.dart';

/// Shown instead of a blank (black) Flutter surface when a critical startup
/// step throws before the real app can run. Both languages are hard-coded on
/// purpose: localisation is not guaranteed to be initialised at this point.
class StartupErrorApp extends StatelessWidget {
  final VoidCallback onRetry;

  const StartupErrorApp({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 56,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذّر تشغيل التطبيق',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'The app could not start',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('إعادة المحاولة / Retry'),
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
