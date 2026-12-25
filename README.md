<div align="center">
  <img src="assets/app_icon.png" width="128" alt="Ícone do Noto">

  # Noto

  **Um bloco de notas que combina com cada ideia.**

  Personalize cada nota com wallpapers, fontes e cores diferentes — tudo offline e direto no celular.

  [![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
  [![Android](https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white)](https://github.com/Jtcharizard/Noto-Bloco-de-notas/actions/workflows/gerar-apk.yml)
  [![Versão](https://img.shields.io/badge/versão-4.18.0-8B5CF6)](https://github.com/Jtcharizard/Noto-Bloco-de-notas)
  [![Build APK](https://github.com/Jtcharizard/Noto-Bloco-de-notas/actions/workflows/gerar-apk.yml/badge.svg)](https://github.com/Jtcharizard/Noto-Bloco-de-notas/actions/workflows/gerar-apk.yml)
</div>

---

## Sobre o projeto

O **Noto** é um aplicativo de anotações feito em Flutter com foco em liberdade visual. Em vez de todas as notas terem a mesma aparência, cada uma pode receber sua própria identidade.

O app funciona sem conta e sem internet. As notas e preferências ficam armazenadas localmente no aparelho.

## Principais recursos

- Criação, edição, pesquisa, duplicação, arquivamento e lixeira
- Exclusão com opção de desfazer
- Pastas, etiquetas, favoritos e notas fixadas no topo
- Visualização em grade ou lista
- Checklists marcáveis, reordenáveis e com indicador de progresso
- Lembretes com notificações
- Cartões de estudo, leitura em voz alta e meta de palavras
- Ritmo de escrita com dias seguidos, lembranças e buscas guardadas
- Gravação de áudio, hábitos e cofre com senha ou digital
- **92 temas**, cada um com pet animado que evolui, cena, transição de tela e abertura próprios
- Wallpaper individual para cada nota
- **20 wallpapers originais** incluídos no app
- Upload de imagens da galeria para a tela inicial ou para uma nota específica
- Ajustes de brilho e desfoque dos wallpapers
- Fontes, tamanhos e cores de texto personalizáveis
- Cores diferentes para cada nota
- Temas claro, escuro e automático
- Dois widgets para a tela inicial, com escolha da nota exibida
- Backup e restauração das notas, configurações e imagens
- Compartilhamento e exportação em TXT
- Apresentação inicial e tela Sobre
- Salvamento local e funcionamento totalmente offline

## Novidades da v4.18.0

- **Pets que evoluem:** todo pet tem três evoluções (Crescido, Radiante e Lendário), com enfeite, asas e coroa do estilo do tema. Ele cresce com as palavras que você escreve e com os hábitos que marca. Dá para voltar a uma forma anterior em Ajustes > Pet > Evolução do pet.
- **Gravar áudio na nota:** em Adicionar > Gravar áudio. Toca, pula para qualquer ponto, dá para dar nome e enviar.
- **Hábitos:** em Menu > Hábitos. Escolha os dias, marque com um toque e veja a sequência e o mês.
- **Cofre com a digital:** no ⋮ do cofre. A senha continua valendo.
- **Juntar notas refeito:** você escolhe a ordem, o título e se as originais vão para a lixeira. Antes as fotos, os estilos e os desenhos se perdiam. Dá para desfazer.
- **Dividir nota:** selecione um trecho e toque em Virar nota. Ele vira outra nota e deixa uma ligação no lugar.
- **Backup:** agora leva também as fotos do meio do texto, que ficavam de fora, e os áudios (o automático deixa os áudios de fora).
- **Listas de tarefas** mostram fotos, tabelas e códigos da nota.

## Novidades da v4.17.0

- **21 temas novos, três em cada categoria (agora são 92):** Chá da Tarde, Tricô, Algodão-doce, Cachoeira, Bambuzal, Recife, Eclipse, Meteoros, Neblina, Museu, Feira Livre, Castelo, Fliperama, TV de Tubo, Circuito, Mármore, Cortiça, Jeans, Lanternas, Páscoa e Ano Novo. Cada um com pet, cena, transição e marca de escrita próprios.
- **Pets pixelados refeitos:** mais definição, contorno limpo e todos os pixels do mesmo tamanho.
- **Ajustes:** o tema em uso no alto da tela é só uma vitrine. Para trocar, Ajustes > Aparência.
- **Acessibilidade:** os textos do Game Boy e do Chiclete estavam claros demais e agora passam do contraste mínimo, assim como os dos outros temas. Títulos e avisos da tela inicial ganharam fundo, botões pequenos cresceram e a barra de baixo não se atropela com letra grande.
- **Tudo em português:** calendário, copiar e colar, "Voltar" e as descrições do leitor de tela apareciam em inglês.
- **Surpresas:** tem umas coisinhas escondidas pelo app. Boa caça.

O que mudou nas versões anteriores está no [histórico](CHANGELOG.md).

## Galeria de wallpapers

<div align="center">
  <img src="assets/wallpapers/celestial_dragon.png" width="23%" alt="Dragão celestial">
  <img src="assets/wallpapers/neon_city.png" width="23%" alt="Cidade neon">
  <img src="assets/wallpapers/black_hole.png" width="23%" alt="Buraco negro">
  <img src="assets/wallpapers/crystal_kingdom.png" width="23%" alt="Reino de cristal">
</div>

<div align="center">
  <sub>Além desses, o app inclui natureza, estrelas, aurora, oceano, carros, pixel art e outros estilos.</sub>
</div>

## Tecnologias

| Tecnologia | Uso no projeto |
|---|---|
| Flutter e Dart | Interface e lógica do aplicativo |
| SharedPreferences | Persistência local das notas e configurações |
| Image Picker | Escolha de wallpapers pela galeria |
| File Picker | Importação dos arquivos de backup |
| Path Provider | Armazenamento das imagens importadas |
| Local Notifications | Lembretes das notas |
| Home Widget | Widgets para a tela inicial do Android |
| GitHub Actions | Compilação automática do APK |

## Baixar o APK

1. Abra a página de [versões](https://github.com/Jtcharizard/Noto-Bloco-de-notas/releases).
2. Baixe o `Noto-x.y.z.apk` da mais nova. Se o celular for antigo e ele não instalar, use o `celulares-antigos`.
3. Toque no arquivo para instalar.

> O Android pode pedir permissão para instalar aplicativos de fontes externas.

## Executar o projeto

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e um dispositivo Android ou emulador configurado.

```bash
git clone https://github.com/Jtcharizard/Noto-Bloco-de-notas.git
cd Noto-Bloco-de-notas
flutter create .
flutter pub get
flutter run
```

Para gerar um APK de produção:

```bash
flutter build apk --release
```

O arquivo será criado em `build/app/outputs/flutter-apk/app-release.apk`.

<div align="center">
  Desenvolvido por <a href="https://github.com/Jtcharizard">Jtcharizard</a> 🧡
</div>
