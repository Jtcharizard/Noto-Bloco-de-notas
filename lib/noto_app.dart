import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'noto_extras.dart';
import 'noto_home.dart';
import 'noto_opening.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tutorial.dart';
import 'noto_vault.dart';

final notoNavigatorKey = GlobalKey<NavigatorState>();

class NotoApp extends StatefulWidget {
  const NotoApp({super.key});

  @override
  State<NotoApp> createState() => _NotoAppState();
}

class _NotoAppState extends State<NotoApp> with WidgetsBindingObserver {
  final store = AppStore();
  DateTime? _leftAt;
  Object? _loadError;
  bool _slow = false;
  Timer? _slowTimer;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(
      const Duration(minutes: 1),
      (_) => store.checkDayPeriod(),
    );
    _load();
  }

  /// Lê as notas. Se der erro ou demorar demais, mostra uma tela clara
  /// em vez de ficar carregando para sempre.
  Future<void> _load() async {
    setState(() {
      _loadError = null;
      _slow = false;
    });
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 6), () {
      if (mounted && !store.loaded && _loadError == null) {
        setState(() => _slow = true);
      }
    });
    try {
      await store.load().timeout(const Duration(seconds: 25));
      await store.applyPopupEdits();
    } catch (error) {
      if (mounted) setState(() => _loadError = error);
    } finally {
      _slowTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Com o cofre aberto, sair do app por mais de 30 segundos bloqueia de novo.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _leftAt ??= DateTime.now();
      store.refreshOpenPopups();
    } else if (state == AppLifecycleState.resumed) {
      store.checkDayPeriod();
      store.applyPopupEdits();
      store.runDailyResets();
      final left = _leftAt;
      _leftAt = null;
      if (left != null &&
          DateTime.now().difference(left).inSeconds >= store.vaultLockSeconds) {
        store.requestVaultLock();
      }
    }
  }

  MediaQueryData _accessible(MediaQueryData data) {
    NotoHaptics.on = store.haptics;
    final scale = AppStore.uiTextScales[store.uiTextSize];
    return data.copyWith(
      textScaler: scale == 1 ? null : _BoostTextScaler(data.textScaler, scale),
      boldText: data.boldText || store.boldText,
      highContrast: data.highContrast || store.highContrast,
      disableAnimations: data.disableAnimations || store.reduceMotion,
    );
  }

  void _leaveVault() {
    notoNavigatorKey.currentState?.popUntil((route) => route.isFirst);
    store.releaseVaultLock();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, __) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Noto',
      // Calendário, copiar e colar e leitor de tela em português.
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      navigatorKey: notoNavigatorKey,
      builder: (context, child) => MediaQuery(
        // Acessibilidade: os ajustes do Noto somam com os do Android, nunca
        // desligam o que a pessoa já escolheu no sistema.
        data: _accessible(MediaQuery.of(context)),
        child: Stack(
        children: [
          // A barra de navegação do Android acompanha a cor da skin.
          Builder(
            builder: (context) {
              final theme = Theme.of(context);
              final light = theme.brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark;
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: light,
                  statusBarBrightness: theme.brightness,
                  systemNavigationBarColor: theme.colorScheme.surface,
                  systemNavigationBarIconBrightness: light,
                ),
                child: NotoSafeFrame(child: child ?? const SizedBox()),
              );
            },
          ),
          if (store.vaultLockRequested && store.vaultScreensOpen > 0)
            Positioned.fill(
              // Overlay próprio: o campo de senha precisa de um para funcionar
              // aqui, acima das telas do app.
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (_) =>
                        VaultLockScreen(store: store, onLeave: _leaveVault),
                  ),
                ],
              ),
            ),
        ],
      ),
      ),
      // Um tema só: o da skin. A skin decide o claro/escuro pela
      // paleta dela (pal.dark), então não há mais tema claro/escuro
      // para escolher — o seletor saiu dos Ajustes em 4.6.3.
      theme: notoTheme(store, Brightness.light),
      home: _loadError != null
          ? _LoadProblem(error: _loadError!, onRetry: _load)
          : !store.loaded
          ? Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    if (_slow) ...[
                      const SizedBox(height: 18),
                      const Text('Abrindo suas notas…'),
                    ],
                  ],
                ),
              ),
            )
          : store.onboardingDone
          ? NotoOpening(
              store: store,
              child: GlobalWallpaper(
                store: store,
                child: HomeShell(store: store),
              ),
            )
          : TutorialPage(
              onName: (value) => store.userName = value,
              onDone: () {
                store.onboardingDone = true;
                store.save();
              },
            ),
    ),
  );
}

/// Escala o texto do sistema por [factor], mantendo o ajuste de quem usa.
class _BoostTextScaler extends TextScaler {
  const _BoostTextScaler(this.base, this.factor);
  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  // Iguais quando a conta é a mesma: sem isso, o app inteiro se refazia a
  // cada atualização, mesmo sem mudar o tamanho.
  @override
  bool operator ==(Object other) =>
      other is _BoostTextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);

  @override
  double get textScaleFactor => base.textScaleFactor * factor;
}

class _LoadProblem extends StatelessWidget {
  const _LoadProblem({required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final details = error.toString();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 52, color: cs.error),
                const SizedBox(height: 14),
                Text(
                  'Não consegui abrir as notas',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Suas notas continuam guardadas no celular; nada foi apagado. '
                  'Tente de novo. Se continuar, copie os detalhes e envie para quem '
                  'cuida do app.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton(onPressed: onRetry, child: const Text('Tentar de novo')),
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: details));
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      const SnackBar(duration: Duration(seconds: 2), content: Text('Detalhes copiados')),
                    );
                  },
                  child: const Text('Copiar detalhes'),
                ),
                const SizedBox(height: 8),
                Text(
                  details.length > 400 ? '${details.substring(0, 400)}…' : details,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSurface.withValues(alpha: .55),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
