import 'package:flutter/material.dart';

import 'noto_evolution.dart';
import 'noto_extras.dart';
import 'noto_gallery.dart';
import 'noto_mascot.dart';
import 'noto_pet_names.dart';
import 'noto_pets.dart';
import 'noto_skins.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tiles.dart';

/// As quatro formas do pet, quanto falta para a próxima e os outros pets
/// que já cresceram.
class EvolutionPage extends StatefulWidget {
  const EvolutionPage({super.key, required this.store, required this.skin});
  final AppStore store;
  final NotoSkin skin;

  @override
  State<EvolutionPage> createState() => _EvolutionPageState();
}

class _EvolutionPageState extends State<EvolutionPage> {
  @override
  Widget build(BuildContext context) {
    final store = widget.store, skin = widget.skin;
    final cs = Theme.of(context).colorScheme;
    final points = store.petPointsOf(skin);
    final reached = store.petReachedOf(skin), shown = store.petStageOf(skin);
    final name = store.petNameOf(skin);
    final last = reached == petStageGoals.length - 1;
    final from = petStageGoals[reached];
    final goal = last ? from : petStageGoals[reached + 1];
    final others = [
      for (final other in NotoSkin.all)
        if (other.name != skin.name && store.petPointsOf(other) > 0) other,
    ]..sort((a, b) => store.petPointsOf(b).compareTo(store.petPointsOf(a)));
    return Scaffold(
      appBar: AppBar(title: Text('Evolução de $name')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 26),
              child: NotoMascot(
                key: ValueKey(shown),
                skin: skin,
                style: store.mascotStyle,
                size: 148,
                name: name,
                stage: shown,
                greets: true,
              ),
            ),
          ),
          Text(
            petStageNames[shown],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          if (!last)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (points - from) / (goal - from),
                minHeight: 10,
                backgroundColor: cs.primary.withValues(alpha: .18),
                semanticsLabel: 'Progresso até ${petStageNames[reached + 1]}',
              ),
            ),
          const SizedBox(height: 8),
          Text(
            last
                ? 'Chegou na última forma, com $points pontos.'
                : 'Faltam ${goal - points} pontos para ${petStageNames[reached + 1]}.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Cada palavra escrita com o tema ${skin.name} vale 1 ponto. '
            'Cada hábito marcado com ele vale $habitPoints.',
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 22),
          const SectionTitle('Formas'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .98 / notoTextGrowth(context).clamp(1.0, 1.7),
            children: [
              for (var i = 0; i < petStageCount; i++) _form(i, reached, shown, cs),
            ],
          ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionTitle('Outros pets que já cresceram'),
            for (final other in others)
              NotoListTile(
                leading: SizedBox.square(
                  dimension: 46,
                  child: PetThumb(skin: other, size: 46, stage: store.petStageOf(other)),
                ),
                title: Text(store.petNameOf(other)),
                subtitle: Text(
                  '${other.name}: ${petStageNames[store.petReachedOf(other)]}, ${store.petPointsOf(other)} pontos',
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => EvolutionPage(store: store, skin: other)),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _form(int stage, int reached, int shown, ColorScheme cs) {
    final open = stage <= reached, on = stage == shown;
    Widget pet = PetThumb(skin: widget.skin, size: 78, stage: stage);
    // Forma que ainda não chegou: só a silhueta, para dar curiosidade.
    if (!open) {
      pet = ColorFiltered(
        colorFilter: ColorFilter.mode(cs.onSurface.withValues(alpha: .38), BlendMode.srcIn),
        child: Padding(padding: const EdgeInsets.all(10), child: pet),
      );
    } else {
      pet = Padding(padding: const EdgeInsets.all(10), child: pet);
    }
    return Semantics(
      button: open,
      selected: on,
      label: '${petStageNames[stage]}, '
          '${on ? 'à mostra' : open ? 'toque para usar' : 'chega com ${petStageGoals[stage]} pontos'}',
      excludeSemantics: true,
      onTap: open ? () => _pick(stage) : null,
      child: NotoPanel(
        selected: on,
        onTap: open ? () => _pick(stage) : null,
        padding: const EdgeInsets.all(8),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                pet,
                Text(petStageNames[stage], style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  on ? 'À mostra' : open ? 'Usar esta' : '${petStageGoals[stage]} pontos',
                  style: TextStyle(fontSize: 12.5, color: on ? cs.primary : cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pick(int stage) {
    NotoHaptics.lightImpact();
    setState(() => widget.store.pickPetForm(widget.skin, stage));
  }
}
