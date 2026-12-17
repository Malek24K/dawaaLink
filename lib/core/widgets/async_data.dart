import 'package:flutter/material.dart';
import '../errors.dart';
import 'empty_state.dart';
import 'loading_state.dart';

/// Owns one subscription source per widget identity, not one per build/keystroke.
/// Change sourceKey when the query identity changes (e.g. pharmacy/user ID).
class AsyncData<T> extends StatefulWidget {
  final Stream<T> Function() streamFactory;
  final Widget Function(BuildContext context, T data) builder;
  final Object? sourceKey;
  const AsyncData({super.key, required this.streamFactory, required this.builder, this.sourceKey});
  @override
  State<AsyncData<T>> createState() => _AsyncDataState<T>();
}
class _AsyncDataState<T> extends State<AsyncData<T>> {
  late Stream<T> _stream;
  int _generation = 0;
  @override
  void initState() { super.initState(); _connect(); }
  void _connect() {
    try { _stream = widget.streamFactory(); }
    catch (error, stack) { _stream = Stream<T>.error(error, stack); }
  }
  @override
  void didUpdateWidget(covariant AsyncData<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sourceKey != widget.sourceKey) { _generation++; _connect(); }
  }
  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
    key: ValueKey(_generation), stream: _stream, builder: (context, snapshot) {
      if (snapshot.hasError) return EmptyState(icon: Icons.cloud_off_outlined,
        title: 'تعذّر تحميل البيانات', message: friendlyError(snapshot.error), actionLabel: 'إعادة المحاولة',
        onAction: () => setState(() { _generation++; _connect(); }));
      if (snapshot.connectionState == ConnectionState.waiting || snapshot.connectionState == ConnectionState.none) {
        return const LoadingState();
      }
      // Nullable streams deliberately deliver null when a document was removed.
      return widget.builder(context, snapshot.data as T);
    });
}
