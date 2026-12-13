import '../theme/app_theme.dart';
import '../ui.dart';
import 'floating_shapes.dart';
import 'stats_bar.dart';

/// Gradient backdrop with floating shapes behind a transparent Scaffold.
class FunScaffold extends StatelessWidget {
  const FunScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.showBack = true,
    this.showStats = false,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final bool showBack;
  final bool showStats;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: Palette.backdrop(brightness),
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: FloatingShapes()),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: title == null && actions == null
                ? null
                : AppBar(
                    title: title == null ? null : Text(title!),
                    automaticallyImplyLeading: showBack,
                    actions: actions,
                  ),
            body: SafeArea(
              child: showStats
                  ? Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: StatsBar(compact: true),
                        ),
                        Expanded(child: body),
                      ],
                    )
                  : body,
            ),
          ),
        ],
      ),
    );
  }
}
