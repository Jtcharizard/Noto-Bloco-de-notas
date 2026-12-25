import 'package:flutter/material.dart';

import 'noto_extras.dart';
import 'noto_skins.dart';
import 'noto_theme.dart';

/// Peças dos menus (4.12.4). Todo item de menu do Noto sai do [NotoListTile]:
/// Ajustes, folhas, seletores, interruptores e listas. Margem, borda, ícone
/// e letra ficam decididos aqui, num lugar só, e a skin entra pelo tema.

/// Skin que desenha a tela, guardada no tema. Dentro de uma nota com skin
/// própria é a dela; fora, a do app.
class NotoSkinTheme extends ThemeExtension<NotoSkinTheme> {
  const NotoSkinTheme(this.skin, {this.roomy = false, this.plain = false});

  final NotoSkin skin;

  /// Acessibilidade: texto mais espaçado.
  final bool roomy;

  /// Acessibilidade: sem cena atrás do texto.
  final bool plain;

  static NotoSkin of(BuildContext context) =>
      Theme.of(context).extension<NotoSkinTheme>()?.skin ?? NotoSkin.current;

  static bool roomyOf(BuildContext context) =>
      Theme.of(context).extension<NotoSkinTheme>()?.roomy ?? false;

  static bool plainOf(BuildContext context) =>
      Theme.of(context).extension<NotoSkinTheme>()?.plain ?? false;

  @override
  NotoSkinTheme copyWith({NotoSkin? skin, bool? roomy, bool? plain}) =>
      NotoSkinTheme(
        skin ?? this.skin,
        roomy: roomy ?? this.roomy,
        plain: plain ?? this.plain,
      );

  @override
  NotoSkinTheme lerp(NotoSkinTheme? other, double t) =>
      t < .5 ? this : other ?? this;
}

/// Quanto o texto cresceu em relação ao normal (1 = nada). Serve para o que
/// tem altura fixa crescer junto com a letra, em vez de cortar.
double notoTextGrowth(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  final spaced = NotoSkinTheme.roomyOf(context) ? 1.15 : 1.0;
  return scale * spaced < 1 ? 1 : scale * spaced;
}

/// Espaços do texto espaçado: letra .06 e palavra .16 do tamanho da fonte.
TextStyle notoRoomy(TextStyle style) {
  final size = style.fontSize ?? 14;
  return style.copyWith(
    letterSpacing: size * .06,
    wordSpacing: size * .16,
    height: (style.height ?? 1.3) < 1.5 ? 1.5 : style.height,
  );
}

/// Margem lateral das telas e folhas de menu.
const notoMenuMargin = 16.0;

/// Caixinha do ícone, igual em todos os menus.
class NotoIconBox extends StatelessWidget {
  const NotoIconBox({
    super.key,
    required this.child,
    this.color,
    this.size = 40,
  });

  final Widget child;

  /// Cor do ícone; sem ela, a do texto.
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: .09),
        borderRadius: skinRadiusFor(NotoSkinTheme.of(context), size * .28),
      ),
      child: IconTheme.merge(
        data: IconThemeData(size: size * .53, color: color ?? cs.onSurface),
        child: child,
      ),
    );
  }
}

/// Marca da opção escolhida: bolinha cheia com o check, ou só o aro quando
/// a opção pode ser escolhida e não está.
class NotoPickMark extends StatelessWidget {
  const NotoPickMark({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? cs.primary : null,
        border: selected
            ? null
            : Border.all(color: cs.onSurface.withValues(alpha: .38), width: 2),
      ),
      child: selected
          ? Icon(Icons.check_rounded, size: 16, color: cs.onPrimary)
          : null,
    );
  }
}

/// Cartão dos menus: fundo, borda e cantos da skin. Os itens são feitos
/// dele; sozinho, serve para blocos com chips ou controles deslizantes.
class NotoPanel extends StatelessWidget {
  const NotoPanel({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.danger = false,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool danger;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fill = notoButtonFill(cs);
    return Padding(
      // Metade do espaço em cima e metade embaixo: 8 entre dois cartões.
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: danger
            ? Color.alphaBlend(cs.error.withValues(alpha: .12), cs.surface)
            : selected
                ? Color.alphaBlend(cs.primary.withValues(alpha: .16), fill)
                : fill,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: skinRadiusFor(NotoSkinTheme.of(context), 14),
          side: BorderSide(
            color: danger
                ? cs.error.withValues(alpha: .40)
                : selected
                    ? cs.primary
                    : notoButtonLine(cs),
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Item de menu do Noto. Aceita os mesmos nomes do ListTile do Flutter.
class NotoListTile extends StatelessWidget {
  const NotoListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.iconColor,
    this.selected = false,
    this.danger = false,
    this.enabled = true,
    this.dense = false,
  });

  /// Ícone ou emoji ganham a caixinha; outros widgets entram como estão.
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;

  /// Sem ele, a opção [selected] mostra o check.
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? iconColor;
  final bool selected;

  /// Ação destrutiva, em vermelho.
  final bool danger;
  final bool enabled;

  /// Linha só de informação, mais baixa.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = danger ? cs.error : cs.onSurface;
    final lead = leading;
    final roomy = NotoSkinTheme.roomyOf(context);
    TextStyle spaced(TextStyle s) => roomy ? notoRoomy(s) : s;
    final end = trailing ??
        (selected ? const NotoPickMark(selected: true) : null);
    final tile = NotoPanel(
      onTap: enabled ? onTap : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      danger: danger,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: dense ? 8 : 11),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: dense ? 26 : 40),
        child: Row(
          children: [
            if (lead != null) ...[
              lead is Icon || lead is Text
                  ? NotoIconBox(
                      color: danger ? cs.error : iconColor,
                      child: lead,
                    )
                  : lead,
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DefaultTextStyle.merge(
                    style: spaced(theme.textTheme.bodyLarge!.copyWith(
                      fontSize: 15.5,
                      height: 1.25,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                      color: color,
                    )),
                    child: title,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    DefaultTextStyle.merge(
                      style: spaced(theme.textTheme.bodySmall!.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        letterSpacing: 0,
                        color: cs.onSurface.withValues(alpha: .72),
                      )),
                      child: subtitle!,
                    ),
                  ],
                ],
              ),
            ),
            if (end != null) ...[
              const SizedBox(width: 12),
              IconTheme.merge(
                data: IconThemeData(
                  size: 22,
                  color: cs.onSurface.withValues(alpha: .55),
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: cs.onSurface),
                  child: end,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return NotoTapScale(
      scale: .98,
      enabled: enabled && onTap != null,
      child: Semantics(
        button: onTap != null ? true : null,
        selected: selected ? true : null,
        child: enabled ? tile : Opacity(opacity: .65, child: tile),
      ),
    );
  }
}

/// Item com interruptor: a linha inteira liga e desliga.
class NotoSwitchTile extends StatelessWidget {
  const NotoSwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    this.secondary,
    required this.value,
    required this.onChanged,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final bool value;

  /// Null deixa o item apagado, sem resposta ao toque.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MergeSemantics(
      child: NotoListTile(
        leading: secondary,
        title: title,
        subtitle: subtitle,
        enabled: change != null,
        onTap: change == null ? null : () => change(!value),
        trailing: ExcludeFocus(
          child: Switch(
            value: value,
            onChanged: change,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }
}

/// Opção de uma lista em que só uma vale.
class NotoRadioTile<T> extends StatelessWidget {
  const NotoRadioTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.title,
    this.subtitle,
    required this.onChanged,
  });

  final T value;
  final T? groupValue;
  final Widget title;
  final Widget? subtitle;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final picked = value == groupValue;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: picked,
        child: NotoListTile(
          title: title,
          subtitle: subtitle,
          selected: picked,
          trailing: NotoPickMark(selected: picked),
          onTap: () => onChanged(value),
        ),
      ),
    );
  }
}

/// Título das folhas de menu, com a marca na cor de destaque.
class NotoSheetTitle extends StatelessWidget {
  const NotoSheetTitle(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 22,
            margin: const EdgeInsets.only(top: 3),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    height: 1.4,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.2,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      height: 1.35,
                      color: cs.onSurface.withValues(alpha: .72),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Corpo de uma folha de menu: título, margens e rolagem. Rola sozinha
/// quando não cabe (tela baixa, letra grande).
class NotoSheetBody extends StatelessWidget {
  const NotoSheetBody({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: NotoSheetMotion(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              notoMenuMargin,
              20,
              notoMenuMargin,
              20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NotoSheetTitle(title, subtitle: subtitle),
                ...children,
              ],
            ),
          ),
        ),
      );
}

/// Tela sem nada: diz o que apareceria ali e como chegar lá.
class NotoEmptyState extends StatelessWidget {
  const NotoEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                height: 1.45,
                color: theme.colorScheme.onSurface.withValues(alpha: .72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo de busca: fundo cheio e cantos da skin, para dar para ler por cima
/// das cenas animadas.
InputDecoration notoSearchDecoration(
  BuildContext context, {
  required String hint,
  Widget? prefix,
  Widget? suffix,
}) {
  final cs = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: skinRadiusFor(NotoSkinTheme.of(context), 16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: notoButtonFill(cs),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    prefixIcon: prefix,
    suffixIcon: suffix,
    border: border(notoButtonLine(cs), 1),
    enabledBorder: border(notoButtonLine(cs), 1),
    focusedBorder: border(cs.primary, 1.6),
  );
}

/// Item dos menus que abrem nos três pontinhos.
PopupMenuItem<T> notoMenuItem<T>({
  required T value,
  required IconData icon,
  required String label,
  bool danger = false,
  bool enabled = true,
}) =>
    PopupMenuItem<T>(
      value: value,
      enabled: enabled,
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Opacity(
        opacity: enabled ? 1 : .45,
        child: NotoMenuAction(icon: icon, label: label, danger: danger),
      ),
    );
