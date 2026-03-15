import 'package:flutter/widgets.dart';

/// Applies a widget transformation to [child].
///
/// `Pipe` is useful when you want to pass a widget through a small, reusable
/// transformation inline without introducing an extra local variable or wrapper
/// widget class. It invokes [transform] during [build] and returns the resulting
/// widget.
///
/// This can help keep widget trees readable when a child needs to be decorated,
/// constrained, padded, or otherwise wrapped in a composable way.
///
/// Example:
///
/// ```dart
/// Pipe(
///   child: const Text('Save'),
///   transform: (child) {
///     return Padding(
///       padding: const EdgeInsets.all(8),
///       child: DecoratedBox(
///         decoration: const BoxDecoration(color: Color(0xFFE0E0E0)),
///         child: child,
///       ),
///     );
///   },
/// )
/// ```
///
/// In this example, the text widget is passed to [transform], which wraps it in
/// padding and decoration before returning the final widget.
class Pipe extends StatelessWidget {
  /// Creates a widget that applies [transform] to [child].
  ///
  /// The [child] widget is passed unchanged to [transform] each time this widget
  /// builds. The [child] and [transform] arguments are required.
  const Pipe({super.key, required this.child, required this.transform});

  /// The widget passed to [transform].
  ///
  /// This is the input widget that [transform] receives and may return directly
  /// or wrap with additional widgets.
  final Widget child;

  /// Transforms [child] into the widget returned by [build].
  ///
  /// The `child` argument is the same widget stored in [child].
  final Widget Function(Widget child) transform;

  @override
  Widget build(BuildContext context) {
    return transform(child);
  }
}

/// Applies a sequence of widget transforms to a single child.
///
/// `Thread` is useful when you want to build a widget by passing it through
/// several wrapper functions in order, where each transform receives the result
/// of the previous one.
///
/// The transforms are applied from first to last.
///
/// Example:
/// ```dart
/// Thread(
///   child: const Text('Hello'),
///   transforms: [
///     (child) => Padding(
///           padding: const EdgeInsets.all(8),
///           child: child,
///         ),
///     (child) => Center(child: child),
///     (child) => DecoratedBox(
///           decoration: const BoxDecoration(color: Color(0xFFEFEFEF)),
///           child: child,
///         ),
///   ],
/// )
/// ```
///
/// In this example, the `Text` widget is wrapped in `Padding`, then `Center`,
/// and finally `DecoratedBox`.
class Thread extends StatelessWidget {
  /// Creates a widget that passes [child] through each function in [transforms].
  ///
  /// The [child] and [transforms] arguments are required.
  const Thread({super.key, required this.child, required this.transforms});

  /// The initial widget that will be passed through [transforms].
  final Widget child;

  /// The ordered list of wrapper functions applied to [child].
  ///
  /// Each function receives the current widget and returns the next widget in
  /// the chain.
  final List<Widget Function(Widget)> transforms;

  @override
  Widget build(BuildContext context) {
    var result = child;
    for (final t in transforms) {
      result = t(result);
    }
    return result;
  }
}

/// A widget that runs a side effect during build and then returns [child].
///
/// This can be useful when you want to trigger lightweight, synchronous work
/// as part of widget construction, such as logging, updating debug counters,
/// or notifying another object that this branch of the widget tree was built.
///
/// Prefer keeping [effect] fast and side-effect-safe for repeated builds, since
/// `build` may be called multiple times by Flutter.
///
/// ```dart
/// Tap(
///   effect: () {
///     debugPrint('Profile header built');
///   },
///   child: const Text('Profile'),
/// )
/// ```
class Tap extends StatelessWidget {
  /// Creates a widget that invokes [effect] during build and then returns
  /// [child].
  ///
  /// The [child] and [effect] arguments are required.
  const Tap({super.key, required this.child, required this.effect});

  /// The widget returned after [effect] is invoked.
  final Widget child;

  /// The callback executed each time this widget is built.
  ///
  /// Because this is called from [build], it should remain inexpensive and
  /// should tolerate being invoked more than once.
  final void Function() effect;

  @override
  Widget build(BuildContext context) {
    effect();
    return child;
  }
}

/// A widget that prints [value] during build and returns [child] unchanged.
///
/// `DebugTap` is useful for lightweight debugging inside a widget tree when you
/// want to inspect a value without changing layout or behavior. Each time this
/// widget builds, it sends the string form of [value] to [debugPrint], then
/// returns [child].
///
/// If [value] is `null`, the string `'null'` is printed.
///
/// This widget is intended for development-time inspection and debugging.
///
/// Example:
///
/// ```dart
/// DebugTap(
///   value: selectedIndex,
///   child: ListView.builder(
///     itemCount: items.length,
///     itemBuilder: (context, index) => Text(items[index]),
///   ),
/// )
/// ```
///
/// In this example, the current `selectedIndex` is printed whenever the widget
/// builds, while the `ListView` is rendered normally.
class DebugTap extends StatelessWidget {
  /// Creates a widget that prints [value] during build and returns [child].
  ///
  /// The [value] argument is the object to print for debugging.
  /// The [child] argument is the widget returned unchanged from [build].
  const DebugTap({super.key, required this.value, required this.child});

  /// The object to print when this widget builds.
  ///
  /// The value is converted with `toString()` before being passed to
  /// [debugPrint]. If this is `null`, `'null'` is printed instead.
  final Object? value;

  /// The widget returned unchanged from [build].
  ///
  /// This widget is not modified or wrapped with additional behavior beyond the
  /// debug print side effect performed during build.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    debugPrint(value?.toString() ?? 'null');
    return child;
  }
}
