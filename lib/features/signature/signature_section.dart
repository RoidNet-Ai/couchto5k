import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';

/// The interval player: pick the week, and the app counts the run and walk
/// intervals out loud on screen. Only this app has it.
class SignatureSection extends StatefulWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  @override
  State<SignatureSection> createState() => _SignatureSectionState();
}

class _SignatureSectionState extends State<SignatureSection> {
  // week index -> list of [run seconds, walk seconds, repeats]
  static const _plan = <List<int>>[
    [60, 90, 8], [90, 120, 6], [90, 180, 2], [180, 90, 1], [300, 150, 1],
    [600, 180, 1], [900, 0, 1], [1200, 0, 1], [1800, 0, 1],
  ];

  int _week = 0;
  Timer? _timer;
  bool _running = false;
  int _elapsed = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<List<int>> _segments() {
    final plan = _plan[_week];
    final run = plan[0];
    final walk = plan[1];
    final repeats = plan[2];
    final segments = <List<int>>[];
    for (var i = 0; i < repeats; i++) {
      segments.add([run, 1]);
      if (walk > 0) segments.add([walk, 0]);
    }
    return segments;
  }

  int get _total => _segments().fold(0, (sum, seg) => sum + seg[0]);

  String _currentLabel(String lang) {
    var remaining = _elapsed;
    for (final segment in _segments()) {
      if (remaining < segment[0]) {
        return segment[1] == 1
            ? (lang == 'ar' ? 'اجرِ' : 'Run')
            : (lang == 'ar' ? 'امشِ' : 'Walk');
      }
      remaining -= segment[0];
    }
    return lang == 'ar' ? 'انتهى' : 'Done';
  }

  int _currentRemaining() {
    var remaining = _elapsed;
    for (final segment in _segments()) {
      if (remaining < segment[0]) return segment[0] - remaining;
      remaining -= segment[0];
    }
    return 0;
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _elapsed++;
        if (_elapsed >= _total) {
          timer.cancel();
          _running = false;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    final scheme = Theme.of(context).colorScheme;
    final isRun = _currentLabel(lang) == (lang == 'ar' ? 'اجرِ' : 'Run');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang == 'ar' ? 'مشغل الفترات' : 'Interval player',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (var i = 0; i < _plan.length; i++)
              ChoiceChip(
                label: Text('${lang == 'ar' ? 'أ' : 'W'}${lat(i + 1)}'),
                selected: _week == i,
                onSelected: (_) => setState(() {
                  _week = i;
                  _elapsed = 0;
                  _running = false;
                  _timer?.cancel();
                }),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: isRun ? scheme.primary.withValues(alpha: 0.12) : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                _currentLabel(lang),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isRun ? scheme.primary : scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${lat(_currentRemaining() ~/ 60)}:${lat((_currentRemaining() % 60).toString().padLeft(2, '0'))}',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${lang == 'ar' ? 'من' : 'of'} ${lat(_total ~/ 60)} ${lang == 'ar' ? 'دقيقة' : 'min'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _total == 0 ? 0 : _elapsed / _total,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _toggle,
                child: Text(_running
                    ? (lang == 'ar' ? 'إيقاف مؤقت' : 'Pause')
                    : (lang == 'ar' ? 'ابدأ' : 'Start')),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () {
                _timer?.cancel();
                setState(() {
                  _elapsed = 0;
                  _running = false;
                });
              },
              child: Text(lang == 'ar' ? 'إعادة' : 'Reset'),
            ),
          ],
        ),
      ],
    );
  }
}
