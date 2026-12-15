# Noto — Motion Reactive Scenes (handoff para revisão do Muse)

## Contexto

O objetivo desta alteração é fazer os **33 temas animados do Noto reagirem ao que a pessoa escreve na nota**. Não é adicionar decoração à interface: os elementos que já compõem cada cenário devem mudar de comportamento conforme a atividade de escrita e o conteúdo digitado.

## Direção de produto

- A escrita no título e no corpo da nota deve alimentar a reação do fundo.
- A atividade de digitação deve produzir uma intensidade contínua, com retorno gradual ao repouso quando a pessoa para.
- Palavras relacionadas ao cenário podem provocar uma reação mais forte.
- Cada cenário precisa traduzir a intensidade de forma própria, usando seus elementos existentes.
- Não adicionar bolinhas, partículas ou formas genéricas só para parecer animado.
- Preservar desempenho, acessibilidade e a opção de desativar fundos vivos.

## Exemplos esperados

- Chuva: aumentar ritmo/densidade da chuva e intensidade dos relâmpagos.
- Oceano: aumentar amplitude e energia das ondas.
- Floresta/outono/sakura: intensificar o balanço de folhas e pétalas.
- Aurora/neon: alterar brilho e pulsação dos elementos luminosos.
- Lava: intensificar o movimento/ brilho do fluxo.
- Temas abstratos: reagir à velocidade de digitação sem depender de palavras-chave.

## Áreas do projeto envolvidas na implementação anterior

- `lib/noto_editor.dart`: observar alterações no título e no corpo, alimentar a intensidade e detectar atividade de escrita.
- `lib/noto_scenes.dart`: traduzir a intensidade em mudanças visuais específicas por cenário.
- `lib/noto_vivo.dart`: mapear palavras-chave por tema e normalizar a comparação sem falsos positivos por fragmentos de palavras.
- `test/noto_v410_test.dart`: cobrir mapeamento dos 33 temas, gatilhos de palavras e comportamento de repouso/atividade.

## Revisão solicitada ao Muse

1. Inspecionar a implementação atual na branch de destino e comparar com esta especificação.
2. Implementar ou ajustar a reação nos 33 temas, sem substituir as cenas por efeitos genéricos.
3. Garantir que título e corpo acionem a reação, inclusive quando o texto é substituído por outro de mesmo comprimento.
4. Evitar gatilhos por substring acidental; comparar palavras normalizadas completas.
5. Garantir que a intensidade decaia suavemente e não deixe timers/listeners ativos após o editor ser descartado.
6. Revisar rebuilds, uso de `Ticker`/`AnimationController`, timers e `ValueNotifier` para evitar trabalho desnecessário.
7. Adicionar/ajustar testes automatizados para todos os 33 temas.
8. Executar `dart format`, `flutter analyze` e `flutter test`; corrigir qualquer falha antes de entregar ao workflow.

## Critérios de aceite

- Os 33 temas têm reação visual própria e perceptível à escrita.
- Não aparecem elementos decorativos novos sem função no cenário.
- O comportamento funciona no título e no corpo.
- Palavras-chave não disparam por coincidências parciais.
- Ao parar de escrever, cada cena retorna suavemente ao estado de repouso.
- Desativar fundos vivos interrompe as reações.
- Nenhuma funcionalidade existente do editor é removida.
- Análise estática e testes passam no ambiente Flutter.

> Nota de handoff: este PR contém a especificação de revisão. O código de implementação precisa ser aplicado/ajustado pelo Muse antes de ser promovido pelo workflow.
