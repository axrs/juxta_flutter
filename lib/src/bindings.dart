import 'package:flutter/widgets.dart';

/// A lightweight widget that binds a value to a builder for inline use.
///
/// `Let` is useful when you want to introduce a named value into a widget
/// subtree without creating a separate local widget class. It simply passes
/// [value] to [builder] during [build], allowing the value to be referenced
/// with a clear, local name.
///
/// This can help keep widget code readable when a computed or already-available
/// value needs to be threaded into a subtree.
///
/// Example:
///
/// ```dart
/// Let<String>(
///   value: 'Hello, world!',
///   builder: (context, value) {
///     return Text(value);
///   },
/// )
/// ```
///
/// In this example, `value` is made available to the builder and rendered as
/// text.
class Let<T> extends StatelessWidget {
  /// Creates a widget that exposes [value] to [builder].
  ///
  /// The [value] is passed unchanged to [builder] each time this widget builds.
  /// The [builder] callback must not be null.
  const Let({
    super.key,
    required this.value,
    required this.builder,
  });

  /// The value made available to [builder].
  ///
  /// This can be any type and is passed directly to the builder when the widget
  /// is built.
  final T value;

  /// Builds a widget using the provided [BuildContext] and bound [value].
  ///
  /// The [context] argument is the build context for this widget.
  /// The `value` argument is the same object stored in [value].
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) {
    return builder(context, value);
  }
}

/// Conditionally builds a widget when [value] is non-null.
///
/// [IfSome] is useful for rendering UI from an optional value without needing
/// to write a manual null check inside `build`. When [value] is present,
/// [whenSome] is called with the non-null value. When [value] is `null`,
/// [orElse] is used if provided; otherwise [fallback] is returned.
///
/// This widget is handy for simple "show this if data exists" cases, such as
/// optional profile details, selected items, or lazily available state.
///
/// Example:
/// ```dart
/// IfSome<String>(
///   value: displayName,
///   whenSome: (context, name) => Text('Hello, $name'),
///   orElse: (context) => const Text('Hello, guest'),
/// )
/// ```
///
/// If [orElse] is omitted and [value] is `null`, [fallback] is returned. The
/// default [fallback] is [SizedBox.shrink], which renders an empty box.
class IfSome<T> extends StatelessWidget {
  /// Creates a widget that builds only when [value] is non-null.
  ///
  /// The [value] and [whenSome] arguments are required.
  ///
  /// If [value] is `null`, [orElse] is called when provided. Otherwise,
  /// [fallback] is returned.
  const IfSome({
    super.key,
    required this.value,
    required this.whenSome,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The optional value used to decide which branch to build.
  ///
  /// When this value is non-null, [whenSome] receives it.
  /// When this value is `null`, [orElse] or [fallback] is used instead.
  final T? value;

  /// Builds the widget for the non-null branch.
  ///
  /// Called only when [value] is not `null`.
  ///
  /// The `context` argument is the current build context.
  /// The `value` argument is the non-null value from [value].
  final Widget Function(BuildContext context, T value) whenSome;

  /// Builds the widget for the null branch.
  ///
  /// Called only when [value] is `null`.
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context)? orElse;

  /// The widget returned when [value] is `null` and [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final v = value;
    return v != null ? whenSome(context, v) : (orElse?.call(context) ?? fallback);
  }
}

/// A widget that renders one of two branches based on whether [value] is null.
///
/// When [value] is `null`, [whenNull] is returned. Otherwise, [whenSome] is
/// invoked with the non-null value and its result is returned.
///
/// This is useful for expressing simple nullable branching inline in a widget
/// tree without introducing a separate local variable or conditional block.
///
/// Example:
///
/// ```dart
/// NullOr<String>(
///   value: username,
///   whenNull: const Text('Guest'),
///   whenSome: (context, value) => Text('Hello, $value'),
/// )
/// ```
class NullOr<T> extends StatelessWidget {
  /// Creates a widget that chooses between [whenNull] and [whenSome] based on
  /// whether [value] is null.
  ///
  /// The [value], [whenNull], and [whenSome] arguments are required.
  const NullOr({
    super.key,
    required this.value,
    required this.whenNull,
    required this.whenSome,
  });

  /// The nullable value used to decide which branch to render.
  ///
  /// If this is `null`, [whenNull] is returned. Otherwise, [whenSome] is called
  /// with the non-null value.
  final T? value;

  /// The widget to render when [value] is `null`.
  final Widget whenNull;

  /// Builds the widget to render when [value] is not `null`.
  ///
  /// The `context` argument is the current build context.
  ///
  /// The `value` argument is the non-null value from [NullOr.value].
  final Widget Function(BuildContext context, T value) whenSome;

  @override
  Widget build(BuildContext context) {
    final v = value;
    return v == null ? whenNull : whenSome(context, v);
  }
}
