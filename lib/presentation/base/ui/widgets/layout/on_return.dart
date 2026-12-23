import 'package:material_ui/material_ui.dart';

/// Calls [onReturn] when the app comes back to the front while [child] is on
/// screen: what it shows may be hours old by then.
class OnReturn extends StatefulWidget {
  const OnReturn({required this.onReturn, required this.child, super.key});

  final VoidCallback onReturn;
  final Widget child;

  @override
  State<OnReturn> createState() => _OnReturnState();
}

class _OnReturnState extends State<OnReturn> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onShow: () => widget.onReturn());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
