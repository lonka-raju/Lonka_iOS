import 'package:flutter/material.dart';
import 'package:open_air/src/format.dart';
import 'package:open_air/src/state/player_controller.dart';
import 'package:open_air/src/theme/air_theme.dart';
import 'package:open_air/src/widgets/artwork.dart';
import 'package:provider/provider.dart';

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({super.key});

  static void open(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => const NowPlayingPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offset = Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
          return SlideTransition(position: offset, child: child);
        },
      ),
    );
  }

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerController>();
    final current = player.current;
    final totalMs = player.duration.inMilliseconds;
    final max = totalMs <= 0 ? 1.0 : totalMs.toDouble();
    final raw = _drag ?? player.position.inMilliseconds.toDouble();
    final value = raw.clamp(0.0, max);

    return Scaffold(
      backgroundColor: AirColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: current == null
              ? const Center(child: Text('Nothing is playing'))
              : Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
                        ),
                        Expanded(
                          child: Text(
                            current.offline ? 'On this device' : 'Streaming',
                            textAlign: TextAlign.center,
                            style: airBody(size: 13, color: AirColors.muted),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Repeat',
                          onPressed: player.cycleLoop,
                          icon: Icon(
                            player.loop == RepeatSetting.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            color: player.loop == RepeatSetting.off
                                ? AirColors.muted
                                : AirColors.amber,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AirColors.amber.withValues(alpha: 0.16),
                            blurRadius: 36,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Artwork(
                        url: current.artworkUrl,
                        size: MediaQuery.sizeOf(context).width - 72,
                        radius: 28,
                      ),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(current.title, style: airDisplay(size: 30)),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        current.artist,
                        style: airBody(size: 16, color: AirColors.muted),
                      ),
                    ),
                    if (player.error != null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          player.error!,
                          style: airBody(size: 13, color: AirColors.danger),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Slider(
                      value: value,
                      max: max,
                      onChanged: (next) => setState(() => _drag = next),
                      onChangeEnd: (next) async {
                        await player.seek(Duration(milliseconds: next.round()));
                        if (mounted) setState(() => _drag = null);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatClock(Duration(milliseconds: value.round())),
                          style: airBody(size: 12, color: AirColors.muted),
                        ),
                        Text(
                          formatClock(player.duration),
                          style: airBody(size: 12, color: AirColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'Previous',
                          iconSize: 36,
                          onPressed: player.skipPrevious,
                          icon: const Icon(Icons.skip_previous_rounded),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: IconButton.filled(
                            tooltip: player.isPlaying ? 'Pause' : 'Play',
                            onPressed: player.toggle,
                            icon: player.isBuffering
                                ? const SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(strokeWidth: 2.4),
                                  )
                                : Icon(
                                    player.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 40,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          tooltip: 'Next',
                          iconSize: 36,
                          onPressed: player.skipNext,
                          icon: const Icon(Icons.skip_next_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
