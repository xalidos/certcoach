import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/widgets/reward_toast.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (useFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  final prefs = await SharedPreferences.getInstance();
  final certId = prefs.getString(SelectedCertificationController.prefsKey);
  runApp(ProviderScope(
    overrides: [
      if (certId != null)
        initialCertificationIdProvider.overrideWithValue(certId),
    ],
    child: const CertCoachApp(),
  ));
}

// App-level messenger so reward toasts show on any route, including the
// root-level ones outside the bottom-nav shell (quiz, mock exam, ...).
final _messengerKey = GlobalKey<ScaffoldMessengerState>();

class CertCoachApp extends ConsumerWidget {
  const CertCoachApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    ref.listen(rewardEventsProvider, (_, events) {
      if (events.isEmpty) return;
      final messenger = _messengerKey.currentState;
      if (messenger != null) {
        for (final e in events) {
          messenger.showSnackBar(rewardSnackBar(e));
        }
      }
      ref.read(rewardEventsProvider.notifier).clear();
    });
    return MaterialApp.router(
      title: 'CertCoach',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      scaffoldMessengerKey: _messengerKey,
      routerConfig: router,
    );
  }
}
