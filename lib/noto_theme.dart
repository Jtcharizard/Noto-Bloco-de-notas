import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'noto_models.dart';
import 'noto_skins.dart';
import 'noto_store.dart';

class NotoPalette {
  // Neutros sem cor própria: o tom do app vem da cor de destaque escolhida.
  static const ink = Color(0xFF1A1A1F);
  static const paper = Color(0xFFF8F8FA);
  static const paperSoft = Color(0xFFFFFFFF);
}

/// [skinIndex] desenha o tema com outra skin sem trocar a do app: é o
/// que o editor faz quando a nota tem skin própria. Sem ele, vale a skin
/// do app e `NotoSkin.current` é atualizado, como antes.
ThemeData notoTheme(AppStore store, Brightness requested, {int? skinIndex}) {
  final skin = NotoSkin.all[NotoSkin.safeIndex(skinIndex ?? store.skin)];
  if (skinIndex == null) NotoSkin.current = skin;
  final pal = skin.palette;
  final brightness = pal == null
      ? requested
      : pal.dark
      ? Brightness.dark
      : Brightness.light;
  final userAccent =
      NotoAppearance.accents[NotoAppearance.safeAccentIndex(store.accent)]
          .color;
  // A cor escolhida em "Cor de destaque" vence sempre que o usuário já
  // escolheu uma (store.accentCustom). Até lá, a skin manda na cor — é o
  // padrão dela que aparece. A skin continua mandando em fundo, superfície,
  // texto, bordas, fonte e cantos; só o destaque (primary) troca de dono.
  final selectedAccent = store.accentCustom ? userAccent : (pal?.accent ?? userAccent);
  final dark = brightness == Brightness.dark;
  // Ajuste mínimo, só para legibilidade: no claro, só as cores muito
  // luminosas (amarelo, lima) escurecem 10%; no escuro, clareia 8%.
  // Vermelho (0xFFEF4444, luminância ~0.23) não é tocado em nenhum dos dois,
  // então aparece vermelho de verdade nos botões. Antes era 28% para preto
  // no claro e 18% para branco no escuro, e o vermelho virava outra cor.
  final accent = dark
      ? Color.lerp(selectedAccent, Colors.white, .08)!
      : selectedAccent.computeLuminance() > .55
      ? Color.lerp(selectedAccent, Colors.black, .10)!
      : selectedAccent;
  Color tint(Color base, double amount) =>
      Color.alphaBlend(accent.withValues(alpha: amount), base);
  // Preto puro vence a paleta da skin, não só o tema padrão: em qualquer
  // skin escura o fundo vira preto de verdade. Skin clara continua clara.
  final black = dark && store.pureBlack;
  final surface = black
      ? Colors.black
      : pal != null
      ? pal.surface
      : dark
      ? tint(const Color(0xFF121216), .05)
      : tint(NotoPalette.paper, .035);
  final raised = black
      ? const Color(0xFF0D0D0F)
      : pal != null
      ? pal.raised
      : dark
      ? tint(const Color(0xFF1D1D23), .08)
      : NotoPalette.paperSoft;
  final text = pal?.text ?? (dark ? const Color(0xFFF4F4F7) : NotoPalette.ink);
  final muted = pal?.muted ??
      (dark ? const Color(0xFFB4B4BE) : const Color(0xFF5E5E68));
  // Pixel e brutalista: bordas na cor do texto, bem marcadas.
  final line = pal != null
      ? pal.line
      : skin.hardShadow
      ? text.withValues(alpha: .85)
      : dark
      ? tint(const Color(0xFF34343C), .12)
      : tint(const Color(0xFFDCDCE2), .10);

  final generated = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  );
  final scheme = generated.copyWith(
    primary: accent,
    onPrimary: accent.computeLuminance() > .179 ? Colors.black : Colors.white,
    surface: surface,
    onSurface: text,
    outline: muted,
    outlineVariant: line,
    surfaceContainerLowest: surface,
    surfaceContainerLow: surface,
    surfaceContainer: raised,
    surfaceContainerHigh: raised,
    surfaceContainerHighest: Color.alphaBlend(
      accent.withValues(alpha: .08),
      raised,
    ),
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: skin.font ?? NotoAppearance.familyAt(store.font),
  );

  return base.copyWith(
    scaffoldBackgroundColor: surface,
    canvasColor: surface,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: text,
      titleTextStyle: TextStyle(
        color: text,
        fontSize: 21,
        fontWeight: FontWeight.w800,
        letterSpacing: -.4,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: skinRadiusFor(skin, 10),
        side: BorderSide(color: line, width: skin.border),
      ),
    ),
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      hintStyle: TextStyle(color: muted),
      labelStyle: TextStyle(color: muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
      border: UnderlineInputBorder(borderSide: BorderSide(color: line)),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: line)),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: accent, width: 1.6),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.transparent,
      selectedColor: accent.withValues(alpha: .10),
      side: BorderSide(color: line, width: skin.border),
      shape: RoundedRectangleBorder(borderRadius: skinRadiusFor(skin, 7)),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      labelStyle: TextStyle(
        color: text,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
    // Controles de seleção seguem a cor de destaque escolhida, em vez de
    // depender só dos padrões do Material: checkbox, rádio, switch, slider
    // e barra de progresso ficam vermelhos quando o destaque é vermelho.
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : null,
      ),
      checkColor: WidgetStateProperty.all(scheme.onPrimary),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : null,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? scheme.onPrimary : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : null,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: accent,
      thumbColor: accent,
      inactiveTrackColor: accent.withValues(alpha: .25),
      valueIndicatorColor: accent,
      valueIndicatorTextStyle: TextStyle(color: scheme.onPrimary),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: skinRadiusFor(skin, 8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 1,
      foregroundColor: scheme.onPrimary,
      backgroundColor: accent,
      shape: RoundedRectangleBorder(borderRadius: skinRadiusFor(skin, 10)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: false,
      backgroundColor: raised,
      modalBackgroundColor: raised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: skinRadFor(skin, 14)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: raised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: skinRadiusFor(skin, 12)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xFFEAE3DB) : NotoPalette.ink,
      contentTextStyle: TextStyle(color: dark ? NotoPalette.ink : Colors.white),
      shape: RoundedRectangleBorder(borderRadius: skinRadiusFor(skin, 8)),
      // Toasts (SnackBars) dispensam arrastando para o lado, não para
      // baixo. Vale para todos os SnackBars do app: nenhum deles define
      // a direção, então todos usam a do tema.
      dismissDirection: DismissDirection.horizontal,
    ),
  );
}

ImageProvider? noteWallpaper(Note note) {
  final custom = note.customWallpaper;
  if (custom != null && FileCache.exists(custom)) {
    return FileImage(File(custom));
  }
  if (note.wallpaper > 0 &&
      note.wallpaper < NotoAppearance.wallpaperPaths.length) {
    return AssetImage(NotoAppearance.wallpaperPaths[note.wallpaper]);
  }
  return null;
}

class GlobalWallpaper extends StatelessWidget {
  const GlobalWallpaper({super.key, required this.store, required this.child});

  final AppStore store;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final custom = store.customWallpaper;
    final file = custom == null ? null : File(custom);
    final hasCustom = file != null && FileCache.exists(custom);
    final hasBuiltIn =
        store.wallpaper > 0 &&
        store.wallpaper < NotoAppearance.wallpaperPaths.length;
    if (!hasCustom && !hasBuiltIn) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: store.wallpaperBlur,
            sigmaY: store.wallpaperBlur,
          ),
          child: hasCustom
              ? Image.file(file, fit: BoxFit.cover)
              : Image.asset(
                  NotoAppearance.wallpaperPaths[store.wallpaper],
                  fit: BoxFit.cover,
                ),
        ),
        ColoredBox(
          color: NotoPalette.ink.withValues(alpha: store.wallpaperDarkness),
        ),
        child,
      ],
    );
  }
}

class NotoMark extends StatelessWidget {
  const NotoMark({super.key, this.size = 38});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/noto_mark.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Noto',
    );
  }
}

class NotoSurface extends StatelessWidget {
  const NotoSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.outlineVariant;
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: .62),
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class NotoTile extends StatelessWidget {
  const NotoTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor ?? cs.onSurface.withValues(alpha: .70),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: .58),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: cs.onSurface.withValues(alpha: .38),
              ),
          ],
        ),
      ),
    );
  }
}

/// Reserves system navigation space for every route, including modal sheets.
class NotoSafeFrame extends StatelessWidget {
  const NotoSafeFrame({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      maintainBottomViewPadding: true,
      child: Padding(padding: const EdgeInsets.only(bottom: 12), child: child),
    ),
  );
}


/// Abertura suave das notas: aparece crescendo um pouco, sem o deslize lateral.
Route<T> notoRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 280),
  reverseTransitionDuration: const Duration(milliseconds: 200),
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, animation, __, child) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: .94, end: 1).animate(curved),
        child: child,
      ),
    );
  },
);
