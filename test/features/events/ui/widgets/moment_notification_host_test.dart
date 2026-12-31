import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/ui/widgets/moment_notification_host.dart';
import 'package:lotti/features/events/ui/widgets/moment_sheet.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockAppleMoments moments;
  late MockJournalDb db;
  late MockDomainLogger logger;

  /// The tap that nobody has taken yet.
  late String? tapped;
  late bool hasEvents;
  late bool hasNavigator;

  /// The moments the picker was opened at.
  late List<String?> picks;
  late void Function() tell;

  setUp(() async {
    await setUpTestGetIt();
    moments = MockAppleMoments();
    db = MockJournalDb();
    logger = MockDomainLogger();
    tapped = null;
    hasEvents = true;
    hasNavigator = true;
    picks = [];
    final original = platform.isIOS;
    platform.isIOS = true;
    addTearDown(() => platform.isIOS = original);
    when(() => moments.listen(any())).thenAnswer((it) {
      tell = it.positionalArguments.single as void Function();
    });
    when(moments.takeTapped).thenAnswer((_) async {
      final taken = tapped;
      tapped = null;
      return taken;
    });
    when(() => moments.pick(suggestion: any(named: 'suggestion'))).thenAnswer((
      it,
    ) async {
      picks.add(it.namedArguments[#suggestion] as String?);
      return const AppleMoment(title: 'Ice walk');
    });
    when(
      () => db.getConfigFlag(enableEventsFlag),
    ).thenAnswer((_) async => hasEvents);
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final cache = MockEntitiesCacheService();
    when(() => cache.sortedCategories).thenReturn([]);
    late BuildContext inside;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appleMomentsProvider.overrideWithValue(moments),
          journalDbProvider.overrideWithValue(db),
          journalRepositoryProvider.overrideWithValue(MockJournalRepository()),
          entitiesCacheServiceProvider.overrideWithValue(cache),
          domainLoggerProvider.overrideWithValue(logger),
        ],
        child: MomentNotificationHost(
          navigatorContext: () => hasNavigator ? inside : null,
          child: makeTestableWidget2(
            Scaffold(
              body: Builder(
                builder: (context) {
                  inside = context;
                  return const Text('app');
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a tap that starts the app opens the picker at its moment, and '
      'then the draft', (tester) async {
    tapped = 'A5A193F6';
    await pump(tester);
    expect(picks, ['A5A193F6']);
    expect(find.byType(MomentEventForm), findsOneWidget);
    expect(find.text('Make it an event'), findsOneWidget);
  });

  testWidgets('one while the app runs is followed once it is in '
      'front', (tester) async {
    await pump(tester);
    expect(picks, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    // A reminder without a moment.
    tapped = '';
    tell();
    await tester.pumpAndSettle();
    expect(picks, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(picks, ['']);
  });

  testWidgets('a draft that is open stays, and one after it is '
      'followed', (tester) async {
    tapped = 'A5A193F6';
    await pump(tester);
    tapped = '1BD95F94';
    tell();
    await tester.pumpAndSettle();
    expect(picks, ['A5A193F6']);
    expect(find.byType(MomentEventForm), findsOneWidget);

    Navigator.of(tester.element(find.byType(MomentEventForm))).pop();
    await tester.pumpAndSettle();
    tapped = '1BD95F94';
    tell();
    await tester.pumpAndSettle();
    expect(picks, ['A5A193F6', '1BD95F94']);
  });

  testWidgets('nothing opens without events', (tester) async {
    hasEvents = false;
    tapped = 'A5A193F6';
    await pump(tester);
    verify(moments.takeTapped).called(1);
    expect(picks, isEmpty);
  });

  testWidgets('a tap waits until there is a page to open it '
      'on', (tester) async {
    hasNavigator = false;
    tapped = 'A5A193F6';
    await pump(tester);
    verifyNever(moments.takeTapped);
    hasNavigator = true;
    tell();
    await tester.pumpAndSettle();
    expect(picks, ['A5A193F6']);
  });

  testWidgets('logs a tap that cannot be read', (tester) async {
    when(moments.takeTapped).thenThrow(StateError('no channel'));
    await pump(tester);
    expect(tester.takeException(), isNull);
    verify(
      () => logger.error(
        LogDomain.general,
        any<Object>(that: isStateError),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'momentNotification',
      ),
    ).called(greaterThan(0));
  });

  testWidgets('other platforms are not asked', (tester) async {
    platform.isIOS = false;
    await pump(tester);
    verifyZeroInteractions(moments);
    expect(find.text('app'), findsOneWidget);
  });
}
