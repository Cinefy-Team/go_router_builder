import 'package:example_app/app_routes.g.dart';
import 'package:example_app/ids.dart';
import 'package:example_app/routes/legacy_routes.dart';
import 'package:example_app/routes/movies_routes.dart';
import 'package:example_app/routes/preferences_routes.dart';
import 'package:example_app/routes/shows_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<GoRouter> pump(WidgetTester t, String initial) async {
  final router = GoRouter(initialLocation: initial, routes: $aggregatedRoutes);
  await t.pumpWidget(
    WidgetsApp.router(color: const Color(0xFF000000), routerConfig: router),
  );
  await t.pumpAndSettle();
  return router;
}

void popOnce(WidgetTester t) =>
    t.state<NavigatorState>(find.byType(Navigator).first).pop();

void main() {
  test('locations', () {
    expect(const MovieListRoute().location, '/movies');
    expect(const MovieDetailsRoute(movieId: 550).location, '/movies/550');
    expect(const MovieActorsRoute(movieId: 550).location, '/movies/550/actors');
    expect(
      const MovieActorRoute(movieId: 550, actorId: 31).location,
      '/movies/550/actors/31',
    );
    expect(
      const MovieActorDetailsRoute(movieId: 550, actorId: 31).location,
      '/movies/550/actors/31/details',
    );
    expect(
      const MovieReviewsRoute(movieId: 550, page: 2, sort: 'new').location,
      '/movies/550/reviews?page=2&sort=new',
    );
    expect(const ShowSeasonsRoute(showId: ShowId(7)).location, '/shows/7/seasons');
    expect(const LegacyItemRoute(id: 3).location, '/legacy/item/3');
    expect(const PreferencesGenresRoute().location, '/preferences/genres');
  });

  testWidgets('four levels: direct link, then back through every screen', (t) async {
    final router = await pump(t, '/movies/550/actors/31/details');
    expect(find.text('actor details 550/31'), findsOneWidget);
    for (final (text, path) in [
      ('actor 550/31', '/movies/550/actors/31'),
      ('actors 550', '/movies/550/actors'),
      ('details 550', '/movies/550'),
      ('movie list', '/movies'),
    ]) {
      popOnce(t);
      await t.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(router.state.uri.path, path);
    }
  });

  testWidgets('push through the typed routes', (t) async {
    await pump(t, '/movies');
    const MovieDetailsRoute(movieId: 5).push(t.element(find.text('movie list')));
    await t.pumpAndSettle();
    const MovieActorsRoute(movieId: 5).push(t.element(find.text('details 5')));
    await t.pumpAndSettle();
    expect(find.text('actors 5'), findsOneWidget);
  });

  testWidgets('query: own and inherited', (t) async {
    await pump(t, '/movies/9/reviews?page=3&sort=new');
    expect(find.text('reviews 9 p3 sort=new'), findsOneWidget);
  });

  testWidgets('extension type id', (t) async {
    await pump(t, '/shows/7/seasons');
    expect(find.text('seasons 7'), findsOneWidget);
  });

  testWidgets('static segment declared after the id sibling wins', (t) async {
    await pump(t, '/movies/top');
    expect(find.text('top movies'), findsOneWidget);
  });

  testWidgets('ForwardTo: prefix opens first step', (t) async {
    final router = await pump(t, '/preferences');
    expect(find.text('formats'), findsOneWidget);
    expect(router.state.uri.path, '/preferences/formats');
  });

  testWidgets('ForwardTo: sibling child opens without redirect', (t) async {
    final router = await pump(t, '/preferences/genres');
    expect(find.text('genres'), findsOneWidget);
    expect(router.state.uri.path, '/preferences/genres');
  });

  testWidgets('ForwardTo: back from a link-opened child forwards again', (t) async {
    final router = await pump(t, '/preferences/genres');
    popOnce(t);
    await t.pumpAndSettle();
    expect(find.text('formats'), findsOneWidget);
    expect(router.state.uri.path, '/preferences/formats');
  });

  testWidgets('old routes: [...] tree still works', (t) async {
    await pump(t, '/legacy/item/3');
    expect(find.text('legacy item 3'), findsOneWidget);
    popOnce(t);
    await t.pumpAndSettle();
    expect(find.text('legacy'), findsOneWidget);
  });
}
