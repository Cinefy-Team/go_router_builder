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
