// Regression test for a conditional bid sheet on a narrow phone. When the
// keyboard opens, the amount field and both action buttons must stay
// visible above it. Keyboard insets are driven through tester.view.
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pigeon_planet/core/error/failures.dart';
import 'package:pigeon_planet/core/currency/currency_cubit.dart';
import 'package:pigeon_planet/core/currency/exchange_rates_repository.dart';
import 'package:pigeon_planet/core/network/token_storage.dart';
import 'package:pigeon_planet/core/widgets/responsive_media_query.dart';
import 'package:pigeon_planet/features/auctions/model/auction_bird_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_item_model.dart';
import 'package:pigeon_planet/features/auctions/model/auction_model.dart';
import 'package:pigeon_planet/features/auctions/model/auctions_repository.dart';
import 'package:pigeon_planet/features/auctions/model/auctions_repository_impl.dart';
import 'package:pigeon_planet/features/auctions/view/widgets/auction_bid_sheet.dart';
import 'package:pigeon_planet/features/auctions/viewmodel/auctions_bloc.dart';
import 'package:pigeon_planet/features/auth/model/auth_repository.dart';
import 'package:pigeon_planet/features/auth/viewmodel/auth_bloc.dart';
import 'package:pigeon_planet/features/feed/model/feed_repository.dart';
import 'package:pigeon_planet/features/feed/viewmodel/feed_bloc.dart';
import 'package:pigeon_planet/features/profile/model/profile_repository.dart';
import 'package:pigeon_planet/features/sponsors/model/sponsor_model.dart';
import 'package:pigeon_planet/features/sponsors/model/sponsors_repository.dart';
import 'package:pigeon_planet/features/sponsors/viewmodel/sponsors_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

import 'auctions_fake_datasource.dart';

class _FakeSponsorsRepository implements SponsorsRepository {
  @override
  Future<Either<Failure, List<SponsorModel>>> getSponsors({
    int? sellerId,
  }) async => const Right([]);
}

final sl = GetIt.instance;

class _UnusedAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _UnusedFeedRepository implements FeedRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _UnusedProfileRepository implements ProfileRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _FakeExchangeRatesRepository implements ExchangeRatesRepository {
  @override
  Future<Map<String, double>> getRates() async => const {};
}

/// Never-authenticated so AuctionItemSocketService.connect() returns at its
/// `token == null` guard — no real socket, no reconnect timer left pending.
class _FakeTokenStorage extends TokenStorage {
  @override
  Future<String?> getAccessToken() async => null;
}

const _bird = AuctionBirdModel(
  id: 1,
  name: 'Rocky',
  ringNumber: 'EG-1',
  gender: 'male',
  colour: '',
  breed: '',
  notes: '',
  mediaUrls: [],
);

void main() {
  late FakeAuctionsRemoteDataSource fakeDataSource;
  late AuctionItemModel conditionalItem;
  late AuctionModel auction;

  setUp(() {
    if (sl.isRegistered<AuctionsRepository>()) {
      sl.unregister<AuctionsRepository>();
    }
    if (sl.isRegistered<TokenStorage>()) {
      sl.unregister<TokenStorage>();
    }
    if (sl.isRegistered<SponsorsBloc>()) {
      sl.unregister<SponsorsBloc>();
    }

    fakeDataSource = FakeAuctionsRemoteDataSource();
    final repository = AuctionsRepositoryImpl(fakeDataSource);
    sl.registerLazySingleton<AuctionsRepository>(() => repository);
    sl.registerLazySingleton<TokenStorage>(() => _FakeTokenStorage());
    sl.registerFactory<SponsorsBloc>(
      () => SponsorsBloc(repository: _FakeSponsorsRepository()),
    );

    final now = DateTime.now();
    conditionalItem = AuctionItemModel(
      id: 50,
      auctionId: 1,
      auctionTitle: 'Conditional auction',
      status: 'active',
      startingPrice: 500,
      currentPrice: 500,
      currency: 'EGP',
      isActive: true,
      bird: _bird,
      isConditional: true,
      auctionDepositTiers: const [],
    );
    auction = AuctionModel(
      id: 1,
      title: 'Conditional auction',
      description: '',
      auctionType: 'single',
      auctionTypeDisplay: 'Single',
      status: 'active',
      sellerNickname: 'Seller',
      startTime: now.subtract(const Duration(hours: 1)),
      endTime: now.add(const Duration(days: 1)),
      isActive: true,
      isEnded: false,
      minBidIncrement: 50,
      currency: 'EGP',
      isOwner: false,
    );

    fakeDataSource.itemDetail = conditionalItem;
    fakeDataSource.itemBids = const [];
  });

  tearDown(() {
    sl.unregister<AuctionsRepository>();
    sl.unregister<TokenStorage>();
    sl.unregister<SponsorsBloc>();
  });

  testWidgets(
    'bid amount field stays reachable when the keyboard inset grows on a conditional auction',
    (tester) async {
      // Match a narrow phone where the conditional bid controls need to
      // scroll when the keyboard opens.
      tester.view.physicalSize = const Size(780, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      final authBloc = AuthBloc(repository: _UnusedAuthRepository());
      addTearDown(authBloc.close);
      final auctionsBloc = AuctionsBloc(
        repository: sl<AuctionsRepository>(),
        racesRepository: FakeRacesRepository(),
        favoritesRepository: FakeFavoritesRepository(),
      );
      addTearDown(auctionsBloc.close);
      final feedBloc = FeedBloc(repository: _UnusedFeedRepository());
      addTearDown(feedBloc.close);
      final currencyCubit = CurrencyCubit(
        profileRepository: _UnusedProfileRepository(),
        ratesRepository: _FakeExchangeRatesRepository(),
        authBloc: authBloc,
      );
      addTearDown(currencyCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<AuctionsBloc>.value(value: auctionsBloc),
            BlocProvider<FeedBloc>.value(value: feedBloc),
            BlocProvider<CurrencyCubit>.value(value: currencyCubit),
          ],
          child: MaterialApp(
            builder: (context, child) => ResponsiveMediaQuery(child: child!),
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showAuctionBidSheet(context, conditionalItem, auction),
                    child: const Text('Open bid sheet'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Open bid sheet'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('تقديم مزايدة'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // minNextBid already includes the required increment, so the exact
      // pre-filled minimum is a valid bid. This also covers display-currency
      // values that round back to that native minimum.
      final initialAmountField = tester.widget<TextField>(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.keyboardType.index == TextInputType.number.index,
          description: 'amount TextField',
        ),
      );
      expect(initialAmountField.decoration?.errorText, isNull);
      final bidButtonBeforeKeyboard = tester.getRect(find.text('زايد الآن'));

      // Simulate the keyboard opening over several resize frames.
      for (final inset in [200.0, 360.0, 600.0, 900.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: inset);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pump();

      expect(tester.takeException(), isNull);

      final fieldFinder = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.keyboardType.index == TextInputType.number.index,
        description: 'amount TextField',
      );
      expect(fieldFinder, findsOneWidget);

      // Checking the field and action row against the real visible area
      // checks that the sheet scrolls its controls above the keyboard.
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final visibleBottom =
          screenHeight -
          (tester.view.viewInsets.bottom / tester.view.devicePixelRatio);

      final fieldRect = tester.getRect(fieldFinder);
      expect(fieldRect.top, greaterThanOrEqualTo(0));
      expect(
        fieldRect.bottom,
        lessThanOrEqualTo(visibleBottom + 1),
        reason:
            'amount field bottom (${fieldRect.bottom}) is below the visible '
            'area above the keyboard ($visibleBottom) — hidden behind it',
      );

      // The surface must cover the inset area while the keyboard animates in;
      // transparent padding here exposes the dark modal barrier as a gap.
      final sheetSurface = find.ancestor(
        of: fieldFinder,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).borderRadius ==
                  const BorderRadius.vertical(top: Radius.circular(24)),
        ),
      );
      expect(sheetSurface, findsOneWidget);
      expect(tester.getRect(sheetSurface).bottom, closeTo(screenHeight, 1));

      final cancelButtonRect = tester.getRect(find.text('إلغاء'));
      expect(cancelButtonRect.top, greaterThanOrEqualTo(0));
      expect(
        cancelButtonRect.bottom,
        lessThanOrEqualTo(visibleBottom + 1),
        reason:
            'Cancel button bottom (${cancelButtonRect.bottom}) is below the '
            'visible area above the keyboard ($visibleBottom) — hidden '
            'behind it',
      );

      final bidButtonRect = tester.getRect(find.text('زايد الآن'));
      expect(bidButtonRect.top, greaterThanOrEqualTo(0));
      expect(bidButtonRect.bottom, lessThanOrEqualTo(visibleBottom + 1));

      // Hiding the keyboard while the sheet remains open must reclaim its
      // full height through the same MediaQuery wrapper used by main.dart.
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.text('زايد الآن')).bottom,
        closeTo(bidButtonBeforeKeyboard.bottom, 1),
      );

      // On a taller phone the action row should sit close to the keyboard,
      // without a large empty strip below it.
      tester.view.physicalSize = const Size(860, 1912);
      await tester.pumpAndSettle();
      final tallBidButtonBeforeKeyboard = tester
          .getRect(find.text('زايد الآن'))
          .bottom;
      // Some Android windows shrink from 956 to 680 logical pixels while
      // also reporting a 276-pixel keyboard inset.
      tester.view.physicalSize = const Size(860, 1360);
      tester.view.viewInsets = const FakeViewPadding(bottom: 552);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final keyboardTop = 956.0 - 276.0;
      final gapBelowActions =
          keyboardTop - tester.getRect(find.text('زايد الآن')).bottom;
      expect(gapBelowActions, greaterThanOrEqualTo(0));
      expect(gapBelowActions, lessThan(48));
      final amountFieldTop = tester.getRect(fieldFinder).top;
      final bidChips = find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.horizontal,
      );
      expect(bidChips, findsOneWidget);
      expect(tester.getRect(bidChips).bottom, lessThan(amountFieldTop));
      expect(tester.getRect(find.text('مزايدة عادية')).top, greaterThan(0));
      tester.view.physicalSize = const Size(860, 1912);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('زايد الآن')).bottom,
        closeTo(tallBidButtonBeforeKeyboard, 1),
      );
      tester.view.physicalSize = const Size(780, 1600);
      await tester.pumpAndSettle();

      // Closing the sheet while the amount field owns focus must dismiss the
      // keyboard; once its inset clears, the page fills the screen again.
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('تقديم مزايدة'), findsNothing);
      expect(
        tester.getCenter(find.text('Open bid sheet')).dy,
        closeTo(screenHeight / 2, 1),
      );

      // Dismissing through the modal barrier takes the same focus cleanup
      // path as the Cancel button.
      await tester.tap(find.text('Open bid sheet'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      // Let keyboard metrics change during the route's dismissal animation.
      tester.view.viewInsets = const FakeViewPadding(bottom: 450);
      await tester.pump();
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.text('تقديم مزايدة'), findsNothing);

      // Tear down the tree so timers created inside (e.g. the end-countdown
      // banner's 1s ticker) are cancelled before the test finishes.
      await tester.pumpWidget(const SizedBox());
    },
  );
}
