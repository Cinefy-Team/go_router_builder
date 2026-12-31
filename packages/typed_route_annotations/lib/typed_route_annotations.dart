import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Marks a route class nested under the class it extends.
///
/// The parent must be annotated with `@TypedGoRoute` (or be another
/// `@ChildRoute`) and live in the same library. Give either a static
/// [segment] or a [PathId] field, never both.
class ChildRoute {
  const ChildRoute([this.segment]);

  final String? segment;
}

/// Marks a `StatefulShellRouteData` class as a bar of tabs.
///
/// [tabs] lists the tab routes in the order of the bar. Each one is a
/// `@TypedGoRoute` class marked with `@InShell` that names this shell, and it
/// can be declared in any library, so a tab keeps its own path, its
/// `@ChildRoute` children and its own routes file.
class TypedTabShell<T extends StatefulShellRouteData> {
  const TypedTabShell({required this.tabs});

  final List<Type> tabs;
}

/// Marks a `@TypedGoRoute` class as a tab of [shell], a `@TypedTabShell` class
/// that lists it in `tabs`. The route is then built inside the shell and no
/// longer registered as a root of its own.
class InShell {
  const InShell(this.shell);

  final Type shell;
}

/// Marks the field that becomes the `:field` segment of a [ChildRoute].
class PathId {
  const PathId();
}

/// Marks a parent with no screen: asking for it opens [target] instead.
class ForwardTo {
  const ForwardTo(this.target);

  final Type target;
}

/// Page of a [ForwardTo] parent: it sits under its children and sends the
/// user to [location] the moment it is uncovered.
class ForwardWhenRevealed extends StatefulWidget {
  const ForwardWhenRevealed(this.location, {super.key});

  final String location;

  @override
  State<ForwardWhenRevealed> createState() => _ForwardWhenRevealedState();
}

class _ForwardWhenRevealedState extends State<ForwardWhenRevealed> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      // Navigating while the tree is building is not allowed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(widget.location);
      });
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Wraps the route a [ForwardTo] parent opens, so its screen gets the back
/// rule of a first screen without writing it. Used by generated code.
class ForwardTargetRoute extends GoRouteData {
  const ForwardTargetRoute(this.route);

  final GoRouteData route;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ForwardTarget(onExit: () => route.onExit(context, state), child: route.build(context, state));

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      route.buildPage(context, state);

  @override
  FutureOr<String?> redirect(BuildContext context, GoRouterState state) =>
      route.redirect(context, state);

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) => route.onExit(context, state);
}

/// Makes back leave the flow when [child] is its first screen.
///
/// The parent has no screen, so uncovering it would only open [child] again.
/// Back skips it: to the screen under the parent, or out of the app when there
/// is none. A screen opened by `push` over another one keeps the normal back.
class ForwardTarget extends StatefulWidget {
  const ForwardTarget({required this.child, this.onExit, super.key});

  final Widget child;

  /// Asked before closing the app, as go_router does for the last page.
  final FutureOr<bool> Function()? onExit;

  @override
  State<ForwardTarget> createState() => _ForwardTargetState();
}

class _ForwardTargetState extends State<ForwardTarget> implements PopEntry<Object?> {
  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier<bool>(true);

  ModalRoute<Object?>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    if (route != _route) {
      _route?.unregisterPopEntry(this);
      _route = route;
      canPopNotifier.value = !_coversParent;
      _route?.registerPopEntry(this);
    }
  }

  @override
  void dispose() {
    _route?.unregisterPopEntry(this);
    canPopNotifier.dispose();
    super.dispose();
  }

  /// The pages of the navigator that holds this one, up to and including it.
  List<RouteMatchBase> get _stack {
    final LocalKey key = GoRouterState.of(context).pageKey;
    List<RouteMatchBase>? find(List<RouteMatchBase> matches) {
      for (final (int i, RouteMatchBase match) in matches.indexed) {
        if (match.pageKey == key) {
          return matches.sublist(0, i + 1);
        }
        if (match is ShellRouteMatch) {
          final List<RouteMatchBase>? inner = find(match.matches);
          if (inner != null) {
            return inner;
          }
        }
      }
      return null;
    }

    return find(GoRouter.of(context).routerDelegate.currentConfiguration.matches) ??
        const <RouteMatchBase>[];
  }

  /// Whether the page right under this one is the parent without a screen.
  bool get _coversParent {
    final List<RouteMatchBase> stack = _stack;
    return stack.length > 1 && stack[stack.length - 2].route.routes.contains(stack.last.route);
  }

  /// Whether something else on this screen, such as its own `PopScope`, is
  /// blocking back too. That one decides.
  bool get _blockedByScreen {
    canPopNotifier.value = true;
    final bool blocked = _route!.popDisposition == RoutePopDisposition.doNotPop;
    canPopNotifier.value = false;
    return blocked;
  }

  @override
  void onPopInvoked(bool didPop) {}

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (didPop || _blockedByScreen) {
      return;
    }
    final NavigatorState navigator = Navigator.of(context);
    // An open drawer or sheet closes first.
    if (_route!.willHandlePopInternally) {
      navigator.pop();
      return;
    }
    final List<RouteMatchBase> stack = _stack;
    if (stack.length > 2) {
      final GoRouterState state = GoRouterState.of(context);
      final String below = stack[stack.length - 3].matchedLocation;
      context.go(state.uri.replace(path: below).toString(), extra: state.extra);
      return;
    }
    // Inside a shell, the pages under the shell come before leaving the app.
    NavigatorState? outer = navigator.context.findAncestorStateOfType<NavigatorState>();
    while (outer != null) {
      if (outer.canPop()) {
        unawaited(outer.maybePop());
        return;
      }
      outer = outer.context.findAncestorStateOfType<NavigatorState>();
    }
    unawaited(_leaveApp());
  }

  Future<void> _leaveApp() async {
    if (await widget.onExit?.call() ?? true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
