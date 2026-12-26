import 'dart:ui';

import 'noto_gallery.dart';
import 'noto_pets.dart';
import 'noto_skins.dart';
import 'noto_store.dart';

/// Pontos para chegar em cada forma. Um ponto por palavra nova escrita com
/// o tema do pet, e [habitPoints] por hábito marcado.
const petStageGoals = [0, 200, 1000, 3000];
const petStageNames = ['Primeira forma', 'Crescido', 'Radiante', 'Lendário'];
const habitPoints = 10;

int petStageFor(int points) {
  var stage = 0;
  for (var i = 1; i < petStageGoals.length; i++) {
    if (points >= petStageGoals[i]) stage = i;
  }
  return stage;
}

final _kinds = <String, int>{
  for (final entry in themeGroups.entries)
    for (final name in entry.value) name: _wingKinds[entry.key] ?? 5,
};

/// Família de asas de cada categoria: 0 coração, 1 folha, 2 nuvem, 3 pena,
/// 4 pixel, 5 lisa e 6 festa.
const _wingKinds = {
  'Fofos': 0,
  'Comidinhas': 0,
  'Natureza': 1,
  'Mar': 1,
  'Céu e clima': 2,
  'Espaço e ciência': 2,
  'Pelo mundo': 3,
  'Lugares': 3,
  'Fantasia': 3,
  'Jogos e esportes': 4,
  'Arte e música': 6,
  'Retrô e código': 4,
  'Simples': 5,
  'Festas': 6,
};

/// Como desenhar o pet do tema [skin] na forma [stage].
PetForm petFormOf(NotoSkin skin, int stage) {
  final (x, y, headed) = petTopOf(skin.name);
  return (
    stage: stage,
    kind: _kinds[skin.name] ?? 5,
    accent: skin.palette?.accent ?? const Color(0xFF8B6CFF),
    top: Offset(x, y),
    headed: headed,
  );
}

extension PetEvolution on AppStore {
  int petPointsOf(NotoSkin skin) => petPoints[skin.name] ?? 0;

  /// Forma mais alta que o pet já alcançou.
  int petReachedOf(NotoSkin skin) => petStageFor(petPointsOf(skin));

  /// Forma à mostra: a mais alta, ou outra já alcançada que a pessoa escolheu.
  int petStageOf(NotoSkin skin) {
    final reached = petReachedOf(skin);
    final picked = petForms[skin.name];
    return picked == null || picked > reached ? reached : picked;
  }

  /// Escolher a mais alta volta a acompanhar as próximas evoluções.
  void pickPetForm(NotoSkin skin, int stage) {
    if (stage >= petReachedOf(skin)) {
      petForms.remove(skin.name);
    } else {
      petForms[skin.name] = stage;
    }
    save();
  }
}
