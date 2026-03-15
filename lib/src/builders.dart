import 'package:flutter/widgets.dart';

/// Conditionally builds a widget from a non-null [value] that satisfies
/// [predicate].
///
/// `GuardLet` is useful when you want to render UI only when an optional value is
/// present *and* passes an additional check, without writing a separate null check
/// and conditional branch inside `build`.
///
/// When [value] is non-null and [predicate] returns `true` for that value,
/// [builder] is called with the current [BuildContext] and the non-null value.
/// Otherwise, [orElse] is called when provided. If [orElse] is omitted,
/// [fallback] is returned instead.
///
/// This widget works well for small inline checks such as rendering a badge for a
/// non-empty label, showing details for a valid selection, or displaying a panel
/// only when loaded data meets a minimum condition.
///
/// Example:
/// ```dart
/// GuardLet<String>(
///   value: promoCode,
///   predicate: (code) => code.isNotEmpty,
///   builder: (context, code) => Text('Code applied: $code'),
///   orElse: (context) => const Text('No active code'),
/// )
/// ```
///
/// In this example, the text is shown only when `promoCode` is non-null and not
/// empty. If `promoCode` is `null` or empty, the alternate branch is rendered.
///
/// If [orElse] is not provided and the value does not pass the guard,
/// [fallback] is returned. The default [fallback] is [SizedBox.shrink], which
/// renders an empty box.
class GuardLet<T> extends StatelessWidget {
  /// Creates a widget that builds from [value] only when it is non-null and
  /// satisfies [predicate].
  ///
  /// The [value], [predicate], and [builder] arguments are required.
  ///
  /// During build, [value] is first checked for `null`. If it is non-null,
  /// [predicate] is evaluated with that value. When the predicate returns `true`,
  /// [builder] is used. Otherwise, [orElse] is called if provided; if not,
  /// [fallback] is returned.
  const GuardLet({
    super.key,
    required this.value,
    required this.predicate,
    required this.builder,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The optional value evaluated by [predicate] and, when accepted, passed to
  /// [builder].
  ///
  /// When this value is `null`, [predicate] is not called and [orElse] or
  /// [fallback] is used instead.
  final T? value;

  /// Decides whether the non-null [value] should be used to build the primary
  /// branch.
  ///
  /// This callback is invoked only when [value] is not `null`.
  ///
  /// The `value` argument is the non-null value from [value]. When this callback
  /// returns `true`, [builder] is called. When it returns `false`, [orElse] or
  /// [fallback] is used instead.
  final bool Function(T value) predicate;

  /// Builds the widget for a non-null [value] that satisfies [predicate].
  ///
  /// Called only when [value] is not `null` and [predicate] returns `true`.
  ///
  /// The `context` argument is the current build context.
  /// The `value` argument is the non-null value from [value].
  final Widget Function(BuildContext context, T value) builder;

  /// Builds the widget for the branch where [value] is `null` or does not satisfy
  /// [predicate].
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context)? orElse;

  /// The widget returned when [value] is `null` or when [predicate] returns
  /// `false` and [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v != null && predicate(v)) {
      return builder(context, v);
    }
    return orElse?.call(context) ?? fallback;
  }
}

/// A widget that builds one branch when any value in [tests] is `true`.
///
/// `AnyOf` is useful for compact, inline conditional rendering when several
/// boolean conditions can activate the same UI branch. During [build], the
/// values in [tests] are evaluated with `any`, and [builder] is called if at
/// least one test is `true`.
///
/// If no values in [tests] are `true`, [orElse] is called when provided.
/// Otherwise, [fallback] is returned.
///
/// This is handy for cases such as showing a banner when any validation error,
/// loading state, or feature flag is active.
///
/// Example:
///
/// ```dart
/// AnyOf(
///   tests: [isSaving, hasWarning, showHint],
///   builder: (context) => const Text('Attention needed'),
///   orElse: (context) => const Text('All clear'),
/// )
/// ```
///
/// In this example, the `Attention needed` text is shown when at least one
/// value in `tests` is `true`. If none match, the alternate branch is built.
///
/// If [orElse] is omitted and no test matches, [fallback] is returned. The
/// default [fallback] is [SizedBox.shrink], which renders an empty box.
class AnyOf extends StatelessWidget {
  /// Creates a widget that renders [builder] when any value in [tests] is
  /// `true`.
  ///
  /// The [tests] and [builder] arguments are required.
  ///
  /// If no value in [tests] is `true`, [orElse] is called when provided.
  /// Otherwise, [fallback] is returned.
  const AnyOf({
    super.key,
    required this.tests,
    required this.builder,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The boolean values evaluated to determine whether the primary branch
  /// should be built.
  ///
  /// If at least one value in this list is `true`, [builder] is called during
  /// build. If all values are `false`, [orElse] or [fallback] is used instead.
  final List<bool> tests;

  /// Builds the widget to display when any value in [tests] is `true`.
  ///
  /// The `context` argument is the current build context.
  final Widget Function(BuildContext context) builder;

  /// Builds the widget to display when no value in [tests] is `true`.
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context)? orElse;

  /// The widget returned when no value in [tests] is `true` and [orElse] is not
  /// provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return tests.any((x) => x) ? builder(context) : (orElse?.call(context) ?? fallback);
  }
}

/// Builds a widget only when every value in [tests] is `true`.
///
/// `AllOf` is useful for compact, inline conditional rendering when a widget
/// should appear only if a group of boolean conditions all pass. During
/// [build], each value in [tests] is evaluated using [Iterable.every]. If all
/// entries are `true`, [builder] is called and its result is returned.
///
/// If any value in [tests] is `false`, [orElse] is called when provided.
/// Otherwise, [fallback] is returned.
///
/// This widget works well for small UI gates such as showing content only when
/// permissions, loading state, and validation flags are all satisfied.
///
/// Example:
///
/// ```dart
/// AllOf(
///   tests: [isSignedIn, hasProfile, !isLoading],
///   builder: (context) => const Text('Account ready'),
///   orElse: (context) => const Text('Requirements not met'),
/// )
/// ```
///
/// In this example, the `Account ready` text is shown only when all conditions
/// in [tests] are `true`. If any condition fails, the alternate branch is
/// rendered instead.
///
/// If [orElse] is omitted and not all conditions pass, [fallback] is returned.
/// The default [fallback] is [SizedBox.shrink], which renders an empty box.
class AllOf extends StatelessWidget {
  /// Creates a widget that renders [builder] only when every value in [tests]
  /// is `true`.
  ///
  /// The [tests] and [builder] arguments are required.
  ///
  /// If all values in [tests] are `true`, [builder] is called.
  /// If any value is `false`, [orElse] is called when provided; otherwise
  /// [fallback] is returned.
  const AllOf({
    super.key,
    required this.tests,
    required this.builder,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The boolean conditions that determine whether the primary branch is built.
  ///
  /// The [builder] branch is used only when every value in this list is `true`.
  /// If at least one value is `false`, [orElse] or [fallback] is used instead.
  final List<bool> tests;

  /// Builds the widget to display when all values in [tests] are `true`.
  ///
  /// The `context` argument is the current build context.
  final Widget Function(BuildContext context) builder;

  /// Builds the widget to display when not all values in [tests] are `true`.
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context)? orElse;

  /// The widget returned when any value in [tests] is `false` and [orElse] is
  /// not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return tests.every((x) => x) ? builder(context) : (orElse?.call(context) ?? fallback);
  }
}

/// Builds a widget only when none of the values in [tests] are `true`.
///
/// `NoneOf` is useful when you want to render a branch only if every condition
/// in a collection is false. During [build], it checks [tests] with
/// [Iterable.every]. If all values are `false`, [builder] is invoked and its
/// result is returned.
///
/// If any value in [tests] is `true`, [orElse] is called when provided.
/// Otherwise, [fallback] is returned.
///
/// This widget works well for compact "show this only when no flags are active"
/// cases, such as empty-state messages, mutually exclusive status indicators,
/// or UI that should appear only when no validation errors are present.
///
/// Example:
///
/// ```dart
/// NoneOf(
///   tests: [isLoading, hasError, isEmpty],
///   builder: (context) => const Text('Content is ready'),
///   orElse: (context) => const Text('Unavailable'),
/// )
/// ```
///
/// In this example, `Content is ready` is shown only when `isLoading`,
/// `hasError`, and `isEmpty` are all `false`.
class NoneOf extends StatelessWidget {
  /// Creates a widget that renders [builder] only when all values in [tests]
  /// are `false`.
  ///
  /// The [tests] and [builder] arguments are required.
  ///
  /// If any value in [tests] is `true`, [orElse] is called when provided.
  /// Otherwise, [fallback] is returned.
  const NoneOf({
    super.key,
    required this.tests,
    required this.builder,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The boolean values evaluated to decide which branch to build.
  ///
  /// When every value in this list is `false`, [builder] is called.
  /// If at least one value is `true`, [orElse] or [fallback] is used instead.
  final List<bool> tests;

  /// Builds the widget to display when none of the values in [tests] are `true`.
  ///
  /// The `context` argument is the current build context.
  final Widget Function(BuildContext context) builder;

  /// Builds the widget to display when any value in [tests] is `true`.
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context)? orElse;

  /// The widget returned when any value in [tests] is `true` and [orElse] is
  /// not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return tests.every((x) => !x) ? builder(context) : (orElse?.call(context) ?? fallback);
  }
}

/// Builds a list of widgets from [items] and passes them to [layoutBuilder].
///
/// `Reduce` is useful when you want to map a collection of values into widgets
/// and then compose them with a custom parent layout in a single, reusable
/// widget. During [build], each value in [items] is converted into a widget by
/// [itemBuilder], and the resulting list is provided to [layoutBuilder].
///
/// This can help keep widget trees concise when the item-to-widget mapping and
/// final layout should stay close together.
///
/// Example:
///
/// ```dart
/// Reduce<String>(
///   items: const ['One', 'Two', 'Three'],
///   itemBuilder: (context, item) => Text(item),
///   layoutBuilder: (context, children) {
///     return Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: children,
///     );
///   },
/// )
/// ```
///
/// In this example, each string is converted to a [Text] widget and the
/// resulting widgets are arranged in a [Column].
class Reduce<T> extends StatelessWidget {
  /// Creates a widget that maps [items] with [itemBuilder] and combines the
  /// results with [layoutBuilder].
  ///
  /// The [items], [itemBuilder], and [layoutBuilder] arguments are required.
  const Reduce({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.layoutBuilder,
  });

  /// The values to convert into child widgets.
  ///
  /// Each item in this iterable is passed to [itemBuilder] during [build], in
  /// iteration order.
  final Iterable<T> items;

  /// Builds the parent widget from the list of mapped child widgets.
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument is the ordered list of widgets produced by
  /// [itemBuilder] from [items].
  final Widget Function(BuildContext context, List<Widget> children) layoutBuilder;

  /// Builds a widget for a single value in [items].
  ///
  /// The `context` argument is the current build context.
  /// The `item` argument is one value from [items].
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final children = items.map((item) => itemBuilder(context, item)).toList();
    return layoutBuilder(context, children);
  }
}

/// Builds a list of widgets from [items] with access to each item's index, then
/// passes the resulting children to [layoutBuilder].
///
/// `MapIndexed` is useful when you want to transform an iterable into widgets
/// while also using each item's position, without manually writing a loop inside
/// `build`. It first creates a widget for every value in [items] using
/// [itemBuilder], then hands the full list of built children to [layoutBuilder]
/// to determine the final layout.
///
/// This can help keep widget code compact and readable for cases such as
/// rendering indexed rows, separators, labels, or numbered content.
///
/// Example:
///
/// ```dart
/// MapIndexed<String>(
///   items: const ['Apples', 'Bananas', 'Cherries'],
///   itemBuilder: (context, index, item) {
///     return Text('${index + 1}. $item');
///   },
///   layoutBuilder: (context, children) {
///     return Column(children: children);
///   },
/// )
/// ```
///
/// In this example, each string is converted into a numbered `Text` widget, and
/// the full set of children is arranged in a `Column`.
class MapIndexed<T> extends StatelessWidget {
  /// Creates a widget that builds children from [items] and lays them out using
  /// [layoutBuilder].
  ///
  /// The [items], [itemBuilder], and [layoutBuilder] arguments are required.
  ///
  /// Each item in [items] is passed to [itemBuilder] along with its zero-based
  /// index. The resulting widgets are collected in order and provided to
  /// [layoutBuilder].
  const MapIndexed({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.layoutBuilder,
  });

  /// The values to transform into widgets.
  ///
  /// Items are iterated in their natural iteration order. Each item is passed to
  /// [itemBuilder] together with its zero-based index.
  final Iterable<T> items;

  /// Builds a widget for each item in [items].
  ///
  /// The `context` argument is the current build context.
  /// The `index` argument is the zero-based position of the item in [items].
  /// The `item` argument is the current value from [items].
  final Widget Function(BuildContext context, int index, T item) itemBuilder;

  /// Builds the final layout from the widgets produced by [itemBuilder].
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument contains the widgets built from [items], in the same
  /// iteration order as the source iterable.
  final Widget Function(BuildContext context, List<Widget> children) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var index = 0;
    for (final item in items) {
      children.add(itemBuilder(context, index, item));
      index++;
    }
    return layoutBuilder(context, children);
  }
}

/// Builds a layout from the non-null widgets produced for each value in [items].
///
/// `Keep` iterates through [items] during [build], calls [itemBuilder] for each
/// item, and collects only the widgets whose result is non-null. The resulting
/// list is then passed to [layoutBuilder], which is responsible for arranging
/// those children into the final widget tree.
///
/// This is useful when you want lightweight, declarative filtering and layout in
/// a single widget without manually building an intermediate list.
///
/// Example:
///
/// ```dart
/// Keep<String>(
///   items: const ['apple', '', 'banana', 'pear'],
///   itemBuilder: (context, item) {
///     if (item.isEmpty) return null;
///     return Text(item);
///   },
///   layoutBuilder: (context, children) {
///     return Column(children: children);
///   },
/// )
/// ```
///
/// In this example, only the non-empty strings produce widgets. The resulting
/// children are then arranged in a [Column].
class Keep<T> extends StatelessWidget {
  /// Creates a widget that builds and keeps only the non-null results from
  /// [itemBuilder], then passes them to [layoutBuilder].
  ///
  /// The [items], [itemBuilder], and [layoutBuilder] arguments are required.
  const Keep({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.layoutBuilder,
  });

  /// The values to iterate over when building child widgets.
  ///
  /// Each item in this iterable is passed to [itemBuilder] in order.
  final Iterable<T> items;

  /// Builds a widget for a given item in [items].
  ///
  /// The `context` argument is the current build context.
  /// The `item` argument is the current value from [items].
  ///
  /// If this returns `null`, that item is skipped and no child is added for it.
  final Widget? Function(BuildContext context, T item) itemBuilder;

  /// Arranges the collected non-null children into the final widget.
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument contains the widgets returned by [itemBuilder],
  /// excluding any `null` results.
  final Widget Function(BuildContext context, List<Widget> children) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final item in items) {
      final built = itemBuilder(context, item);
      if (built != null) children.add(built);
    }
    return layoutBuilder(context, children);
  }
}

/// Builds widgets from [items] while preserving each item's original index,
/// then hands the resulting children to [layout].
///
/// [KeepIndexed] is useful when you want to map an iterable into widgets with
/// access to both the item and its index, while still allowing some items to be
/// skipped. For each value in [items], [itemBuilder] is called with the current
/// [BuildContext], the zero-based index, and the item itself.
///
/// If [itemBuilder] returns `null` for an item, that item contributes no widget
/// to the final output. All non-null widgets are collected and passed to
/// [layout], which is responsible for arranging them.
///
/// This can be helpful for building indexed rows, filtered lists, or grouped UI
/// where the original position of each item still matters even if some entries
/// are omitted.
///
/// Example:
///
/// ```dart
/// KeepIndexed<String>(
///   items: const ['Alpha', 'Beta', 'Gamma'],
///   itemBuilder: (context, index, item) {
///     if (index.isOdd) return null;
///     return Text('$index: $item');
///   },
///   layout: (context, children) {
///     return Column(children: children);
///   },
/// )
/// ```
///
/// In this example, only items at even indexes are rendered, and the resulting
/// widgets are arranged in a [Column].
class KeepIndexed<T> extends StatelessWidget {
  /// Creates a widget that builds children from [items] using [itemBuilder] and
  /// arranges them with [layout].
  ///
  /// The [items], [itemBuilder], and [layout] arguments are required.
  const KeepIndexed({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.layout,
  });

  /// The values to iterate over when building child widgets.
  ///
  /// Each item is visited in iteration order and paired with its zero-based
  /// index before being passed to [itemBuilder].
  final Iterable<T> items;

  /// Builds a widget for an item in [items].
  ///
  /// The `context` argument is the current build context.
  /// The `index` argument is the zero-based position of the item in [items].
  /// The `item` argument is the current value from [items].
  ///
  /// Returning `null` skips that item so it is not included in the list passed
  /// to [layout].
  final Widget? Function(BuildContext context, int index, T item) itemBuilder;

  /// Arranges the non-null widgets produced by [itemBuilder].
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument contains all non-null widgets returned by
  /// [itemBuilder], in the same order they were built.
  final Widget Function(BuildContext context, List<Widget> children) layout;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var index = 0;
    for (final item in items) {
      final built = itemBuilder(context, index, item);
      if (built != null) children.add(built);
      index++;
    }
    return layout(context, children);
  }
}

/// A stateless helper widget that inserts separator widgets between item widgets
/// and delegates the final arrangement to a custom layout builder.
///
/// This is useful when you want the behavior of an "interspersed list" without
/// committing to a specific layout such as a [Column], [Row], or [Wrap].
/// [Interpose] builds each item using [itemBuilder], inserts separators from
/// [separatorBuilder] between consecutive items, and then passes the resulting
/// list of children to [layoutBuilder].
///
/// The [separatorBuilder] is only called between items, never before the first
/// item or after the last item.
///
/// Example:
///
/// ```dart
/// Interpose<String>(
///   items: const ['Apples', 'Bananas', 'Cherries'],
///   itemBuilder: (context, item) => Text(item),
///   separatorBuilder: (context, index) => const SizedBox(width: 8),
///   layout: (context, children) => Row(children: children),
/// )
/// ```
///
/// In this example, the three text widgets are displayed in a [Row] with a
/// fixed gap between each item.
class Interpose<T> extends StatelessWidget {
  /// Creates a widget that inserts separators between built items and hands the
  /// resulting children to a custom layout builder.
  ///
  /// All arguments are required:
  /// - [items] provides the source values to render.
  /// - [itemBuilder] builds a widget for each item in [items].
  /// - [separatorBuilder] builds a widget between consecutive items.
  /// - [layoutBuilder] arranges the final list of item and separator widgets.
  const Interpose({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.separatorBuilder,
    required this.layoutBuilder,
  });

  /// The source items to render.
  ///
  /// Each value in this iterable is passed to [itemBuilder] in iteration order.
  final Iterable<T> items;

  /// Builds a widget for each value in [items].
  ///
  /// The [context] is the build context for this widget, and [item] is the
  /// current value from [items].
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Builds the separator widget inserted between consecutive items.
  ///
  /// The [context] is the build context for this widget, and [index] is the
  /// zero-based separator index. For example, the separator between the first
  /// and second items receives `0`.
  final Widget Function(BuildContext context, int index) separatorBuilder;

  /// Arranges the fully built list of item and separator widgets.
  ///
  /// The [context] is the build context for this widget, and [children]
  /// contains the widgets produced by [itemBuilder] and [separatorBuilder] in
  /// display order.
  final Widget Function(BuildContext context, List<Widget> children) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var index = 0;
    for (final item in items) {
      if (index > 0) {
        children.add(separatorBuilder(context, index - 1));
      }
      children.add(itemBuilder(context, item));
      index++;
    }
    return layoutBuilder(context, children);
  }
}

/// Builds a widget collection from the items in [items] that satisfy [predicate].
///
/// `Filter` is useful when you want to render only a subset of values from an
/// iterable without first creating an intermediate widget list outside the
/// widget tree. During [build], each item in [items] is evaluated with
/// [predicate]. For every matching item, [itemBuilder] is called and the
/// resulting widgets are passed to [layoutBuilder].
///
/// This widget works well for simple declarative filtering, such as showing
/// only enabled actions, visible menu entries, or search results that match the
/// current query.
///
/// Example:
///
/// ```dart
/// Filter<String>(
///   items: const ['apple', 'banana', 'avocado', 'pear'],
///   predicate: (item) => item.startsWith('a'),
///   itemBuilder: (context, item) => Text(item),
///   layoutBuilder: (context, children) {
///     return Column(children: children);
///   },
/// )
/// ```
///
/// In this example, only the items beginning with `'a'` are converted into
/// `Text` widgets and arranged in a `Column`.
class Filter<T> extends StatelessWidget {
  /// Creates a widget that filters [items], builds widgets for the matching
  /// values, and arranges them with [layoutBuilder].
  ///
  /// The [items], [predicate], [itemBuilder], and [layoutBuilder] arguments are
  /// required.
  const Filter({
    super.key,
    required this.items,
    required this.predicate,
    required this.itemBuilder,
    required this.layoutBuilder,
  });

  /// The source values to evaluate and potentially render.
  ///
  /// Each item in this iterable is checked with [predicate] during [build].
  final Iterable<T> items;

  /// Decides whether a given item from [items] should be included.
  ///
  /// The `item` argument is the current value being evaluated from [items].
  /// When this returns `true`, [itemBuilder] is called for that item.
  final bool Function(T item) predicate;

  /// Builds a widget for each item that satisfies [predicate].
  ///
  /// The `context` argument is the current build context.
  /// The `item` argument is a value from [items] for which [predicate] returned
  /// `true`.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Builds the final layout from the widgets produced by [itemBuilder].
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument contains the widgets created for all matching
  /// items, in the same order they were encountered in [items].
  final Widget Function(BuildContext context, List<Widget> children) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final item in items) {
      if (predicate(item)) {
        children.add(itemBuilder(context, item));
      }
    }
    return layoutBuilder(context, children);
  }
}

/// Builds a widget tree from [items] after excluding elements that match
/// [predicate].
///
/// `Remove` is useful when you want to filter a collection inline in the widget
/// tree without first creating an intermediate list in surrounding build logic.
/// During [build], each item in [items] is evaluated with [predicate]. Items for
/// which [predicate] returns `true` are skipped. All remaining items are
/// converted to widgets with [itemBuilder], and the resulting list is passed to
/// [layoutBuilder].
///
/// This widget works well for lightweight list rendering where a small filter
/// should remain close to the UI declaration, such as hiding archived entries,
/// dismissed notices, or disabled actions.
///
/// Example:
///
/// ```dart
/// Remove<String>(
///   items: const ['Inbox', 'Archived', 'Drafts'],
///   predicate: (item) => item == 'Archived',
///   itemBuilder: (context, item) => Text(item),
///   layout: (context, children) {
///     return Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: children,
///     );
///   },
/// )
/// ```
///
/// In this example, the `'Archived'` item is removed before the remaining items
/// are built into `Text` widgets and arranged in a `Column`.
class Remove<T> extends StatelessWidget {
  /// Creates a widget that filters [items] using [predicate], builds widgets for
  /// the remaining items with [itemBuilder], and arranges them with [layoutBuilder].
  ///
  /// The [items], [predicate], [itemBuilder], and [layoutBuilder] arguments are
  /// required.
  const Remove({
    super.key,
    required this.items,
    required this.predicate,
    required this.itemBuilder,
    required this.layoutBuilder,
  });

  /// The source items to evaluate and render.
  ///
  /// Each item is checked with [predicate] during build. Items that do not match
  /// the predicate are passed to [itemBuilder].
  final Iterable<T> items;

  /// Returns whether an item should be removed from the rendered output.
  ///
  /// The `item` argument is the current element from [items].
  ///
  /// When this callback returns `true`, the item is excluded.
  /// When it returns `false`, the item is built with [itemBuilder].
  final bool Function(T item) predicate;

  /// Builds a widget for an item that was not removed.
  ///
  /// The `context` argument is the current build context.
  /// The `item` argument is an element from [items] for which [predicate]
  /// returned `false`.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Arranges the widgets produced from the filtered items.
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument contains the widgets built by [itemBuilder], in the
  /// same order as their corresponding items appeared in [items].
  final Widget Function(BuildContext context, List<Widget> children) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final item in items) {
      if (!predicate(item)) {
        children.add(itemBuilder(context, item));
      }
    }
    return layoutBuilder(context, children);
  }
}

/// Partitions [items] into two groups and builds a widget from the result.
///
/// `Partition` is useful when you want to split a collection into matching and
/// non-matching items inline in a widget tree, then render both groups together
/// without writing the partitioning logic manually inside `build`.
///
/// During [build], each item in [items] is evaluated with [predicate]. Items for
/// which [predicate] returns `true` are collected into the matched list, and all
/// remaining items are collected into the unmatched list. Both lists are then
/// passed to [layoutBuilder].
///
/// This can help keep widget code readable for simple grouped layouts such as
/// showing completed and pending tasks, enabled and disabled actions, or visible
/// and hidden entries.
///
/// Example:
///
/// ```dart
/// Partition<String>(
///   items: const ['Apples', 'Bananas', 'Avocados', 'Berries'],
///   predicate: (item) => item.startsWith('A'),
///   layoutBuilder: (context, matched, unmatched) {
///     return Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: [
///         Text('Starts with A: ${matched.join(', ')}'),
///         Text('Everything else: ${unmatched.join(', ')}'),
///       ],
///     );
///   },
/// )
/// ```
///
/// In this example, items beginning with `'A'` are placed in `matched`, while
/// the rest are placed in `unmatched`.
class Partition<T> extends StatelessWidget {
  /// Creates a widget that partitions [items] using [predicate] and builds the
  /// result with [layoutBuilder].
  ///
  /// The [items], [predicate], and [layoutBuilder] arguments are required.
  const Partition({
    super.key,
    required this.items,
    required this.predicate,
    required this.layoutBuilder,
  });

  /// The items to split into matched and unmatched groups.
  ///
  /// Each item is visited once during [build] and evaluated with [predicate].
  final Iterable<T> items;

  /// Decides whether an item belongs in the matched group.
  ///
  /// The `item` argument is the current value from [items].
  ///
  /// Returns `true` to place the item in the matched list passed to
  /// [layoutBuilder], or `false` to place it in the unmatched list.
  final bool Function(T item) predicate;

  /// Builds a widget from the partitioned items.
  ///
  /// The `context` argument is the current build context.
  /// The `matched` argument contains all items from [items] for which
  /// [predicate] returned `true`, in iteration order.
  /// The `unmatched` argument contains all remaining items, also in iteration
  /// order.
  final Widget Function(
    BuildContext context,
    List<T> matched,
    List<T> unmatched,
  ) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final matched = <T>[];
    final unmatched = <T>[];
    for (final item in items) {
      (predicate(item) ? matched : unmatched).add(item);
    }
    return layoutBuilder(context, matched, unmatched);
  }
}

/// A widget that splits [items] into two lists and builds a layout from them.
///
/// Items are added to the `leading` list for as long as [predicate] returns
/// `true`. Once an item does not satisfy [predicate], that item and every item
/// after it are added to the `trailing` list.
///
/// This is useful when a collection needs to be divided at the first boundary
/// where a condition is no longer met, such as separating pinned content from
/// regular content or grouping an initial run of matching items.
///
/// The resulting `leading` and `trailing` lists are passed to [layoutBuilder].
///
/// Example:
///
/// ```dart
/// SplitWith<int>(
///   items: const [1, 2, 3, 0, 4, 5],
///   predicate: (item) => item > 0,
///   layoutBuilder: (context, leading, trailing) {
///     return Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: [
///         Text('Leading: ${leading.join(', ')}'),
///         Text('Trailing: ${trailing.join(', ')}'),
///       ],
///     );
///   },
/// )
/// ```
///
/// In this example, `leading` contains `1, 2, 3` and `trailing` contains
/// `0, 4, 5`.
class SplitWith<T> extends StatelessWidget {
  /// Creates a [SplitWith] widget.
  ///
  /// The [items], [predicate], and [layoutBuilder] arguments are required.
  const SplitWith({
    super.key,
    required this.items,
    required this.predicate,
    required this.layoutBuilder,
  });

  /// The items to evaluate and split.
  ///
  /// Items are processed in iteration order.
  final Iterable<T> items;

  /// Returns whether an item should remain in the leading group.
  ///
  /// While this returns `true`, items are added to the leading list. After the
  /// first `false` result, all remaining items are added to the trailing list
  /// without further attempts to keep them in the leading list.
  final bool Function(T item) predicate;

  /// Builds a widget from the split item lists.
  ///
  /// The [context] is the current build context.
  ///
  /// The `leading` argument contains the initial consecutive items that matched
  /// [predicate].
  ///
  /// The `trailing` argument contains the first non-matching item and every
  /// item after it.
  final Widget Function(
    BuildContext context,
    List<T> leading,
    List<T> trailing,
  ) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final leading = <T>[];
    final trailing = <T>[];
    var splitting = false;

    for (final item in items) {
      if (!splitting && predicate(item)) {
        leading.add(item);
      } else {
        splitting = true;
        trailing.add(item);
      }
    }

    return layoutBuilder(context, leading, trailing);
  }
}

/// Groups [items] by a computed key and delegates rendering to [layoutBuilder].
///
/// `GroupBy` is useful when you want to organize a flat collection into grouped
/// buckets during build and then render those groups with a custom widget
/// layout. Each item in [items] is passed to [keyOf] to determine its group,
/// and the resulting map is provided to [layoutBuilder].
///
/// Groups are created in iteration order. Items that produce the same key are
/// collected into the same list in the order they appear in [items].
///
/// Example:
///
/// ```dart
/// GroupBy<String, Contact>(
///   items: contacts,
///   keyOf: (contact) => contact.lastName.substring(0, 1).toUpperCase(),
///   layoutBuilder: (context, groups) {
///     return ListView(
///       children: [
///         for (final entry in groups.entries) ...[
///           Padding(
///             padding: const EdgeInsets.symmetric(vertical: 8),
///             child: Text(entry.key),
///           ),
///           for (final contact in entry.value)
///             Text('${contact.firstName} ${contact.lastName}'),
///         ],
///       ],
///     );
///   },
/// )
/// ```
///
/// In this example, contacts are grouped by the first letter of their last
/// name, and each group is rendered as a section in a list.
class GroupBy<K, T> extends StatelessWidget {
  /// Creates a widget that groups [items] using [keyOf] and builds the result
  /// with [layoutBuilder].
  ///
  /// The [items], [keyOf], and [layoutBuilder] arguments are required.
  const GroupBy({
    super.key,
    required this.items,
    required this.keyOf,
    required this.layoutBuilder,
  });

  /// The items to group before building the widget tree.
  ///
  /// Each item is visited in iteration order during [build]. Items that resolve
  /// to the same key through [keyOf] are collected into the same list.
  final Iterable<T> items;

  /// Computes the group key for an item in [items].
  ///
  /// The `item` argument is the current item being processed.
  /// Items that produce equal keys are placed into the same group.
  final K Function(T item) keyOf;

  /// Builds a widget from the grouped items.
  ///
  /// The `context` argument is the current build context.
  /// The `groups` argument is a map where each key is produced by [keyOf] and
  /// each value is the ordered list of items that belong to that group.
  final Widget Function(BuildContext context, Map<K, List<T>> groups) layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final groups = <K, List<T>>{};
    for (final item in items) {
      final key = keyOf(item);
      groups.putIfAbsent(key, () => []).add(item);
    }
    return layoutBuilder(context, groups);
  }
}

/// Builds a widget by reducing [items] into a list of child widgets.
///
/// `Into` starts with an initial list of widgets in [seed], then applies [step]
/// to each item in [items] in order. Each call to [step] receives the current
/// accumulated widget list and the next item, and must return the next
/// accumulated list. After all items have been processed, [layout] is called
/// with the final list of children and its result is returned.
///
/// This is useful when you want to express a small, ordered widget-building
/// pipeline inline, especially when each item may contribute zero, one, or
/// multiple widgets to the final output.
///
/// Example:
///
/// ```dart
/// Into<String>(
///   items: const ['Apples', 'Bananas', 'Cherries'],
///   seed: const [Text('Shopping list')],
///   step: (acc, item) {
///     return [
///       ...acc,
///       Text('• $item'),
///     ];
///   },
///   layout: (context, children) {
///     return Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: children,
///     );
///   },
/// )
/// ```
///
/// In this example, the initial heading from [seed] is combined with one
/// `Text` widget per item, then wrapped in a [Column] by [layout].
class Into<T> extends StatelessWidget {
  /// Creates a widget that folds [items] into a widget list and passes the
  /// result to [layout].
  ///
  /// The [items], [seed], [step], and [layout] arguments are required.
  ///
  /// The [seed] list is copied before accumulation begins, so mutations to the
  /// internal accumulator do not affect the original list instance passed in.
  const Into({
    super.key,
    required this.items,
    required this.seed,
    required this.step,
    required this.layout,
  });

  /// The ordered values to process into the accumulated widget list.
  ///
  /// Each item is visited once, in iteration order, and passed to [step]
  /// together with the current accumulator.
  final Iterable<T> items;

  /// The initial widget list used to start accumulation.
  ///
  /// This provides the starting contents of the accumulator before any value in
  /// [items] is processed.
  final List<Widget> seed;

  /// Produces the next accumulated widget list from the current one and an item.
  ///
  /// The `acc` argument is the current accumulated list of widgets.
  /// The `item` argument is the current value from [items].
  ///
  /// The returned list becomes the accumulator passed to the next invocation of
  /// [step].
  final List<Widget> Function(List<Widget> acc, T item) step;

  /// Builds the final widget from the accumulated children.
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument is the final widget list produced after all items
  /// in [items] have been processed.
  final Widget Function(BuildContext context, List<Widget> children) layout;

  @override
  Widget build(BuildContext context) {
    var acc = List<Widget>.of(seed);
    for (final item in items) {
      acc = step(acc, item);
    }
    return layout(context, acc);
  }
}

/// Builds a widget from the first item in [items] that matches [predicate].
///
/// [FirstWhere] iterates through [items] in order and returns the first widget
/// produced for an item where [predicate] returns `true`.
///
/// When a matching item is found, [builder] is used if provided. If [builder] is
/// not provided, [orElse] is called instead when available. If neither [builder]
/// nor [orElse] is provided, [fallback] is returned.
///
/// If no item matches [predicate], [orElse] is called when provided; otherwise
/// [fallback] is returned.
///
/// This widget is useful when you want to select and render a single item from a
/// collection directly in a widget tree without writing manual search logic in
/// `build`.
///
/// Example:
///
/// ```dart
/// FirstWhere<String>(
///   items: const ['draft', 'review', 'published'],
///   predicate: (status) => status == 'published',
///   builder: (context, status) => Text('Current status: $status'),
///   orElse: (context) => const Text('No matching status found'),
/// )
/// ```
///
/// In this example, the widget renders the first status equal to `'published'`.
/// If no matching item exists, the `orElse` branch is shown instead.
///
/// If [orElse] is omitted and no matching item is found, [fallback] is returned.
/// The default [fallback] is [SizedBox.shrink], which renders an empty box.
class FirstWhere<T> extends StatelessWidget {
  /// Creates a widget that renders the first item in [items] matching
  /// [predicate].
  ///
  /// The [items] and [predicate] arguments are required.
  ///
  /// When a matching item is found, [builder] is used if provided. Otherwise,
  /// [orElse] is called when available, and if not, [fallback] is returned.
  ///
  /// When no item matches [predicate], [orElse] is called if provided;
  /// otherwise, [fallback] is returned.
  const FirstWhere({
    super.key,
    required this.items,
    required this.predicate,
    this.builder,
    this.orElse,
    this.fallback = const SizedBox.shrink(),
  });

  /// The items searched in iteration order.
  ///
  /// The first item for which [predicate] returns `true` is considered the
  /// matching item and may be passed to [builder].
  final Iterable<T> items;

  /// Returns whether a given item from [items] should be selected.
  ///
  /// The `item` argument is the current element being evaluated.
  ///
  /// The first item for which this callback returns `true` is used as the match.
  final bool Function(T item) predicate;

  /// Builds the widget for the first matching item.
  ///
  /// Called only when an item in [items] satisfies [predicate].
  ///
  /// The `context` argument is the current build context.
  /// The `item` argument is the first matching item.
  ///
  /// If this is omitted, [orElse] is called when available. Otherwise,
  /// [fallback] is returned.
  final Widget Function(BuildContext context, T item)? builder;

  /// Builds the widget when no matching widget can be produced from [builder].
  ///
  /// This callback is invoked when no item in [items] matches [predicate], or
  /// when a matching item exists but [builder] is not provided.
  ///
  /// The `context` argument is the current build context.
  ///
  /// If this is omitted, [fallback] is returned instead.
  final Widget Function(BuildContext context)? orElse;

  /// The widget returned when [orElse] is not provided.
  ///
  /// Defaults to [SizedBox.shrink], which renders no visible output.
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    for (final item in items) {
      if (predicate(item)) {
        return builder?.call(context, item) ?? (orElse?.call(context) ?? fallback);
      }
    }
    return (orElse?.call(context) ?? fallback);
  }
}

/// Builds multiple widgets from a shared [value] and combines them with [layout].
///
/// `Juxt` is useful when several sibling widgets depend on the same input and
/// should be produced together without repeating local extraction logic. During
/// [build], each function in [builders] is called with the current
/// [BuildContext] and [value]. The resulting widgets are collected into a list
/// and passed to [layout], which returns the final widget tree.
///
/// The builders are evaluated in order from first to last, and the resulting
/// children preserve that same order.
///
/// Example:
///
/// ```dart
/// Juxt<int>(
///   value: 42,
///   builders: [
///     (context, value) => Text('Value: $value'),
///     (context, value) => Text('Double: ${value * 2}'),
///     (context, value) => Text('Is even: ${value.isEven}'),
///   ],
///   layout: (context, children) {
///     return Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: children,
///     );
///   },
/// )
/// ```
///
/// In this example, all three text widgets are derived from the same integer
/// value, then arranged vertically by [layout].
class Juxt<T> extends StatelessWidget {
  /// Creates a widget that builds multiple children from [value] and combines
  /// them using [layout].
  ///
  /// The [value], [builders], and [layout] arguments are required.
  ///
  /// Each entry in [builders] receives the current build context and [value],
  /// and should return one widget for the final children list.
  ///
  /// The [layout] callback receives the current build context and the full list
  /// of built children, and must return the widget rendered by this widget.
  const Juxt({
    super.key,
    required this.value,
    required this.builders,
    required this.layout,
  });

  /// The shared value passed to every builder in [builders].
  ///
  /// This value is supplied unchanged to each builder during [build].
  final T value;

  /// The ordered list of builders used to create child widgets from [value].
  ///
  /// Each builder receives:
  /// - the current [BuildContext]
  /// - the shared [value]
  ///
  /// The resulting widgets are collected into a list and passed to [layout] in
  /// the same order.
  final List<Widget Function(BuildContext context, T value)> builders;

  /// Combines the widgets produced by [builders] into the final widget tree.
  ///
  /// The `context` argument is the current build context.
  /// The `children` argument contains the widgets built from [builders], in
  /// order from first to last.
  final Widget Function(BuildContext context, List<Widget> children) layout;

  @override
  Widget build(BuildContext context) {
    final children = builders.map((builder) => builder(context, value)).toList();
    return layout(context, children);
  }
}
