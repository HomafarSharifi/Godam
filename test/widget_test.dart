import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:godam/data/godam_repository.dart';
import 'package:godam/data/models.dart';
import 'package:godam/main.dart';
import 'package:godam/screens/home_screen.dart';
import 'package:godam/screens/onboarding_screen.dart';
import 'package:godam/screens/registration_screen.dart';
import 'package:godam/screens/splash_screen.dart';
import 'package:godam/widgets/apple_linear_progress.dart';
import 'package:godam/widgets/onboarding_frame_background.dart';

class _EmptyRepository extends GodamRepository {
  @override
  Future<List<InventoryItem>> items() async => [];
  @override
  Future<List<ExpenseRecord>> expenses() async => [];
  @override
  Future<List<Map<String, Object?>>> sales() async => [];
  @override
  Future<Map<String, int>> summary({DateTime? from}) async => {
    'items': 0,
    'expenses': 0,
    'sales': 0,
  };
  @override
  Future<Map<String, List<Map<String, Object?>>>> dashboardBreakdowns({
    DateTime? from,
  }) async => {'sales': [], 'expenses': []};
  @override
  Future<List<Map<String, Object?>>> dashboardRecentActivity({
    int limit = 2,
  }) async => [];
}

void main() {
  testWidgets('renders the responsive Splash frame and local artwork', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('گدام'), findsOneWidget);
    expect(find.text('مدیریت هوشمند گدام(انبار) و دکان'), findsOneWidget);
    expect(find.byType(SvgPicture), findsNWidgets(2));
    expect(find.byType(AppleLinearProgress), findsOneWidget);
    final loader = find.byKey(const ValueKey('splash-loading-indicator'));
    expect(loader, findsOneWidget);
    expect(tester.getSize(loader), const Size(172.92, 6));
    expect(
      tester.getRect(loader).top,
      greaterThanOrEqualTo(
        tester.getRect(find.text('مدیریت هوشمند گدام(انبار) و دکان')).bottom +
            11,
      ),
    );
    expect(
      tester.getSize(find.byKey(SplashScreen.designFrameKey)),
      const Size(393, 852),
    );
  });

  testWidgets('loading animation completes once and holds at full', (
    tester,
  ) async {
    var completionCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 173,
          height: 6,
          child: AppleLinearProgress(onCompleted: () => completionCount++),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));

    expect(completionCount, 1);
    expect(
      tester
          .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .widthFactor,
      1,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(completionCount, 1);
  });

  testWidgets('waits for both progress and startup work before navigating', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final startupLoading = Completer<void>();

    await tester.pumpWidget(MyApp(startupLoading: startupLoading.future));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    final progressFill = find.descendant(
      of: find.byKey(const ValueKey('splash-loading-indicator')),
      matching: find.byType(FractionallySizedBox),
    );
    expect(tester.widget<FractionallySizedBox>(progressFill).widthFactor, 1);

    startupLoading.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('automatically opens onboarding when startup work is absent', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'onboarding adapts to compact and tall viewports without overflow',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final size in [const Size(320, 568), const Size(432, 932)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(tester.takeException(), isNull, reason: '$size viewport');
        expect(
          tester.getSize(find.byKey(OnboardingScreen.designFrameKey)),
          size,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('onboarding shows its RTL copy and animated frame artwork', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    expect(find.text('انبارت، همیشه همراهته!'), findsOneWidget);
    expect(
      find.text(
        'خرید و فروش دکانت را آسان مدیریت\n'
        'کن و همیشه از موجودی اجناست\n'
        'باخبر باش.',
      ),
      findsOneWidget,
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(OnboardingFrameBackground), findsOneWidget);
    final illustration = tester.getSize(
      find.byKey(const ValueKey('onboarding-illustration-0')),
    );
    expect(illustration.width, lessThanOrEqualTo(393 * 0.55));
    expect(illustration.height, lessThanOrEqualTo(852 * 0.30));
    expect(illustration.aspectRatio, closeTo(172 / 217, 0.001));
    expect(
      Directionality.of(tester.element(find.text('انبارت، همیشه همراهته!'))),
      TextDirection.rtl,
    );
  });

  testWidgets('onboarding Next and Back controls change slides', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pump();

    await tester.tap(find.byKey(OnboardingScreen.nextButtonKeyFor(0)));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(
      tester
          .widget<Semantics>(find.byKey(OnboardingScreen.pageStatusKey))
          .properties
          .label,
      'Onboarding page 2 of 3',
    );
    expect(find.text('سود و ضررت را آسان بفهم!'), findsOneWidget);

    await tester.tap(find.byKey(OnboardingScreen.backButtonKeyFor(1)));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('انبارت، همیشه همراهته!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding can be swiped to the next page', (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: const OnboardingScreen(),
        routes: {
          RegistrationScreen.routeName: (_) => const RegistrationScreen(),
        },
      ),
    );
    await tester.pump();

    final pageView = find.byKey(OnboardingScreen.pageViewKey);
    final pageStatus = find.byKey(OnboardingScreen.pageStatusKey);
    await tester.fling(pageView, const Offset(320, 0), 1000);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    if (tester.widget<Semantics>(pageStatus).properties.label !=
        'Onboarding page 2 of 3') {
      await tester.fling(pageView, const Offset(-320, 0), 1000);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
    }
    expect(
      tester.widget<Semantics>(pageStatus).properties.label,
      'Onboarding page 2 of 3',
    );
    expect(find.text('سود و ضررت را آسان بفهم!'), findsOneWidget);
  });

  testWidgets('third onboarding page keeps the teal and cream frame', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pump();

    await tester.tap(find.byKey(OnboardingScreen.nextButtonKeyFor(0)));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingScreen.nextButtonKeyFor(1)));
    await tester.pump();

    expect(find.text('حساب‌وکتاب، بدون دردسر!'), findsOneWidget);
    expect(find.byType(OnboardingFrameBackground), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding Finish opens the registration design', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: const OnboardingScreen(),
        routes: {
          RegistrationScreen.routeName: (_) => const RegistrationScreen(),
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(OnboardingScreen.nextButtonKeyFor(0)));
    await tester.pump();
    await tester.tap(find.byKey(OnboardingScreen.nextButtonKeyFor(1)));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('حساب‌وکتاب، بدون دردسر!'), findsOneWidget);

    await tester.tap(find.byKey(OnboardingScreen.finishButtonKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RegistrationScreen), findsOneWidget);
    expect(find.text('خوش آمدید'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip opens the registration design', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const OnboardingScreen(),
        routes: {
          RegistrationScreen.routeName: (_) => const RegistrationScreen(),
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(OnboardingScreen.skipButtonKeyFor(0)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RegistrationScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration is native, validates input and accepts terms', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: const RegistrationScreen(),
        routes: {
          HomeScreen.routeName: (_) =>
              HomeScreen(repository: _EmptyRepository()),
        },
      ),
    );
    await tester.pump();

    expect(find.text('خوش آمدید'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('نام کاربری'), findsOneWidget);
    expect(find.text('نام دکان/ کسب و کار'), findsOneWidget);

    await tester.tap(find.byKey(RegistrationScreen.startButtonKey));
    await tester.pump();
    expect(find.text('این بخش را پر کنید.'), findsNWidgets(2));

    await tester.enterText(
      find.byKey(RegistrationScreen.usernameFieldKey),
      'hashim',
    );
    await tester.enterText(
      find.byKey(RegistrationScreen.businessFieldKey),
      'Godam',
    );
    await tester.tap(find.byKey(RegistrationScreen.termsCheckboxKey));
    await tester.pump();
    await tester.tap(find.byKey(RegistrationScreen.startButtonKey));
    await tester.pump();
    await tester.pumpAndSettle();

    final homeFinder = find.byType(HomeScreen, skipOffstage: false);
    final homeContext = tester.element(homeFinder);
    final homeRoute = ModalRoute.of(homeContext);
    expect(homeFinder, findsOneWidget);
    expect(homeRoute?.settings.name, HomeScreen.routeName);
    expect(homeRoute?.isCurrent, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration terms link opens its available information', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegistrationScreen()));
    await tester.pump();

    await tester.tap(find.byKey(RegistrationScreen.termsLinkKey));
    await tester.pumpAndSettle();

    expect(
      find.text('متن قوانین و مقررات هنوز در برنامه موجود نیست.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration adapts to compact and tall viewports', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final size in [const Size(320, 568), const Size(432, 932)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(const MaterialApp(home: RegistrationScreen()));
      await tester.pump();

      expect(tester.takeException(), isNull, reason: '$size viewport');
      expect(find.byKey(RegistrationScreen.usernameFieldKey), findsOneWidget);
      expect(find.byKey(RegistrationScreen.businessFieldKey), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('home tabs open their matching reference empty states', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: _EmptyRepository())),
    );
    await tester.pump();

    const titles = [
      'خوش آمدید به گدام',
      'گدام شما خالیه!',
      'هنوز مصرفی ثبت نشده',
      'چیزی فروخته نشده!',
    ];
    const labels = ['خانه', 'انبار', 'مصارف', 'فروش'];
    const illustrations = ['home', 'inventory', 'expenses', 'sales'];

    for (var index = 0; index < titles.length; index++) {
      await tester.tap(find.byKey(HomeScreen.tabKey(index)));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text(titles[index]), findsOneWidget);
      expect(
        find.byKey(
          ValueKey('empty-state-illustration-${illustrations[index]}'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Semantics>(find.byKey(HomeScreen.tabKey(index)))
            .properties
            .selected,
        isTrue,
        reason: '${labels[index]} should be marked selected',
      );
      expect(tester.takeException(), isNull);
    }

    expect(find.text('همین حالا اولین فروش تان را ثبت کنید.'), findsOneWidget);
  });

  testWidgets('home tabs stay within compact and tall viewports', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final size in [const Size(320, 568), const Size(432, 932)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(repository: _EmptyRepository())),
      );
      await tester.pump();

      expect(find.text('خوش آمدید به گدام'), findsOneWidget);
      expect(find.byKey(HomeScreen.bottomNavigationKey), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$size viewport');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}
