import 'package:flutter/material.dart';

import 'noto_evolution.dart';
import 'noto_gallery.dart';
import 'noto_pets.dart';
import 'noto_skins.dart';
import 'noto_store.dart';

/// Nome de batismo de cada pet, pelo tema. A pessoa pode trocar qualquer um
/// segurando o pet ou em Ajustes > Aparência.
const petNicknames = <String, String>{
  'Padrão': 'Fiapo',
  'Pixelada': 'Bitoca',
  'Game Boy': 'Pilhinha',
  'Terminal': 'Sudorico',
  'Neon': 'Fluorentino',
  'Brutalista': 'Betoneiro',
  'Caderno': 'Rabisco',
  'Bolha': 'Inflávio',
  'Oceano': 'Tentaculino',
  'Pôr do Sol': 'Rosemary',
  'Floresta': 'Cenourinha',
  'Espaço': 'Zé do Além',
  'Noite Estrelada': 'Insônia',
  'Meia-noite': 'Vampirelo',
  'Chiclete': 'Chicletino',
  'Código': 'Bugzilda',
  'Lavanda': 'Zumbelina',
  'Café': 'Robisnelson',
  'Menta': 'Hortelino',
  'Cidade': 'Seu Pombo',
  'Gelo': 'Picolino',
  'Grafite': 'Lapiseu',
  'Limão': 'Azedinho',
  'Vulcão': 'Faísca',
  'Aurora Boreal': 'Uivaldo',
  'Deserto': 'Bolota',
  'Sakura': 'Bambuzete',
  'Chuva': 'Pingo',
  'Inverno': 'Friorento',
  'Outono': 'Nozinho',
  'Praia': 'Siricleide',
  'Pântano': 'Sapoléo',
  'Balões': 'Trombélio',
  'Neutra': 'Caramelo',
  'Natal': 'Renata',
  'Festa Junina': 'Galdino',
  'Jardim': 'Casquinho',
  'Cogumelos': 'Espetinho',
  'Savana': 'Jubileu',
  'Vinil': 'Soneca',
  'Mapa do Tesouro': 'Capitão Louro',
  'Origami': 'Dobradinha',
  'Jurássico': 'Rexinaldo',
  'Relojoaria': 'Ticotaco',
  'Biblioteca': 'Dona Página',
  'Trem': 'Maquinildo',
  'Zen': 'Calmira',
  'Gatinhos': 'Caixote',
  'Sorveteria': 'Mimosa',
  'Laboratório': 'Axolino',
  'Arco-íris': 'Purpurina',
  'Cinema': 'Pipoco',
  'Fazenda': 'Lãzinha',
  'Abissal': 'Lampião',
  'Acampamento': 'Marshmélio',
  'Estádio': 'Pulão',
  'Padaria': 'Hipólito',
  'Brinquedos': 'Pescocilda',
  'Piquenique': 'Fortunata',
  'Amazônia': 'Devagarildo',
  'Girassol': 'Zunzum',
  'Tempestade': 'Trovoada',
  'Nas Nuvens': 'Gansolfo',
  'Farol': 'Focália',
  'Faroeste': 'Trotão',
  'Área de Trabalho': 'Quacksom',
  'Fita Cassete': 'Lemurildo',
  'Papel Kraft': 'Roedson',
  'Quadro-negro': 'Professora Lhanda',
  'Carnaval': 'Pavonildo',
  'Aniversário': 'Miquelino',
  'Chá da Tarde': 'Biscoito',
  'Tricô': 'Novelina',
  'Algodão-doce': 'Algodina',
  'Cachoeira': 'Lontrílio',
  'Bambuzal': 'Bambuíno',
  'Recife': 'Cavalcoral',
  'Eclipse': 'Luzimara',
  'Meteoros': 'Desejildo',
  'Neblina': 'Garçolina',
  'Museu': 'Monalindo',
  'Feira Livre': 'Quatirico',
  'Castelo': 'Dom Bodão',
  'Fliperama': 'Fretado',
  'TV de Tubo': 'Ornitelo',
  'Circuito': 'Teiobaldo',
  'Mármore': 'Cisnélia',
  'Cortiça': 'Toc-Toc',
  'Jeans': 'Bainhildo',
  'Lanternas': 'Carpídia',
  'Páscoa': 'Ovídia',
  'Ano Novo': 'Lumilson',
  'Pelúcia': 'Costurildo',
  'Soninho': 'Cochilácio',
  'Sushi': 'Sashimiro',
  'Pizzaria': 'Calabreso',
  'Melancia': 'Semenildo',
  'Chocolate': 'Cacauzino',
  'Hamburgueria': 'Buldoguinho',
  'Churrasco': 'Picanhildo',
  'Caverna': 'Pedregulhaldo',
  'Horta': 'Nabucodonabo',
  'Colmeia': 'Lambuzildo',
  'Tulipas': 'Asaflora',
  'Submarino': 'Baleiúde',
  'Navio Pirata': 'Gaivotão',
  'Atlântida': 'Arraiana',
  'Iceberg': 'Narvildo',
  'Surfe': 'Parafinho',
  'Furacão': 'Rodopião',
  'Amanhecer': 'Bentevildo',
  'Pipas': 'Rabiolinha',
  'Marte': 'Marcielo',
  'Saturno': 'Anelina',
  'Buraco Negro': 'Singularildo',
  'Constelações': 'Astrolince',
  'Microscópio': 'Tardigracho',
  'Egito': 'Cleonaja',
  'Veneza': 'Gondolino',
  'Grécia': 'Zorbinha',
  'Rio de Janeiro': 'Coquinildo',
  'Sertão': 'Calangueiro',
  'Marrocos': 'Corcovildo',
  'Tóquio': 'Lamenzito',
  'Metrô': 'Minhocarlos',
  'Aeroporto': 'Malaquias',
  'Lavanderia': 'Centrifúgio',
  'Fadas': 'Purpurilda',
  'Magia': 'Abracadálio',
  'Sereia': 'Marelinda',
  'Ilhas Flutuantes': 'Brasilda',
  'Labirinto': 'Perdidáurio',
  'Xadrez': 'Xequematilde',
  'Baralho': 'Copasildo',
  'Basquete': 'Cestrudes',
  'Skate': 'Manobrildo',
  'Corrida': 'Turbolino',
  'Aquarela': 'Pincelina',
  'Piano': 'Sonatino',
  'Rock': 'Metalosta',
  'Vitral': 'Mosaiquildo',
  'Olaria': 'Argilson',
  'Circo': 'Picadeirildo',
  'Synthwave': 'Neonça',
  'Polaroid': 'Flashildo',
  'Máquina de Escrever': 'Datilógrafa',
  'Planta Técnica': 'Arquibaldo',
  'Madeira': 'Serrildo',
  'Azulejo': 'Azulina',
  'Breu': 'Penumbrino',
};

/// Tamanho máximo do nome, para caber no balãozinho.
const petNameLimit = 20;

extension PetNames on AppStore {
  /// Nome do pet de um tema: o que a pessoa deu ou o de batismo.
  String petNameOf(NotoSkin skin) {
    final own = petNames[skin.name]?.trim() ?? '';
    return own.isNotEmpty ? own : petNicknames[skin.name] ?? petFor(skin).name;
  }

  /// Nome vazio, ou igual ao de batismo, volta ao original.
  void renamePet(NotoSkin skin, String name) {
    final clean = name.trim();
    if (clean.isEmpty || clean == petNicknames[skin.name]) {
      petNames.remove(skin.name);
    } else {
      petNames[skin.name] = clean.characters.take(petNameLimit).toString();
    }
    save();
  }
}

/// Janela para trocar o nome do pet do tema [skin].
Future<void> askPetName(
  BuildContext context,
  AppStore store,
  NotoSkin skin,
) async {
  final original = petNicknames[skin.name] ?? '';
  var value = store.petNameOf(skin);
  final picked = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Nome do pet'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PetThumb(skin: skin, size: 92, stage: store.petStageOf(skin)),
            const SizedBox(height: 4),
            Text('${petFor(skin).name} do tema ${skin.name}'),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: value,
              autofocus: true,
              maxLength: petNameLimit,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: 'Nome', hintText: original),
              onChanged: (text) => value = text,
              onFieldSubmitted: (text) => Navigator.pop(ctx, text),
            ),
          ],
        ),
      ),
      actions: [
        if (store.petNames.containsKey(skin.name))
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text('Voltar a $original'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, value),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
  if (picked != null) store.renamePet(skin, picked);
}
