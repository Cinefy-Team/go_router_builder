import 'package:example_app/app_routes.g.dart';
import 'package:example_app/routes/forward_routes.dart';
import 'package:example_app/routes/preferences_routes.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late int appExits;

  setUp(() {
    appExits = 0;
    locked = false;
  });

  Future<GoRouter> pump(WidgetTester t, String initial, {List<RouteBase>? routes}) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall call,
    ) async {
      if (call.method == 'SystemNavigator.pop') {
        appExits++;
      }
      return null;
    });
    final router = GoRouter(initialLocation: initial, routes: routes ?? $aggregatedRoutes);
    addTearDown(router.dispose);
    await t.pumpWidget(WidgetsApp.router(color: const Color(0xFF000000), routerConfig: router));
    await t.pumpAndSettle();
    return router;
  }

  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  testWidgets('first screen: back closes the app', (t) async {
    await pump(t, '/preferences');
    await back(t);
    expect(appExits, 1);
    expect(find.text('formats'), findsOneWidget);
  });

  testWidgets('sibling opened by a link: back opens the first screen, then closes', (t) async {
    await pump(t, '/preferences/genres');
    await back(t);
    expect(find.text('formats'), findsOneWidget);
    expect(appExits, 0);
    await back(t);
    expect(appExits, 1);
  });

  testWidgets('sibling pushed over the first screen: normal back', (t) async {
    await pump(t, '/preferences/formats');
    const PreferencesGenresRoute().push<void>(t.element(find.text('formats'))).ignore();
    await t.pumpAndSettle();
    await back(t);
    expect(find.text('formats'), findsOneWidget);
    expect(appExits, 0);
  });

  testWidgets('first screen pushed over another flow: back returns to it', (t) async {
    final router = await pump(t, '/movies');
    const PreferencesFormatsRoute().push<void>(t.element(find.text('movie list'))).ignore();
    await t.pumpAndSettle();
    expect(find.text('formats'), findsOneWidget);
    await back(t);
    expect(find.text('movie list'), findsOneWidget);
    expect(router.state.uri.path, '/movies');
    expect(appExits, 0);
  });

  testWidgets('first screen replacing a sibling: back closes the app', (t) async {
    await pump(t, '/preferences/genres');
    const PreferencesFormatsRoute().pushReplacement(t.element(find.text('genres')));
    await t.pumpAndSettle();
    await back(t);
    expect(appExits, 1);
  });

  testWidgets('flow under a real screen: back skips the parent', (t) async {
    final router = await pump(t, '/hub/flow/first/detail');
    await back(t);
    expect(find.text('first'), findsOneWidget);
    await back(t);
    expect(find.text('hub'), findsOneWidget);
    expect(router.state.uri.path, '/hub');
    expect(appExits, 0);
  });

  testWidgets('a PopScope of the screen wins', (t) async {
    locked = true;
    await pump(t, '/lock');
    await back(t);
    expect(appExits, 0);
    expect(find.text('lock'), findsOneWidget);
  });

  testWidgets('a PopScope that allows back keeps the rule', (t) async {
    await pump(t, '/lock');
    await back(t);
    expect(appExits, 1);
  });

  testWidgets('inside a shell: back closes the app', (t) async {
    await pump(
      t,
      '/preferences',
      routes: [
        ShellRoute(builder: (_, _, child) => child, routes: [$preferencesRoute]),
      ],
    );
    await back(t);
    expect(appExits, 1);
  });
}
