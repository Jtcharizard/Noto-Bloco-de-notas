import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'noto_evolution.dart';
import 'noto_extras.dart';
import 'noto_mascot.dart';
import 'noto_models.dart';
import 'noto_pet_names.dart';
import 'noto_skins.dart';
import 'noto_store.dart';

/// Surpresas escondidas do Noto. Nenhuma delas muda, cria ou apaga nota, e
/// todas respeitam o "menos movimento".

/// Perguntas que a busca da tela inicial responde quando nenhuma nota bate.
enum SearchSecret { coin, dice, answer }

const _searchSecrets = {
  'cara ou coroa': SearchSecret.coin,
  'moeda': SearchSecret.coin,
  'dado': SearchSecret.dice,
  'rolar dado': SearchSecret.dice,
  'jogar dado': SearchSecret.dice,
  '42': SearchSecret.answer,
};

SearchSecret? searchSecretFor(String query) => _searchSecrets[
    foldForSearch(query).replaceAll(RegExp(r'[?!.]'), '').trim()];

/// Se o que acabou de ser escrito termina com o nome do pet.
bool callsPet(String textBeforeCursor, String petName) {
  final name = foldForSearch(petName.trim());
  if (name.length < 2) return false;
  final start = math.max(0, textBeforeCursor.length - name.length - 1);
  final tail = foldForSearch(textBeforeCursor.substring(start));
  if (!tail.endsWith(name)) return false;
  // "Teobaldo" não chama o "Aldo": antes do nome vem espaço ou o começo.
  return tail.length == name.length ||
      !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(tail[0]);
}

/// Resposta de uma pergunta secreta, no lugar do "nada encontrado".
class SecretAnswer extends StatefulWidget {
  const SecretAnswer({super.key, required this.secret});

  final SearchSecret secret;

  @override
  State<SecretAnswer> createState() => _SecretAnswerState();
}

class _SecretAnswerState extends State<SecretAnswer> {
  final _random = math.Random();
  late int _roll = _random.nextInt(60);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final side = _roll % 6 + 1;
    final (icon, text, again) = switch (widget.secret) {
      SearchSecret.coin => (
          Icons.paid_rounded,
          _roll.isEven ? 'Deu cara!' : 'Deu coroa!',
          'Jogar de novo',
        ),
      SearchSecret.dice => (
          Icons.casino_rounded,
          'Saiu $side!',
          'Rolar de novo',
        ),
      SearchSecret.answer => (
          Icons.auto_awesome_rounded,
          'A resposta está certa. Falta lembrar qual era a pergunta.',
          null,
        ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 52, color: cs.primary),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (again != null) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              NotoHaptics.lightImpact();
              setState(() => _roll = _random.nextInt(60));
            },
            icon: const Icon(Icons.refresh_rounded),
            label: Text(again),
          ),
        ],
      ],
    );
  }
}

/// Ícone do "Sobre o Noto": sete toques chamam todos os pets.
class SecretIcon extends StatefulWidget {
  const SecretIcon({super.key, required this.child, required this.onFound});

  final Widget child;
  final VoidCallback onFound;

  @override
  State<SecretIcon> createState() => _SecretIconState();
}

class _SecretIconState extends State<SecretIcon> {
  int _taps = 0;

  void _tap() {
    _taps++;
    if (_taps < 7) return;
    _taps = 0;
    NotoHaptics.mediumImpact();
    widget.onFound();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'Ícone do Noto',
        onTap: _tap,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _tap,
          child: widget.child,
        ),
      );
}

/// Todos os pets juntos, cada um com o nome dele. Toque para brincar.
class PetReunionPage extends StatelessWidget {
  const PetReunionPage({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    return Scaffold(
      appBar: AppBar(title: const Text('Reunião dos pets')),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Text(
                  'Você achou a turma toda: ${NotoSkin.all.length} pets. '
                  'Toque em cada um para ver a brincadeira.',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 124 * scale.clamp(1.0, 1.6),
                  mainAxisExtent: 104 + 40 * scale,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: NotoSkin.all.length,
                itemBuilder: (_, index) {
                  final skin = NotoSkin.all[index];
                  return Column(
                    children: [
                      NotoMascot(
                        skin: skin,
                        style: store.mascotStyle,
                        size: 92,
                        name: store.petNameOf(skin),
                        stage: store.petStageOf(skin),
                        greets: true,
                      ),
                      const SizedBox(height: 4),
                      // O leitor de tela já ouve o nome no próprio pet.
                      ExcludeSemantics(
                        child: Text(
                          store.petNameOf(skin),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
