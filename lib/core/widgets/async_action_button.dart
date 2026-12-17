import 'package:flutter/material.dart';
import '../errors.dart';
import '../helpers.dart';
class AsyncActionButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Future<void> Function()? onPressed;
  final bool outlined;
  const AsyncActionButton({super.key, required this.label, this.icon, required this.onPressed, this.outlined = false});
  @override
  State<AsyncActionButton> createState() => _AsyncActionButtonState();
}
class _AsyncActionButtonState extends State<AsyncActionButton> {
  bool _busy = false;
  Future<void> _run() async {
    if (_busy || widget.onPressed == null) return;
    setState(() => _busy = true);
    try { await widget.onPressed!(); }
    catch (error) { if (mounted) showError(context, friendlyError(error)); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final content = Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8, runSpacing: 4, children: [
        if (_busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        else if (widget.icon != null) Icon(widget.icon, size: 20),
        Text(_busy ? 'جارٍ التنفيذ…' : widget.label, textAlign: TextAlign.center),
      ]);
    final callback = _busy || widget.onPressed == null ? null : _run;
    return widget.outlined ? OutlinedButton(onPressed: callback, child: content)
      : FilledButton(onPressed: callback, child: content);
  }
}
