import 'package:flutter/material.dart';

import 'noto_extras.dart';
import 'noto_models.dart';
import 'noto_skins.dart';
import 'noto_tiles.dart';
import 'noto_formatting.dart';
import 'noto_vivo.dart';

/// Editor de linhas que mistura texto comum e tarefas com caixa de marcar.
///
/// O conteúdo continua salvo como texto simples no [controller]
/// (`- [ ] tarefa` / `- [x] feita`), então nada muda no formato das notas.
class MixedContentEditor extends StatefulWidget {
  const MixedContentEditor({
    super.key,
    required this.controller,
    required this.onChanged,
    this.family,
    this.fontSize = 17,
    this.textColor,
    this.hideDone = false,
    this.onShowDone,
    this.onAllDone,
    this.roundChecks = false,
    this.showAddButtons = true,
    this.onEmptied,
    this.photos = const [],
    this.photoBuilder,
    this.onPhotos,
    this.footer,
  });

  /// Fotos da nota, na ordem dos marcadores do texto.
  final List<String> photos;
  final Widget Function(BuildContext context, String path)? photoBuilder;

  /// Ordem nova das fotos quando as linhas mudam de lugar.
  final ValueChanged<List<String>>? onPhotos;

  /// Vai depois da última linha (tabelas e códigos).
  final Widget? footer;

  /// Chamado ao apagar a última linha que sobrou.
  final VoidCallback? onEmptied;

  /// Botões "Texto" e "Tarefa" embaixo (somem com o teclado aberto).
  final bool showAddButtons;

  /// Caixas de marcar redondas.
  final bool roundChecks;

  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? family;
  final double fontSize;
  final Color? textColor;

  /// Esconde as tarefas já marcadas.
  final bool hideDone;
  final VoidCallback? onShowDone;

  /// Chamado quando a última tarefa da lista é marcada.
  final VoidCallback? onAllDone;

  @override
  State<MixedContentEditor> createState() => _MixedContentEditorState();
}

class _MixedLine {
  _MixedLine(
    String text, {
    this.task = false,
    this.checked = false,
    this.indent = 0,
  }) : controller = TextEditingController(text: text);

  final TextEditingController controller;
  final FocusNode focus = FocusNode();
  final Key key = UniqueKey();
  bool task;
  bool checked;

  /// Foto desta linha, quando ela é só uma foto.
  String? photo;

  /// Recuo de subtarefa (0 = tarefa principal).
  int indent;

  /// Já está avisando o editor quando ganha foco.
  bool tracked = false;

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _MixedContentEditorState extends State<MixedContentEditor> {
  final List<_MixedLine> lines = [];

  /// Linha em que a pessoa mexeu por último: só ela mostra X e ⋮
  /// (como no Keep). Não depende do foco, para o X não sumir no toque.
  _MixedLine? _active;

  static final RegExp _taskPattern = RegExp(
    r'^([ \t]*)(?:[-*]\s*)?\[([ xX])\]\s?(.*)$',
  );

  @override
  void initState() {
    super.initState();
    lines.addAll(widget.controller.text.split('\n').map(_parse));
    var next = 0;
    for (final line in lines) {
      final count = notoPhotoMarker.allMatches(line.controller.text).length;
      if (!line.task && line.controller.text.trim() == notoPhotoMarker && next < widget.photos.length) {
        line.photo = widget.photos[next];
      }
      next += count;
    }
    if (lines.isEmpty) lines.add(_MixedLine(''));
  }

  @override
  void dispose() {
    for (final line in lines) {
      line.dispose();
    }
    super.dispose();
  }

  _MixedLine _parse(String raw) {
    final match = _taskPattern.firstMatch(raw);
    if (match == null) return _MixedLine(raw);
    final spaces = match.group(1)!.replaceAll('\t', '  ').length;
    return _MixedLine(
      match.group(3) ?? '',
      task: true,
      checked: match.group(2)!.toLowerCase() == 'x',
      indent: (spaces ~/ 2).clamp(0, 3).toInt(),
    );
  }

  /// Linha só com "---" é um separador: aparece como uma linha de verdade.
  bool _isDivider(_MixedLine line) =>
      !line.task && line.controller.text.trim() == '---';

  Widget _dividerRow(_MixedLine line, ColorScheme cs) => SizedBox(
    height: 44,
    child: Row(
      children: [
        Expanded(
          child: Divider(
            thickness: 1.6,
            height: 1.6,
            color: (widget.textColor ?? cs.onSurface).withValues(alpha: .45),
          ),
        ),
        IconButton(
          tooltip: 'Apagar separador',
          visualDensity: VisualDensity.compact,
          icon: Icon(
            Icons.close_rounded,
            size: 18,
            color: (widget.textColor ?? cs.onSurface).withValues(alpha: .55),
          ),
          onPressed: () => _deleteLine(line),
        ),
      ],
    ),
  );

  void _sync() {
    // Só quando toda foto tem a sua linha dá para saber a ordem nova.
    final order = [for (final line in lines) if (line.photo != null) line.photo!];
    if (order.length == widget.photos.length) widget.onPhotos?.call(order);
    widget.controller.text = lines
        .map((line) {
          if (!line.task) return line.controller.text;
          return '${'  ' * line.indent}- [${line.checked ? 'x' : ' '}] '
              '${line.controller.text}';
        })
        .join('\n');
    widget.onChanged();
  }

  void _focusLater(_MixedLine line) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      line.focus.requestFocus();
      line.controller.selection = TextSelection.collapsed(
        offset: line.controller.text.length,
      );
    });
  }

  void _add({required bool task}) {
    final line = _MixedLine('', task: task);
    setState(() => lines.add(line));
    _sync();
    _focusLater(line);
  }

  /// Enter cria uma nova linha do mesmo tipo, como em qualquer lista de tarefas.
  /// Enter numa tarefa vazia transforma a linha em texto comum.
  void _lineChanged(_MixedLine line, String value) {
    if (!value.contains('\n')) {
      _sync();
      return;
    }
    final parts = value.split('\n');
    final index = lines.indexOf(line);
    if (line.task &&
        parts.length == 2 &&
        parts.first.trim().isEmpty &&
        parts.last.isEmpty) {
      // Subtarefa vazia: Enter tira o recuo antes de virar texto.
      if (line.indent > 0) {
        setState(() => line.indent--);
        line.controller.text = '';
        _sync();
        _focusLater(line);
        return;
      }
      setState(() => line.task = false);
      line.controller.text = '';
      _sync();
      _focusLater(line);
      return;
    }
    // Texto com lista ("1-", "-", "a)"): Enter continua a numeração.
    if (!line.task && parts.length == 2 && parts.last.isEmpty) {
      final prefix = nextListPrefix(parts.first);
      if (prefix != null && prefix.isEmpty) {
        line.controller.text = '';
        _sync();
        _focusLater(line);
        return;
      }
      if (prefix != null) {
        line.controller.text = parts.first;
        final next = _MixedLine(prefix);
        setState(() => lines.insert(index + 1, next));
        _sync();
        _focusLater(next);
        return;
      }
    }
    line.controller.text = parts.first;
    final added = [
      for (final part in parts.skip(1))
        _MixedLine(part, task: line.task, indent: line.task ? line.indent : 0),
    ];
    setState(() => lines.insertAll(index + 1, added));
    _sync();
    _focusLater(added.last);
  }

  /// Tarefa marcada desce para o fim do seu grupo de tarefas;
  /// desmarcada volta para junto das que faltam fazer.
  void _toggle(_MixedLine line, bool checked) {
    NotoHaptics.selectionClick();
    setState(() {
      line.checked = checked;
      // Marcar uma tarefa marca as subtarefas dela também.
      var child = lines.indexOf(line) + 1;
      while (child < lines.length &&
          lines[child].task &&
          lines[child].indent > line.indent) {
        lines[child].checked = checked;
        child++;
      }
      var start = lines.indexOf(line);
      var end = start;
      while (start > 0 && lines[start - 1].task) {
        start--;
      }
      while (end < lines.length - 1 && lines[end + 1].task) {
        end++;
      }
      final block = lines.sublist(start, end + 1);
      // Com subtarefas, mantém a ordem para não separar dos pais.
      if (block.any((item) => item.indent > 0)) return;
      final ordered = [
        ...block.where((item) => !item.checked),
        ...block.where((item) => item.checked),
      ];
      lines.replaceRange(start, end + 1, ordered);
    });
    _sync();
    final tasks = lines.where((item) => item.task).toList();
    if (checked && tasks.length >= 2 && tasks.every((item) => item.checked)) {
      NotoHaptics.mediumImpact();
      if (widget.onAllDone != null) {
        widget.onAllDone!();
      } else {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(duration: Duration(seconds: 2), content: Text('Tudo feito! 🎉')),
        );
      }
    }
  }

  /// Apaga a linha. Se for a única, só esvazia (a nota não fica sem linha).
  void _deleteLine(_MixedLine line) {
    // Fecha o teclado antes: o campo some sem o teclado mandar texto
    // atrasado para ele.
    FocusManager.instance.primaryFocus?.unfocus();
    if (lines.length > 1) {
      _removeLine(line);
      return;
    }
    // Era a única linha: a nota fica em branco (quem cuida é o editor).
    if (widget.onEmptied != null) {
      widget.onEmptied!();
      return;
    }
    setState(() {
      line.checked = false;
      line.indent = 0;
    });
    line.controller.text = '';
    _sync();
  }

  /// Apaga a linha e oferece "Desfazer" por alguns segundos.
  void _removeLine(_MixedLine line) {
    if (lines.length <= 1) return;
    final index = lines.indexOf(line);
    setState(() {
      lines.remove(line);
      if (identical(_active, line)) _active = null;
    });
    _sync();
    var restored = false;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
      return;
    }
    messenger.hideCurrentSnackBar();
    messenger
        .showSnackBar(
          SnackBar(duration: const Duration(seconds: 6), persist: false,
            content: Text(line.task ? 'Tarefa apagada' : 'Linha apagada'),
            action: SnackBarAction(
              label: 'Desfazer',
              onPressed: () {
                if (!mounted) return;
                restored = true;
                setState(
                  () => lines.insert(index.clamp(0, lines.length).toInt(), line),
                );
                _sync();
              },
            ),
          ),
        )
        .closed
        .then((_) {
          if (!restored) line.dispose();
        });
  }

  /// Etiquetinha do texto vivo da linha, ou nada quando não há
  /// conta nem data viva nela.
  Widget _vivoChipFor(_MixedLine line) {
    final calc = calcLineValue(line.controller.text);
    if (calc != null) return VivoPill('= ${formatVivoNumber(calc)}');
    final date = livingDateIn(line.controller.text, DateTime.now());
    if (date != null) return VivoPill(date.text, date: true);
    return const SizedBox.shrink();
  }

  List<_MixedLine> get _visible => widget.hideDone
      ? lines.where((line) => !(line.task && line.checked)).toList()
      : lines;

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final hidden = lines.length - visible.length;
    final total = lines.where((line) => line.task).length;
    final done = lines.where((line) => line.task && line.checked).length;
    final cs = Theme.of(context).colorScheme;
    return Column(
    children: [
      if (total > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: skinRadius(6),
                  child: LinearProgressIndicator(
                    value: done / total,
                    minHeight: 6,
                    backgroundColor: cs.primary.withValues(alpha: .15),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                done == total ? 'Tudo feito' : '$done de $total feitas',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: widget.textColor ?? cs.onSurface.withValues(alpha: .7),
                ),
              ),
            ],
          ),
        ),
      Expanded(
        child: ReorderableListView.builder(
          padding: const EdgeInsets.only(bottom: 12),
          buildDefaultDragHandles: false,
          footer: widget.footer,
          itemCount: visible.length,
          onReorder: (oldIndex, newIndex) {
            setState(() {
              final moving = visible[oldIndex];
              final anchor = newIndex < visible.length
                  ? visible[newIndex]
                  : null;
              final original = lines.indexOf(moving);
              lines.remove(moving);
              final position = anchor == null
                  ? lines.length
                  : identical(anchor, moving)
                  ? original
                  : lines.indexOf(anchor);
              lines.insert(position, moving);
            });
            _sync();
          },
          itemBuilder: (context, index) {
            final line = visible[index];
            if (!line.tracked) {
              line.tracked = true;
              line.focus.addListener(() {
                if (line.focus.hasFocus && !identical(_active, line) && mounted) {
                  setState(() => _active = line);
                }
              });
            }
            final active = identical(_active, line);
            final position = lines.indexOf(line);
            final canIndent = line.task &&
                line.indent < 3 &&
                position > 0 &&
                lines[position - 1].task &&
                lines[position - 1].indent >= line.indent;
            return KeyedSubtree(
              key: line.key,
              child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (line.indent > 0) SizedBox(width: line.indent * 24.0),
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 14, 0, 12),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      size: 18,
                      // Alça de arrastar na cor de destaque (antes era cinza
                      // fixo, onSurface com alpha .28, e nunca mudava).
                      color: cs.primary.withValues(alpha: .75),
                    ),
                  ),
                ),
                if (line.photo != null)
                  const SizedBox()
                else if (line.task)
                  Checkbox(
                    value: line.checked,
                    shape: widget.roundChecks ? const CircleBorder() : null,
                    onChanged: (value) => _toggle(line, value ?? false),
                  )
                else
                  const SizedBox(width: 10),
                Expanded(
                  child: line.photo != null && widget.photoBuilder != null
                      ? widget.photoBuilder!(context, line.photo!)
                      : _isDivider(line)
                      ? _dividerRow(line, cs)
                      : TextField(
                    controller: line.controller,
                    focusNode: line.focus,
                    minLines: 1,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: line.task ? 'Tarefa' : 'Escreva aqui',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    style: TextStyle(
                      fontFamily: widget.family,
                      fontSize: widget.fontSize,
                      color: line.checked
                          ? (widget.textColor ??
                                    Theme.of(context).colorScheme.onSurface)
                                .withValues(alpha: .55)
                          : widget.textColor,
                      decoration: line.checked
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    onChanged: (value) => _lineChanged(line, value),
                  ),
                ),
                // Texto vivo: resultado da conta ou contagem da data,
                // numa etiquetinha no fim da linha (só visual, o texto
                // salvo continua o mesmo).
                if (!_isDivider(line)) _vivoChipFor(line),
                if (active) ...[
                  _DeleteButton(
                    label: line.task ? 'Apagar tarefa' : 'Apagar linha',
                    onDelete: () => _deleteLine(line),
                  ),
                PopupMenuButton<String>(
                  tooltip: 'Opções da linha',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: cs.onSurface.withValues(alpha: .6),
                  ),
                  onSelected: (value) {
                    if (value == 'convert') {
                      setState(() {
                        line.task = !line.task;
                        if (!line.task) {
                          line.checked = false;
                          line.indent = 0;
                        }
                      });
                      _sync();
                    } else if (value == 'indent' || value == 'outdent') {
                      setState(() => line.indent += value == 'indent' ? 1 : -1);
                      _sync();
                    }
                  },
                  itemBuilder: (_) => [
                    if (canIndent)
                      notoMenuItem(value: 'indent', icon: Icons.format_indent_increase_rounded,
                          label: 'Virar subtarefa',),
                    if (line.indent > 0)
                      notoMenuItem(value: 'outdent', icon: Icons.format_indent_decrease_rounded,
                          label: 'Tirar recuo',),
                    notoMenuItem(value: 'convert', icon: line.task
                            ? Icons.notes_rounded
                            : Icons.check_box_outlined,
                        label: line.task
                            ? 'Transformar em texto'
                            : 'Transformar em tarefa',),
                  ],
                ),
                ],
              ],
            ),
            );
          },
        ),
      ),
      if (hidden > 0)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onShowDone,
            icon: const Icon(Icons.visibility_outlined, size: 18),
            label: Text(
              hidden == 1
                  ? '1 tarefa concluída escondida · Mostrar'
                  : '$hidden tarefas concluídas escondidas · Mostrar',
            ),
          ),
        ),
      // Total da lista: soma dos preços no fim das linhas
      // ("arroz 25,90"), para a lista de compras somar sozinha.
      if (listTotal(lines.map((line) => line.controller.text))
          case final total?)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total da lista',
                style: TextStyle(
                  fontSize: 13,
                  color:
                      widget.textColor ??
                      cs.onSurface.withValues(alpha: .75),
                ),
              ),
              Text(
                'R\$ ${formatVivoMoney(total)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
            ],
          ),
        ),
      // Com o teclado aberto, os botões somem para sobrar espaço para a
      // lista (o Enter já cria a próxima tarefa).
      if (widget.showAddButtons)
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _add(task: false),
              icon: const Icon(Icons.notes_rounded),
              label: const Text('Texto'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: () => _add(task: true),
              icon: const Icon(Icons.check_box_outlined),
              label: const Text('Tarefa'),
            ),
          ),
        ],
      ),
    ],
    );
  }
}


/// Botão de apagar a linha. Usa o toque cru da tela (Listener), sem disputa
/// com a rolagem ou com o campo de texto ao lado: em alguns celulares o
/// IconButton comum não recebia o toque.
class _DeleteButton extends StatefulWidget {
  const _DeleteButton({required this.label, required this.onDelete});

  final String label;
  final VoidCallback onDelete;

  @override
  State<_DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<_DeleteButton> {
  Offset? _down;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: widget.label,
      child: Semantics(
        button: true,
        label: widget.label,
        onTap: widget.onDelete,
        excludeSemantics: true,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) => setState(() {
            _down = event.position;
            _pressed = true;
          }),
          onPointerCancel: (_) => setState(() {
            _down = null;
            _pressed = false;
          }),
          onPointerUp: (event) {
            final start = _down;
            setState(() {
              _down = null;
              _pressed = false;
            });
            if (start != null && (event.position - start).distance < 40) {
              NotoHaptics.lightImpact();
              widget.onDelete();
            }
          },
          child: SizedBox(
            width: 44,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                width: _pressed ? 30 : 28,
                height: _pressed ? 30 : 28,
                decoration: BoxDecoration(
                  color: _pressed ? cs.error : cs.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: _pressed ? cs.onError : cs.onErrorContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiquetinha do texto vivo: resultado de conta, contagem de data
/// ou total da lista. Data usa cor quente para diferenciar da conta.
/// Usada nas linhas da lista e na faixa do editor comum.
class VivoPill extends StatelessWidget {
  const VivoPill(this.text, {super.key, this.date = false});

  final String text;
  final bool date;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: date ? cs.tertiaryContainer : cs.primaryContainer,
        borderRadius: skinRadius(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: date ? cs.onTertiaryContainer : cs.onPrimaryContainer,
        ),
      ),
    );
  }
}
