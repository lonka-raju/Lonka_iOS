import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/sfx_service.dart';
import '../../core/l10n/strings.dart';
import '../../core/speech/speech_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../data/things.dart';
import '../progress/progress_state.dart';
import '../settings/settings_state.dart';

const _stamps = ['⭐', '🌈', '🌸', '🍎', '🐱', '🐶', '🍦', '🐘'];
const _widths = [10.0, 18.0, 30.0];

class _Stroke {
  _Stroke(this.color, this.width, this.points);
  final Color color;
  final double width;
  final List<Offset> points;
}

class _Stamp {
  _Stamp(this.emoji, this.at);
  final String emoji;
  final Offset at;
}

class PaintScreen extends ConsumerStatefulWidget {
  const PaintScreen({super.key});

  @override
  ConsumerState<PaintScreen> createState() => _PaintScreenState();
}

class _PaintScreenState extends ConsumerState<PaintScreen> {
  final List<Object> _marks = [];
  int _revision = 0;
  int _colorIndex = 0;
  int _widthIndex = 1;
  String? _stamp;
  bool _eraser = false;
  bool _awarded = false;
  int? _pointer;

  Color get _color => _eraser
      ? Colors.white
      : Color(colorThings[_colorIndex].colorValue!);

  double get _width => _eraser ? 36 : _widths[_widthIndex];

  void _award() {
    if (_awarded) return;
    _awarded = true;
    ref.read(progressProvider.notifier).recordLearn('draw:picture');
  }

  void _touch(Offset point, {required bool start}) {
    if (_stamp != null) {
      if (!start) return;
      setState(() {
        _marks.add(_Stamp(_stamp!, point));
        _revision++;
      });
      _award();
      ref.read(sfxProvider)(Sfx.tap);
      return;
    }
    setState(() {
      if (start || _marks.isEmpty || _marks.last is! _Stroke) {
        _marks.add(_Stroke(_color, _width, [point]));
        if (start) ref.read(sfxProvider)(Sfx.tap);
      } else {
        (_marks.last as _Stroke).points.add(point);
      }
      _revision++;
    });
    if (start) _award();
  }

  void _undo() {
    if (_marks.isEmpty) return;
    setState(() {
      _marks.removeLast();
      _revision++;
    });
  }

  Future<void> _clear() async {
    if (_marks.isEmpty) return;
    final l = L10n(ref.read(settingsProvider).lang);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(l.t('clearAsk'), style: funStyle(size: 22, weight: 700)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.t('cancel'), style: funStyle(size: 18)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.t('erase'), style: funStyle(size: 18, weight: 700)),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      setState(() {
        _marks.clear();
        _revision++;
      });
    }
  }

  void _pickColor(int index) {
    setState(() {
      _colorIndex = index;
      _eraser = false;
      _stamp = null;
    });
    final lang = ref.read(settingsProvider).lang;
    ref
        .read(speechControllerProvider.notifier)
        .speak(colorThings[index].name(lang), lang);
    ref.read(sfxProvider)(Sfx.tap);
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bar = dark ? const Color(0xFF2B2358) : Colors.white;
    final colors = colorThings.take(10).toList();

    return FunScaffold(
      title: l.t('drawTitle'),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                    child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      if (_pointer != null) return;
                      _pointer = e.pointer;
                      _touch(e.localPosition, start: true);
                    },
                    onPointerMove: (e) {
                      if (e.pointer != _pointer) return;
                      _touch(e.localPosition, start: false);
                    },
                    onPointerUp: (e) {
                      if (e.pointer == _pointer) _pointer = null;
                    },
                    onPointerCancel: (e) {
                      if (e.pointer == _pointer) _pointer = null;
                    },
                    child: CustomPaint(
                      painter: _PaperPainter(_marks, _revision),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Material(
            color: bar,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: colors.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final color = Color(colors[i].colorValue!);
                          final selected = !_eraser && _stamp == null && _colorIndex == i;
                          return Tooltip(
                            message: colors[i].name(ref.read(settingsProvider).lang),
                            child: GestureDetector(
                              onTap: () => _pickColor(i),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected ? Palette.grape : Colors.black26,
                                    width: selected ? 4 : 1,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (var i = 0; i < _widths.length; i++)
                            _Tool(
                              selected: !_eraser && _stamp == null && _widthIndex == i,
                              tooltip: l.t('brush'),
                              onTap: () => setState(() {
                                _widthIndex = i;
                                _eraser = false;
                                _stamp = null;
                              }),
                              child: Icon(Icons.circle, size: 10 + i * 8),
                            ),
                          _Tool(
                            selected: _eraser,
                            tooltip: l.t('eraser'),
                            onTap: () => setState(() {
                              _eraser = true;
                              _stamp = null;
                            }),
                            child: const Icon(Icons.auto_fix_off_rounded),
                          ),
                          for (final emoji in _stamps)
                            _Tool(
                              selected: _stamp == emoji,
                              tooltip: l.t('stamps'),
                              onTap: () => setState(() {
                                _stamp = emoji;
                                _eraser = false;
                              }),
                              child: Text(emoji, style: emojiStyle(26)),
                            ),
                          _Tool(
                            selected: false,
                            tooltip: l.t('undo'),
                            onTap: _undo,
                            child: const Icon(Icons.undo_rounded),
                          ),
                          _Tool(
                            selected: false,
                            tooltip: l.t('clear'),
                            onTap: _clear,
                            child: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.selected,
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: selected ? Palette.grape.withValues(alpha: 0.25) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(width: 48, height: 48, child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.marks, this.revision);

  final List<Object> marks;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in marks) {
      if (mark is _Stroke) {
        final paint = Paint()
          ..color = mark.color
          ..strokeWidth = mark.width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
        if (mark.points.length < 2) {
          canvas.drawCircle(mark.points.first, mark.width / 2, paint..style = PaintingStyle.fill);
          continue;
        }
        final path = Path()..moveTo(mark.points.first.dx, mark.points.first.dy);
        for (final p in mark.points.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);
      } else if (mark is _Stamp) {
        final painter = TextPainter(
          text: TextSpan(text: mark.emoji, style: emojiStyle(54)),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(
          canvas,
          mark.at - Offset(painter.width / 2, painter.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PaperPainter oldDelegate) => oldDelegate.revision != revision;
}
