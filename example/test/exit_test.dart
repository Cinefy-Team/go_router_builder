import 'package:example_app/app_routes.g.dart';
import 'package:example_app/routes/guard_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('onExit declared by the parent runs when leaving the child', (t) async {
    final router = GoRouter(initialLocation: '/guard/child', routes: $aggregatedRoutes);
    await t.pumpWidget(WidgetsApp.router(color: const Color(0xFF000000), routerConfig: router));
    await t.pumpAndSettle();
    expect(exits, 0);
    router.go('/movies');
    await t.pumpAndSettle();
    expect(exits, greaterThan(0));
  });
}
