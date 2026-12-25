import 'dart:async';

import 'package:flutter/widgets.dart';

/// Memuat ulang data berkala selama layar terbuka, dan saat aplikasi dibuka lagi.
class AutoRefresh extends StatefulWidget {
  const AutoRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<AutoRefresh> createState() => _AutoRefreshState();
}

class _AutoRefreshState extends State<AutoRefresh> {
  static const _interval = Duration(seconds: 20);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _refresh();
        _startTimer();
      },
      onPause: () => _timer?.cancel(),
    );
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) => _refresh());
  }

  /// Gagal di latar belakang tidak mengganggu: data lama tetap tampil dan
  /// dicoba lagi pada giliran berikutnya.
  Future<void> _refresh() async {
    try {
      await widget.onRefresh();
    } on Exception catch (error) {
      debugPrint('Gagal memuat ulang: $error');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
