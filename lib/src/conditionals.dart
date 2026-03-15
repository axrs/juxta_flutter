import 'package:flutter/widgets.dart';

/// A widget that conditionally builds one of two branches based on [test].
///
/// When [test] is `true`, [then] is invoked and its result is returned.
/// Otherwise, [orElse] is invoked when provided. If [orElse] is `null`,
/// [fallback] is returned instead.
///
/// This is useful when you want lightweight, inline conditional rendering
/// without introducing a larger builder widget or local branching logic.
///
/// ```dart
/// If(
///   test: isSignedIn,
///   then: (context) => const Text('Welcome back'),
///   orElse: (context) => const Text('Please sign in'),
/// )
/// ```
class If extends StatelessWidget {
  /// Creates a widget that renders [then] when [test] is `true`,
  /// or [orElse] or [fallback] when [test] is `false`.
  ///
  /// The [test] and [then] arguments are required.
  const If({
    super.key,
    required this.test,
    required this.then,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// Whether the primary branch should be rendered.
  ///
  /// If `true`, [then] is called during build.
  /// If `false`, [orElse] or [fallback] is used instead.
  final bool test;

  /// Builds the widget to display when [test] is `true`.
  ///
  /// The provided [BuildContext] is the context passed to [build].
  final Widget Function(BuildContext context) then;

  /// Builds the widget to display when [test] is `false`.
  ///
  /// If this is `null`, [fallback] is returned instead.
  final Widget Function(BuildContext)? orElse;

  /// The widget to return when [test] is `false` and [orElse] is `null`.
  ///
  /// Defaults to an empty box via [SizedBox.shrink].
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return test ? then(context) : (orElse?.call(context) ?? fallback);
  }
}

/// A widget that conditionally builds one of two branches based on the inverse
/// of [test].
///
/// When [test] is `false`, [then] is invoked and its result is returned.
/// Otherwise, [orElse] is invoked when provided. If [orElse] is `null`,
/// [fallback] is returned instead.
///
/// This is useful when the desired branch represents the negative case and you
/// want to avoid manually negating a condition at the call site.
///
/// ```dart
/// IfNot(
///   test: items.isEmpty,
///   then: (context) => const Text('Items available'),
///   orElse: (context) => const Text('No items found'),
/// )
/// ```
class IfNot extends StatelessWidget {
  /// Creates a widget that renders [then] when [test] is `false`,
  /// or [orElse] or [fallback] when [test] is `true`.
  ///
  /// The [test] and [then] arguments are required.
  const IfNot({
    super.key,
    required this.test,
    required this.then,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// Whether the primary branch should be skipped.
  ///
  /// If `false`, [then] is called during build.
  /// If `true`, [orElse] or [fallback] is used instead.
  final bool test;

  /// Builds the widget to display when [test] is `false`.
  ///
  /// The provided [BuildContext] is the context passed to [build].
  final Widget Function(BuildContext context) then;

  /// Builds the widget to display when [test] is `true`.
  ///
  /// If this is `null`, [fallback] is returned instead.
  final Widget Function(BuildContext)? orElse;

  /// The widget to return when [test] is `true` and [orElse] is `null`.
  ///
  /// Defaults to an empty box via [SizedBox.shrink].
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return !test ? then(context) : (orElse?.call(context) ?? fallback);
  }
}

/// A conditional branch represented as a boolean test and a widget builder.
///
/// The first value is the condition to evaluate.
/// The second value is the builder invoked when that condition is `true`.
///
/// `CondClause` is used by [Cond] to model an ordered list of branches, similar
/// to an `if`/`else if` chain in imperative code.
///
/// Example:
///
/// ```dart
/// final clauses = <CondClause>[
///   (isLoading, (context) => const CircularProgressIndicator()),
///   (hasError, (context) => const Text('Something went wrong')),
/// ];
/// ```
typedef CondClause = (bool, Widget Function(BuildContext));

/// Builds the first widget whose corresponding condition is `true`.
///
/// `Cond` is useful when you want to express a short sequence of mutually
/// ordered UI branches inline in a widget tree. It evaluates [clauses] from
/// first to last and returns the builder for the first matching clause.
///
/// If no clause matches, [orElse] is called when provided. Otherwise,
/// [fallback] is returned.
///
/// This widget behaves similarly to an `if`/`else if`/`else` chain, but keeps
/// the branching logic compact and declarative inside widget code.
///
/// Example:
///
/// ```dart
/// Cond(
///   clauses: [
///     (isSaving, (context) => const Text('Saving...')),
///     (hasError, (context) => const Text('Unable to save')),
///     (isComplete, (context) => const Text('Saved')),
///   ],
///   orElse: (context) => const Text('Ready'),
/// )
/// ```
///
/// In this example, the first matching state is rendered. If none of the
/// conditions are `true`, the `Ready` text is shown.
class Cond extends StatelessWidget {
  /// Creates a widget that returns the first matching branch from [clauses].
  ///
  /// The [clauses] argument is required and is evaluated in order from first to
  /// last.
  ///
  /// If no clause matches, [orElse] is called when provided. Otherwise,
  /// [fallback] is returned.
  const Cond({
    super.key,
    required this.clauses,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The ordered conditional branches to evaluate.
  ///
  /// Each clause contains:
  /// - a boolean test
  /// - a builder called when that test is `true`
  ///
  /// The first clause with a `true` test wins, and later clauses are not
  /// evaluated for rendering.
  final List<CondClause> clauses;

  /// Builds the widget returned when no clause in [clauses] matches.
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext)? orElse;

  /// The widget returned when no clause matches and [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    for (final (test, builder) in clauses) {
      if (test) return builder(context);
    }
    return orElse?.call(context) ?? fallback;
  }
}

/// A case entry used by [Condp] to associate a test value with a widget builder.
///
/// The first field contains the test value to compare against the active value,
/// and the second field builds the widget to return when that test matches.
typedef CondpCase<T> = (T test, Widget Function(BuildContext) builder);

/// A conditional widget that returns the first matching case using a custom
/// predicate.
///
/// [Condp] evaluates each entry in [cases] in order. For each case, it calls
/// [predicate] with the case test value and the current [value]. The widget
/// produced by the first matching case builder is returned.
///
/// If no case matches, [orElse] is called when provided. Otherwise, [fallback]
/// is returned.
///
/// This is useful when simple equality is not enough and matching logic should
/// be customizable, such as prefix checks, range checks, or case-insensitive
/// string comparisons.
///
/// Example:
/// ```dart
/// Condp<String>(
///   value: status,
///   predicate: (test, value) => value.startsWith(test),
///   cases: [
///     ('ok', (_) => const Text('Operation succeeded')),
///     ('warn', (_) => const Text('Warning state')),
///     ('err', (_) => const Text('Operation failed')),
///   ],
///   orElse: (_) => const Text('Unknown status'),
/// )
/// ```
class Condp<T> extends StatelessWidget {
  /// Creates a conditional widget that resolves to the first matching case.
  ///
  /// The [predicate], [value], and [cases] arguments are required.
  ///
  /// The [predicate] receives the case test value and the current [value], and
  /// should return `true` when that case should be selected.
  ///
  /// The [value] is compared against each case test value.
  ///
  /// The [cases] list is evaluated from first to last, and the first matching
  /// case wins.
  ///
  /// If no case matches, [orElse] is used when provided; otherwise [fallback]
  /// is returned.
  const Condp({
    super.key,
    required this.predicate,
    required this.value,
    required this.cases,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// Determines whether a case test value matches the current [value].
  ///
  /// The function receives `(test, value)` and should return `true` when the
  /// associated case builder should be used.
  final bool Function(T test, T value) predicate;

  /// The value evaluated against each case test value.
  final T value;

  /// The ordered list of conditional cases to evaluate.
  ///
  /// Each case contains a test value and a builder. The first case whose test
  /// satisfies [predicate] is selected.
  final List<CondpCase<T>> cases;

  /// Builds a widget when no case in [cases] matches.
  ///
  /// When `null`, [fallback] is returned instead.
  final Widget Function(BuildContext)? orElse;

  /// The widget returned when no case matches and [orElse] is not provided.
  ///
  /// Defaults to an empty box.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    for (final (test, builder) in cases) {
      if (predicate(test, value)) {
        return builder(context);
      }
    }
    return orElse?.call(context) ?? fallback;
  }
}

/// A [Condp] specialization that matches cases using the `==` operator.
///
/// [CondEq] is a convenience wrapper around [Condp] for the common case where
/// matching should be based on equality.
///
/// Example:
/// ```dart
/// CondEq<String>(
///   value: currentTab,
///   cases: [
///     ('home', (_) => const Text('Home')),
///     ('search', (_) => const Text('Search')),
///     ('profile', (_) => const Text('Profile')),
///   ],
///   orElse: (_) => const Text('Not found'),
/// )
/// ```
class CondEq<T> extends Condp<T> {
  /// Creates a conditional widget that selects the first case equal to [value].
  ///
  /// The [value] is compared to each case test value using the `==` operator.
  ///
  /// The [cases] list is evaluated in order, and the first equal value wins.
  ///
  /// If no case matches, [orElse] is used when provided; otherwise [fallback]
  /// is returned.
  CondEq({
    super.key,
    required super.value,
    required super.cases,
    super.orElse,
    super.fallback,
  }) : super(predicate: (a, b) => a == b);
}

/// A predicate-and-builder pair used by [CondLet] to select a widget branch.
///
/// Each clause contains:
/// - a test function that receives the non-null value and returns whether the
///   clause matches, and
/// - a builder function that creates the widget for that matching value.
///
/// Clauses are evaluated in order, and the first matching clause is used.
///
/// Example:
/// ```dart
/// final CondLetClause<int> positiveClause = (
///   (value) => value > 0,
///   (context, value) => Text('Positive: $value'),
/// );
/// ```
typedef CondLetClause<T> = (bool Function(T value), Widget Function(BuildContext context, T value));

/// Conditionally builds a widget from the first matching clause for a non-null
/// [value].
///
/// [CondLet] is useful when you want to branch on a nullable value inline in a
/// widget tree without writing a separate `if`/`switch` block in `build`.
/// When [value] is non-null, each entry in [clauses] is evaluated in order. The
/// first clause whose predicate returns `true` is used to build the result.
///
/// If [value] is `null`, [fallback] is returned immediately. If [value] is
/// non-null but no clause matches, [orElse] is called when provided; otherwise
/// [fallback] is returned.
///
/// This widget works well for small, readable UI decisions such as displaying
/// a status label, rendering different visual treatments for a value range, or
/// choosing a branch for a loaded optional model.
///
/// Example:
/// ```dart
/// CondLet<int>(
///   value: score,
///   clauses: [
///     (
///       (value) => value >= 90,
///       (context, value) => const Text('Excellent'),
///     ),
///     (
///       (value) => value >= 60,
///       (context, value) => const Text('Passed'),
///     ),
///   ],
///   orElse: (context, value) => const Text('Needs improvement'),
/// )
/// ```
///
/// In this example, `score` is checked against each clause in order. The first
/// matching builder is returned. If `score` is `null`, or if no clause matches
/// and [orElse] is omitted, [fallback] is used instead.
class CondLet<T> extends StatelessWidget {
  /// Creates a widget that evaluates [clauses] against [value].
  ///
  /// The [value] and [clauses] arguments are required.
  ///
  /// If [value] is `null`, [fallback] is returned.
  /// If [value] is non-null, the first matching clause in [clauses] is used.
  /// If no clause matches, [orElse] is called when provided; otherwise,
  /// [fallback] is returned.
  const CondLet({
    super.key,
    required this.value,
    required this.clauses,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The optional value used to evaluate conditional branches.
  ///
  /// When this is `null`, no clauses are evaluated and [fallback] is returned.
  /// When this is non-null, it is passed to each clause predicate in [clauses].
  final T? value;

  /// The ordered list of predicate-and-builder pairs used to choose a branch.
  ///
  /// Each clause receives the non-null [value]. The first clause whose test
  /// returns `true` provides the widget that is rendered.
  ///
  /// Clauses are evaluated from first to last.
  final List<CondLetClause<T>> clauses;

  /// Builds the widget to render when [value] is non-null and no clause matches.
  ///
  /// The `context` argument is the current build context.
  /// The `value` argument is the non-null value from [value].
  ///
  /// If this is omitted and no clause matches, [fallback] is returned instead.
  final Widget Function(BuildContext context, T value)? orElse;

  /// The widget returned when [value] is `null`, or when no clause matches and
  /// [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v == null) return fallback;
    for (final (test, builder) in clauses) {
      if (test(v)) return builder(context, v);
    }
    return orElse?.call(context, v) ?? fallback;
  }
}

/// Signature for a single case used by [CondpValue].
///
/// Each case contains:
/// - a `test` value of type [P]
/// - a `builder` that is invoked when that `test` matches the current [value]
///
/// The `builder` receives the current [BuildContext], the matching `test`, and
/// the current `value`, and must return the widget to display.
typedef CondpValueCase<P, V> = (P test, Widget Function(BuildContext context, P test, V value));

/// A widget that selects the first matching case for a value and builds it.
///
/// [CondpValue] evaluates each entry in [cases] in order using [predicate].
/// When a case matches, its builder is called and the resulting widget is
/// returned.
///
/// If no case matches:
/// - [orElse] is called when provided
/// - otherwise [fallback] is returned
///
/// This is useful when you want lightweight, ordered, declarative branching in
/// the widget tree without introducing a larger `switch`-style widget.
///
/// ## Example
///
/// ```dart
/// CondpValue<String, int>(
///   value: 72,
///   predicate: (test, value) => value >= int.parse(test),
///   cases: [
///     ('90', (context, test, value) => const Text('Excellent')),
///     ('75', (context, test, value) => const Text('Good')),
///     ('60', (context, test, value) => const Text('Passing')),
///   ],
///   orElse: (context, value) => Text('Score: $value'),
/// )
/// ```
///
/// In the example above, the widget returns the builder for the first case whose
/// `test` satisfies [predicate] for the current [value].
class CondpValue<P, V> extends StatelessWidget {
  /// Creates a widget that renders the first case matching [value].
  ///
  /// The [predicate], [value], and [cases] arguments are required.
  ///
  /// The [predicate] is used to determine whether a case's test value matches
  /// the current [value].
  ///
  /// The [value] is the input evaluated against each case.
  ///
  /// The [cases] are checked in order, and the first matching case is built.
  ///
  /// The optional [orElse] builder is used when no case matches.
  ///
  /// The [fallback] widget is returned when no case matches and [orElse] is
  /// not provided. Defaults to [SizedBox.shrink].
  const CondpValue({
    super.key,
    required this.predicate,
    required this.value,
    required this.cases,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// Returns whether the provided `test` matches the current [value].
  ///
  /// This callback is evaluated for each case in [cases], in order, until a
  /// match is found.
  final bool Function(P test, V value) predicate;

  /// The value evaluated against each case.
  final V value;

  /// The ordered list of cases to test.
  ///
  /// Each case contains a test value and a builder. The first case for which
  /// [predicate] returns `true` is used.
  final List<CondpValueCase<P, V>> cases;

  /// Builds a widget when no case in [cases] matches [value].
  ///
  /// When provided, this takes precedence over [fallback].
  final Widget Function(BuildContext context, V value)? orElse;

  /// The widget returned when no case matches and [orElse] is `null`.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    for (final (test, builder) in cases) {
      if (predicate(test, value)) {
        return builder(context, test, value);
      }
    }
    return orElse?.call(context, value) ?? fallback;
  }
}

/// Conditionally builds a widget by matching a non-null [value] against a map of
/// exact cases.
///
/// [CaseLet] looks up [value] in [cases] and, when a matching entry is found,
/// calls the associated builder with the current [BuildContext] and matched
/// value. When [value] is `null`, [fallback] is returned immediately.
///
/// If [value] is non-null but no matching case exists, [orElse] is called when
/// provided. Otherwise, [fallback] is returned.
///
/// This widget is useful for expressing small, inline value-based branching in a
/// widget tree without writing a `switch` or a chain of conditional statements.
///
/// Example:
/// ```dart
/// CaseLet<String>(
///   value: status,
///   cases: <String, Widget Function(BuildContext, String)>{
///     'loading': (context, value) => const Text('Loading...'),
///     'success': (context, value) => const Text('Done'),
///     'error': (context, value) => const Text('Something went wrong'),
///   },
///   orElse: (context, value) => Text('Unknown status: $value'),
/// )
/// ```
///
/// In this example, the widget associated with the current `status` is rendered
/// when a matching case exists. If `status` is `null`, or if it is unmatched and
/// [orElse] is not provided, [fallback] is used instead.
class CaseLet<T> extends StatelessWidget {
  /// Creates a widget that renders a branch based on an exact match for [value].
  ///
  /// The [value] and [cases] arguments are required.
  ///
  /// If [value] is `null`, [fallback] is returned.
  /// If [value] is non-null and exists as a key in [cases], the corresponding
  /// builder is called.
  /// If [value] is non-null and does not exist in [cases], [orElse] is called
  /// when provided; otherwise [fallback] is returned.
  const CaseLet({
    super.key,
    required this.value,
    required this.cases,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The nullable value used to select a builder from [cases].
  ///
  /// When this value is `null`, no case lookup is performed and [fallback] is
  /// returned.
  final T? value;

  /// The set of exact-match builders keyed by possible [value]s.
  ///
  /// When [value] is non-null and present as a key in this map, the associated
  /// builder is called with the current build context and matched value.
  final Map<T, Widget Function(BuildContext context, T value)> cases;

  /// Builds the widget for a non-null [value] that does not match any entry in
  /// [cases].
  ///
  /// The `context` argument is the current build context.
  /// The `value` argument is the non-null unmatched value from [value].
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context, T value)? orElse;

  /// The widget returned when [value] is `null` or when no matching case is
  /// found and [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v == null) return fallback;
    final builder = cases[v];
    if (builder != null) return builder(context, v);
    return orElse?.call(context, v) ?? fallback;
  }
}

/// Selects a widget to build based on an exact match for [value].
///
/// `Case` looks up [value] in [cases] and, when a matching entry is found,
/// invokes the associated builder with the current [BuildContext]. If no match
/// exists, it falls back to [orElse] when provided, or to [fallback]
/// otherwise.
///
/// This widget is useful when you want lightweight, declarative branching in a
/// widget tree without writing an explicit `switch` or chain of `if`
/// statements inside `build`.
///
/// Example:
///
/// ```dart
/// Case<String>(
///   value: status,
///   cases: {
///     'loading': (context) => const CircularProgressIndicator(),
///     'success': (context) => const Text('Done'),
///     'error': (context) => const Text('Something went wrong'),
///   },
///   orElse: (context) => const Text('Unknown status'),
/// )
/// ```
///
/// In this example, the widget associated with the current `status` value is
/// built. If `status` is not present in [cases], the [orElse] builder is used.
class Case<T> extends StatelessWidget {
  /// Creates a widget that builds the branch matching [value].
  ///
  /// The [value] and [cases] arguments are required.
  ///
  /// If [value] does not match any key in [cases], [orElse] is invoked when
  /// provided. If [orElse] is `null`, [fallback] is returned instead.
  const Case({
    super.key,
    required this.value,
    required this.cases,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The value used to select a builder from [cases].
  ///
  /// A builder is chosen only when this value is equal to one of the keys in
  /// [cases].
  final T value;

  /// The mapping of possible values to widget builders.
  ///
  /// Each key represents a candidate match for [value]. When a matching key is
  /// found, its builder is called with the current [BuildContext], and the
  /// returned widget becomes this widget's result.
  final Map<T, Widget Function(BuildContext)> cases;

  /// Builds a widget when [value] does not match any key in [cases].
  ///
  /// This callback receives the current [BuildContext]. If this is `null`,
  /// [fallback] is used instead.
  final Widget Function(BuildContext)? orElse;

  /// The widget returned when no case matches and [orElse] is `null`.
  ///
  /// Defaults to an empty [SizedBox.shrink].
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final builder = cases[value];
    if (builder != null) return builder(context);
    return orElse?.call(context) ?? fallback;
  }
}

/// Conditionally builds one of two widget branches based on [predicate].
///
/// `IfPred` evaluates [predicate] against [value] during [build]. If the
/// predicate returns `true`, [builder] is called with the current
/// [BuildContext] and [value]. Otherwise, [orElse] is called when provided;
/// if [orElse] is omitted, [fallback] is returned instead.
///
/// This widget is useful for expressing small, value-driven conditional UI
/// inline in a widget tree without introducing a separate local variable or
/// `if` statement inside `build`.
///
/// Example:
///
/// ```dart
/// IfPred<int>(
///   value: itemCount,
///   predicate: (count) => count > 0,
///   builder: (context, count) => Text('$count items available'),
///   orElse: (context, count) => const Text('No items available'),
/// )
/// ```
///
/// In this example, the positive branch is shown when `itemCount` is greater
/// than zero. Otherwise, the alternate branch is rendered.
///
/// If [orElse] is not provided and [predicate] returns `false`, [fallback] is
/// returned. The default [fallback] is [SizedBox.shrink], which renders an
/// empty box.
class IfPred<T> extends StatelessWidget {
  /// Creates a widget that builds conditionally from [value] using [predicate].
  ///
  /// The [value], [predicate], and [builder] arguments are required.
  ///
  /// During build, [predicate] is evaluated with [value]. When it returns
  /// `true`, [builder] is used. When it returns `false`, [orElse] is called if
  /// provided; otherwise [fallback] is returned.
  const IfPred({
    super.key,
    required this.value,
    required this.predicate,
    required this.builder,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The value evaluated by [predicate] and passed to the branch builders.
  ///
  /// This value is supplied to [predicate] to determine which branch to render.
  /// It is also passed unchanged to [builder] or [orElse], depending on the
  /// result of the predicate check.
  final T value;

  /// Decides whether the primary branch should be built for [value].
  ///
  /// The `value` argument is the same object stored in [value].
  ///
  /// When this callback returns `true`, [builder] is called. When it returns
  /// `false`, [orElse] or [fallback] is used instead.
  final bool Function(T value) predicate;

  /// Builds the widget for the matching branch.
  ///
  /// Called only when [predicate] returns `true` for [value].
  ///
  /// The `context` argument is the current build context.
  /// The `value` argument is the same object stored in [value].
  final Widget Function(BuildContext context, T value) builder;

  /// Builds the widget for the non-matching branch.
  ///
  /// Called only when [predicate] returns `false` for [value].
  ///
  /// The `context` argument is the current build context.
  /// The `value` argument is the same object stored in [value].
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context, T value)? orElse;

  /// The widget returned when [predicate] is `false` and [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    if (predicate(value)) return builder(context, value);
    return orElse?.call(context, value) ?? fallback;
  }
}

/// Conditionally renders [child] based on the result of [predicate].
///
/// `Guard` is useful for simple inline branching in a widget tree when you want
/// to show one widget only if a condition is met, and otherwise return a
/// fallback widget.
///
/// Each time this widget builds, [predicate] is evaluated. If it returns
/// `true`, [child] is returned. If it returns `false`, [orElse] is returned
/// instead.
///
/// Example:
///
/// ```dart
/// Guard(
///   predicate: () => isLoggedIn,
///   child: const Text('Welcome back'),
///   orElse: const Text('Please sign in'),
/// )
/// ```
///
/// In this example, the welcome text is shown only when `isLoggedIn` is `true`.
/// Otherwise, the sign-in prompt is displayed.
///
/// If [orElse] is not provided, it defaults to [SizedBox.shrink], which renders
/// no visible output.
class Guard extends StatelessWidget {
  /// Creates a widget that returns [child] when [predicate] evaluates to `true`.
  ///
  /// The [predicate] and [child] arguments are required.
  ///
  /// If [predicate] evaluates to `false`, [orElse] is returned instead.
  /// The default value for [orElse] is [SizedBox.shrink].
  const Guard({
    super.key,
    required this.predicate,
    required this.child,
    this.orElse = const SizedBox.shrink(),
  });

  /// The condition used to decide which widget to return.
  ///
  /// When this callback returns `true`, [child] is returned.
  /// When this callback returns `false`, [orElse] is returned.
  final bool Function() predicate;

  /// The widget returned when [predicate] evaluates to `true`.
  final Widget child;

  /// The widget returned when [predicate] evaluates to `false`.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget orElse;

  @override
  Widget build(BuildContext context) {
    return predicate() ? child : orElse;
  }
}
