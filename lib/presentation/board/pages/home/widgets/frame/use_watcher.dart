import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Calls [onUse] for every key and touch while another page covers the board:
/// they never reach the board, and the TV went to rest while someone was
/// writing an announcement (2026-12-23). The board itself hears its own keys
/// (`HomeKeys`: the key that ends a rest does nothing else).
class UseWatcher extends StatefulWidget {
  const UseWatcher({required this.onUse, required this.child, super.key});

  final VoidCallback onUse;
  final Widget child;

  @override
  State<UseWatcher> createState() => _UseWatcherState();
}

class _UseWatcherState extends State<UseWatcher> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    super.dispose();
  }

  bool _onKey(KeyEvent _) {
    _used();
    return false;
  }

  void _onPointer(PointerEvent e) {
    if (e is PointerDownEvent) _used();
  }

  void _used() {
    if (mounted && !(ModalRoute.of(context)?.isCurrent ?? true)) widget.onUse();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
