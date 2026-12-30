import 'package:get_it/get_it.dart';

import '../../features/auth/model/datasources/auth_remote_datasource.dart';
import '../../features/auth/model/datasources/real_auth_remote_datasource.dart';
import '../../features/auth/model/auth_repository.dart';
import '../../features/auth/model/auth_repository_impl.dart';
import '../../features/auth/viewmodel/auth_bloc.dart';
import '../../features/auctions/model/datasources/auctions_remote_datasource.dart';
import '../../features/auctions/model/datasources/real_auctions_remote_datasource.dart';
import '../../features/auctions/model/auctions_repository.dart';
import '../../features/auctions/model/auctions_repository_impl.dart';
import '../../features/auctions/viewmodel/auction_wins_bloc.dart';
import '../../features/auctions/viewmodel/auctions_bloc.dart';
import '../../features/market/model/datasources/market_remote_datasource.dart';
import '../../features/market/model/datasources/real_market_remote_datasource.dart';
import '../../features/market/model/market_repository.dart';
import '../../features/market/model/market_repository_impl.dart';
import '../../features/market/viewmodel/market_bloc.dart';
import '../../features/rooms/viewmodel/room_bloc.dart';
import '../../features/pigeon_id/model/datasources/pigeon_remote_datasource.dart';
import '../../features/pigeon_id/model/datasources/real_pigeon_remote_datasource.dart';
import '../../features/pigeon_id/model/pigeon_repository.dart';
import '../../features/pigeon_id/model/pigeon_repository_impl.dart';
import '../../features/pigeon_id/viewmodel/pigeon_id_bloc.dart';
import '../../features/cart/model/cart_repository.dart';
import '../../features/cart/model/cart_repository_impl.dart';
import '../../features/cart/model/datasources/cart_remote_datasource.dart';
import '../../features/cart/model/datasources/real_cart_remote_datasource.dart';
import '../../features/cart/viewmodel/cart_bloc.dart';
import '../../features/profile/model/datasources/profile_remote_datasource.dart';
import '../../features/profile/model/datasources/real_profile_remote_datasource.dart';
import '../../features/profile/model/profile_repository.dart';
import '../../features/profile/model/profile_repository_impl.dart';
import '../../features/profile/viewmodel/profile_bloc.dart';
import '../../features/profile/viewmodel/display_name_cubit.dart';
import '../../features/profile/viewmodel/account_activation_cubit.dart';
import '../../features/profile/viewmodel/loft_account_switcher_cubit.dart';
import '../../features/activity/model/datasources/activity_remote_datasource.dart';
import '../../features/home/model/datasources/points_remote_datasource.dart';
import '../../features/home/model/datasources/real_seller_home_remote_datasource.dart';
import '../../features/home/model/datasources/seller_home_remote_datasource.dart';
import '../../features/home/viewmodel/home_bloc.dart';
import '../../features/notifications/model/datasources/notifications_remote_datasource.dart';
import '../../features/subscription/model/datasources/subscription_packages_remote_datasource.dart';
import '../../features/subscription/viewmodel/packages_bloc.dart';
import '../../features/subscriptions/model/datasources/subscriptions_remote_datasource.dart';
import '../../features/subscriptions/model/datasources/real_subscriptions_remote_datasource.dart';
import '../../features/subscriptions/viewmodel/subscription_builder_bloc.dart';
import '../../features/subscriptions/viewmodel/my_subscription_bloc.dart';
import '../../features/subscriptions/viewmodel/backups_bloc.dart';
import '../../features/point_purchases/model/datasources/point_purchases_remote_datasource.dart';
import '../../features/point_purchases/viewmodel/point_purchases_bloc.dart';
import '../../features/auction_boosts/model/datasources/auction_boosts_remote_datasource.dart';
import '../../features/seller_products/model/datasources/seller_products_datasource.dart';
import '../../features/seller_products/model/datasources/real_seller_products_datasource.dart';
import '../../features/seller_products/model/seller_products_repository.dart';
import '../../features/seller_products/model/seller_products_repository_impl.dart';
import '../../features/seller_products/viewmodel/seller_products_bloc.dart';
import '../../features/races/model/datasources/races_remote_datasource.dart';
import '../../features/races/model/datasources/real_races_remote_datasource.dart';
import '../../features/races/model/races_repository.dart';
import '../../features/races/model/races_repository_impl.dart';
import '../../features/races/viewmodel/races_bloc.dart';
import '../../features/ratings/model/datasources/ratings_remote_datasource.dart';
import '../../features/ratings/model/datasources/real_ratings_remote_datasource.dart';
import '../../features/ratings/model/ratings_repository.dart';
import '../../features/ratings/model/ratings_repository_impl.dart';
import '../../features/ratings/viewmodel/ratings_bloc.dart';
import '../../features/payments/model/datasources/payments_remote_datasource.dart';
import '../../features/payments/model/datasources/real_payments_remote_datasource.dart';
import '../../features/payments/model/payments_repository.dart';
import '../../features/payments/model/payments_repository_impl.dart';
import '../../features/payments/viewmodel/payments_bloc.dart';
import '../../features/complaints/model/datasources/complaints_remote_datasource.dart';
import '../../features/complaints/model/datasources/real_complaints_remote_datasource.dart';
import '../../features/complaints/model/complaints_repository.dart';
import '../../features/complaints/model/complaints_repository_impl.dart';
import '../../features/complaints/viewmodel/complaints_bloc.dart';
import '../../features/insights/model/datasources/insights_remote_datasource.dart';
import '../../features/insights/model/insights_repository.dart';
import '../../features/insights/model/insights_repository_impl.dart';
import '../../features/insights/viewmodel/insights_bloc.dart';
import '../../features/insights/viewmodel/loft_overview_cubit.dart';
import '../../features/notifications/model/notifications_repository.dart';
import '../../features/notifications/model/notifications_repository_impl.dart';
import '../../features/notifications/viewmodel/app_notifications_cubit.dart';
import '../../features/notifications/viewmodel/notifications_bloc.dart';
import '../services/app_lifecycle_service.dart';
import '../../features/pedigrees/model/datasources/pedigrees_remote_datasource.dart';
import '../../features/pedigrees/model/datasources/real_pedigrees_remote_datasource.dart';
import '../../features/pedigrees/model/datasources/pedigree_birds_remote_datasource.dart';
import '../../features/pedigrees/model/datasources/real_pedigree_birds_remote_datasource.dart';
import '../../features/pedigrees/model/pedigrees_repository.dart';
import '../../features/pedigrees/model/pedigrees_repository_impl.dart';
import '../../features/pedigrees/model/pedigree_birds_repository.dart';
import '../../features/pedigrees/model/pedigree_birds_repository_impl.dart';
import '../../features/pedigrees/model/datasources/pedigree_medications_remote_datasource.dart';
import '../../features/pedigrees/model/datasources/real_pedigree_medications_remote_datasource.dart';
import '../../features/pedigrees/model/pedigree_medications_repository.dart';
import '../../features/pedigrees/model/pedigree_medications_repository_impl.dart';
import '../../features/pedigrees/viewmodel/pedigrees_bloc.dart';
import '../../features/pedigrees/viewmodel/pedigree_tree_cubit.dart';
import '../../features/pedigrees/viewmodel/pedigree_medications_cubit.dart';
import '../../features/pedigrees/viewmodel/pedigree_certificate_cubit.dart';
import '../../features/pedigrees/viewmodel/pedigree_birds_bloc.dart';
import '../../features/pedigrees/viewmodel/loft_bird_counts_cubit.dart';
import '../../features/chat/model/datasources/chat_remote_datasource.dart';
import '../../features/chat/model/datasources/real_chat_remote_datasource.dart';
import '../../features/chat/model/chat_repository.dart';
import '../../features/chat/model/chat_repository_impl.dart';
import '../../features/chat/viewmodel/chat_badge_cubit.dart';
import '../../features/chat/viewmodel/chat_bloc.dart';
import '../../features/feed/model/datasources/feed_remote_datasource.dart';
import '../../features/feed/model/datasources/real_feed_remote_datasource.dart';
import '../../features/feed/model/feed_repository.dart';
import '../../features/feed/model/feed_repository_impl.dart';
import '../../features/feed/viewmodel/feed_bloc.dart';
import '../../features/feed/viewmodel/seller_followers_bloc.dart';
import '../../features/promotions/model/datasources/promotions_remote_datasource.dart';
import '../../features/promotions/model/datasources/real_promotions_remote_datasource.dart';
import '../../features/promotions/model/promotions_repository.dart';
import '../../features/promotions/model/promotions_repository_impl.dart';
import '../../features/promotions/viewmodel/promotions_bloc.dart';
import '../../features/promotions/viewmodel/buy_with_cashback_bloc.dart';
import '../../features/loyalty/viewmodel/badges_bloc.dart';
import '../../features/lucky_wheel/model/datasources/lucky_wheel_datasource.dart';
import '../../features/lucky_wheel/model/datasources/real_lucky_wheel_datasource.dart';
import '../../features/lucky_wheel/viewmodel/lucky_wheel_bloc.dart';
import '../../features/lucky_wheel/viewmodel/lucky_wheel_history_cubit.dart';
import '../../features/referrals/model/datasources/referrals_remote_datasource.dart';
import '../../features/referrals/model/datasources/real_referrals_remote_datasource.dart';
import '../../features/referrals/model/referrals_repository.dart';
import '../../features/referrals/model/referrals_repository_impl.dart';
import '../../features/referrals/viewmodel/invite_campaign_cubit.dart';
import '../../features/referrals/viewmodel/referral_inviter_cubit.dart';
import '../../features/referrals/viewmodel/referrals_bloc.dart';
import '../../features/transfers/model/datasources/transfers_remote_datasource.dart';
import '../../features/transfers/model/datasources/real_transfers_remote_datasource.dart';
import '../../features/transfers/model/transfers_repository.dart';
import '../../features/transfers/model/transfers_repository_impl.dart';
import '../../features/transfers/viewmodel/transfers_bloc.dart';
import '../../features/transfers/viewmodel/loft_addition_requests_bloc.dart';
import '../../features/electronic_clocks/model/datasources/clocks_remote_datasource.dart';
import '../../features/electronic_clocks/model/datasources/real_clocks_remote_datasource.dart';
import '../../features/electronic_clocks/model/clocks_repository.dart';
import '../../features/electronic_clocks/model/clocks_repository_impl.dart';
import '../../features/electronic_clocks/viewmodel/clocks_bloc.dart';
import '../../features/electronic_clocks/viewmodel/agent_request_bloc.dart';
import '../../features/favorites/model/datasources/favorites_remote_datasource.dart';
import '../../features/favorites/model/datasources/real_favorites_remote_datasource.dart';
import '../../features/favorites/model/favorites_repository.dart';
import '../../features/favorites/model/favorites_repository_impl.dart';
import '../../features/sponsors/model/datasources/sponsors_remote_datasource.dart';
import '../../features/sponsors/model/datasources/real_sponsors_remote_datasource.dart';
import '../../features/sponsors/model/sponsors_repository.dart';
import '../../features/sponsors/model/sponsors_repository_impl.dart';
import '../../features/sponsors/viewmodel/sponsors_bloc.dart';
import '../../features/sponsors/model/datasources/seller_sponsors_remote_datasource.dart';
import '../../features/sponsors/model/datasources/real_seller_sponsors_remote_datasource.dart';
import '../../features/sponsors/model/seller_sponsors_repository.dart';
import '../../features/sponsors/model/seller_sponsors_repository_impl.dart';
import '../../features/sponsors/viewmodel/seller_sponsors_bloc.dart';
import '../../features/advertise/model/datasources/advertise_remote_datasource.dart';
import '../../features/advertise/model/datasources/real_advertise_remote_datasource.dart';
import '../../features/advertise/model/repositories/advertise_repository.dart';
import '../../features/advertise/model/repositories/advertise_repository_impl.dart';
import '../../features/advertise/viewmodel/advertise_cubit.dart';
import '../../features/support/model/datasources/support_remote_datasource.dart';
import '../../features/support/model/datasources/real_support_remote_datasource.dart';
import '../../features/support/model/repositories/support_repository.dart';
import '../../features/support/model/repositories/support_repository_impl.dart';
import '../../features/support/viewmodel/support_cubit.dart';
import '../network/dio_client.dart';
import '../network/notification_socket_service.dart';
import '../network/token_storage.dart';
import '../currency/currency_cubit.dart';
import '../timezone/timezone_cubit.dart';
import '../../features/app_ads/model/datasources/app_ads_remote_datasource.dart';
import '../../features/app_ads/model/datasources/real_app_ads_remote_datasource.dart';
import '../../features/app_ads/model/repositories/app_ads_repository.dart';
import '../../features/app_ads/viewmodel/ticker_messages_cubit.dart';
import '../currency/exchange_rates_remote_datasource.dart';
import '../currency/exchange_rates_repository.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // ── Core ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());
  sl.registerLazySingleton<DioClient>(() => DioClient(sl()));

  // ── Auth ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => RealAuthRemoteDataSource(sl(), sl()),
  );
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => AuthBloc(repository: sl()));

  // ── Auctions ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuctionsRemoteDataSource>(
    () => RealAuctionsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<AuctionsRepository>(
    () => AuctionsRepositoryImpl(sl()),
  );
  sl.registerFactory(
    () => AuctionsBloc(
      repository: sl(),
      racesRepository: sl(),
      favoritesRepository: sl(),
    ),
  );
  sl.registerFactory(() => AuctionWinsBloc(repository: sl()));

  // ── Market ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<MarketRemoteDataSource>(
    () => RealMarketRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<MarketRepository>(() => MarketRepositoryImpl(sl()));
  sl.registerFactory(
    () => MarketBloc(
      repository: sl(),
      favoritesRepository: sl(),
      currencyCubit: sl(),
    ),
  );

  // ── Rooms (customer-facing seller-room content) ─────────────────────────────
  sl.registerFactory(
    () => RoomBloc(auctionsRepository: sl(), marketRepository: sl()),
  );

  // ── Pigeon ID ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PigeonRemoteDataSource>(
    () => RealPigeonRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PigeonRepository>(() => PigeonRepositoryImpl(sl()));
  sl.registerFactory(() => PigeonIdBloc(repository: sl()));

  // ── Seller Products ───────────────────────────────────────────────────────
  sl.registerLazySingleton<SellerProductsDataSource>(
    () => RealSellerProductsDataSource(sl()),
  );
  sl.registerLazySingleton<SellerProductsRepository>(
    () => SellerProductsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => SellerProductsBloc(repository: sl()));

  // ── Cart ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => RealCartRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()));
  sl.registerLazySingleton(
    () => CartBloc(
      repository: sl<CartRepository>(),
      paymentsRepository: sl<PaymentsRepository>(),
    ),
  );

  // ── Profile ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => RealProfileRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ProfileBloc(repository: sl()));
  sl.registerLazySingleton(
    () => DisplayNameCubit(repository: sl(), authBloc: sl()),
  );
  sl.registerLazySingleton(
    () => AccountActivationCubit(repository: sl(), authBloc: sl()),
  );
  sl.registerLazySingleton(
    () => LoftAccountSwitcherCubit(repository: sl(), authBloc: sl()),
  );

  // ── Currency ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ExchangeRatesRemoteDataSource>(
    () => RealExchangeRatesRemoteDataSource(),
  );
  sl.registerLazySingleton<ExchangeRatesRepository>(
    () => ExchangeRatesRepositoryImpl(remote: sl()),
  );
  sl.registerLazySingleton(
    () => CurrencyCubit(
      profileRepository: sl(),
      ratesRepository: sl(),
      authBloc: sl(),
    ),
  );

  // ── Timezone ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton(
    () => TimezoneCubit(profileRepository: sl(), authBloc: sl()),
  );

  sl.registerLazySingleton<PointsRemoteDataSource>(
    () => RealPointsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<NotificationsRemoteDataSource>(
    () => RealNotificationsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<AppLifecycleService>(() => AppLifecycleService());
  sl.registerLazySingleton<NotificationSocketService>(
    () => NotificationSocketService(
      tokenStorage: sl(),
      dioClient: sl(),
      lifecycleService: sl(),
    ),
  );
  sl.registerLazySingleton<AppNotificationsCubit>(
    () => AppNotificationsCubit(
      repository: sl(),
      socketService: sl(),
      authBloc: sl(),
    ),
  );
  sl.registerFactory(
    () => NotificationsBloc(repository: sl(), notificationsCubit: sl()),
  );
  sl.registerLazySingleton<SubscriptionPackagesRemoteDataSource>(
    () => RealSubscriptionPackagesRemoteDataSource(sl()),
  );
  sl.registerFactory(() => PackagesBloc(datasource: sl()));
  sl.registerLazySingleton<SubscriptionsRemoteDataSource>(
    () => RealSubscriptionsRemoteDataSource(sl()),
  );
  sl.registerFactory(
    () => SubscriptionBuilderBloc(datasource: sl(), pedigreesRepository: sl()),
  );
  sl.registerFactory(() => MySubscriptionBloc(datasource: sl()));
  sl.registerFactory(() => BackupsBloc(datasource: sl()));
  sl.registerLazySingleton<PointPurchasesRemoteDataSource>(
    () => RealPointPurchasesRemoteDataSource(sl()),
  );
  sl.registerFactory(() => PointPurchasesBloc(datasource: sl()));
  sl.registerLazySingleton<AuctionBoostsRemoteDataSource>(
    () => RealAuctionBoostsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ActivityRemoteDataSource>(
    () => RealActivityRemoteDataSource(sl()),
  );

  sl.registerLazySingleton<AppAdsRemoteDataSource>(
    () => RealAppAdsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<AppAdsRepository>(() => AppAdsRepositoryImpl(sl()));
  sl.registerLazySingleton(
    () => TickerMessagesCubit(repository: sl(), authBloc: sl()),
  );

  sl.registerLazySingleton<SellerHomeRemoteDataSource>(
    () => RealSellerHomeRemoteDataSource(sl()),
  );

  // ── Races ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<RacesRemoteDataSource>(
    () => RealRacesRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<RacesRepository>(() => RacesRepositoryImpl(sl()));
  sl.registerFactory(() => RacesBloc(repository: sl()));

  // ── Ratings & Comments ────────────────────────────────────────────────────
  sl.registerLazySingleton<RatingsRemoteDataSource>(
    () => RealRatingsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<RatingsRepository>(
    () => RatingsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => RatingsBloc(repository: sl()));

  // ── Payments ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PaymentsRemoteDataSource>(
    () => RealPaymentsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PaymentsRepository>(
    () => PaymentsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => PaymentsBloc(repository: sl()));

  sl.registerLazySingleton<ComplaintsRemoteDataSource>(
    () => RealComplaintsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ComplaintsRepository>(
    () => ComplaintsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ComplaintsBloc(repository: sl()));

  // ── Insights ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<InsightsRemoteDataSource>(
    () => RealInsightsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<InsightsRepository>(
    () => InsightsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => InsightsBloc(repository: sl()));
  sl.registerFactory(() => LoftOverviewCubit(repository: sl()));

  // ── Pedigrees ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PedigreesRemoteDataSource>(
    () => RealPedigreesRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PedigreesRepository>(
    () => PedigreesRepositoryImpl(sl()),
  );
  sl.registerFactory(() => PedigreesBloc(repository: sl()));
  sl.registerLazySingleton<PedigreeBirdsRemoteDataSource>(
    () => RealPedigreeBirdsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PedigreeBirdsRepository>(
    () => PedigreeBirdsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => PedigreeBirdsBloc(repository: sl()));
  sl.registerFactory(() => LoftBirdCountsCubit(repository: sl()));
  sl.registerLazySingleton(() => PedigreeTreeCubit(sl()));
  sl.registerLazySingleton<PedigreeMedicationsRemoteDataSource>(
    () => RealPedigreeMedicationsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PedigreeMedicationsRepository>(
    () => PedigreeMedicationsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => PedigreeMedicationsCubit(repository: sl()));
  sl.registerFactory(
    () => PedigreeCertificateCubit(
      pedigreesRepository: sl(),
      subscriptionsDataSource: sl(),
    ),
  );

  // ── Chat ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => RealChatRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl()));
  sl.registerFactory(() => ChatBloc(repository: sl(), socketService: sl()));
  sl.registerLazySingleton(
    () => ChatBadgeCubit(repository: sl(), socketService: sl()),
  );

  // ── Feed ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FeedRemoteDataSource>(
    () => RealFeedRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<FeedRepository>(() => FeedRepositoryImpl(sl()));
  sl.registerFactory(() => FeedBloc(repository: sl()));
  sl.registerFactory(() => SellerFollowersBloc(repository: sl()));

  // ── Promotions ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PromotionsRemoteDataSource>(
    () => RealPromotionsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PromotionsRepository>(
    () => PromotionsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => PromotionsBloc(repository: sl()));
  sl.registerFactory(
    () => BuyWithCashbackBloc(datasource: sl<PointsRemoteDataSource>()),
  );

  // ── Loyalty / Badges ─────────────────────────────────────────────────────
  sl.registerFactory(
    () => BadgesBloc(datasource: sl<PointsRemoteDataSource>()),
  );

  // ── Home ──────────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => HomeBloc(
      auctionsRepository: sl(),
      sellerHomeRemote: sl(),
      pointsRemote: sl(),
      notificationsCubit: sl(),
      activationCubit: sl(),
      currencyCubit: sl(),
    ),
  );

  // ── Lucky Wheel ───────────────────────────────────────────────────────────
  sl.registerLazySingleton<LuckyWheelDataSource>(
    () => RealLuckyWheelDataSource(sl()),
  );
  sl.registerFactory(() => LuckyWheelBloc(datasource: sl()));
  sl.registerFactory<LuckyWheelHistoryCubit>(
    () => LuckyWheelHistoryCubit(sl()),
  );

  // ── Referrals ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ReferralsRemoteDataSource>(
    () => RealReferralsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ReferralsRepository>(
    () => ReferralsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => ReferralsBloc(repository: sl()));
  sl.registerFactory(() => InviteCampaignCubit(repository: sl()));
  sl.registerFactory(() => ReferralInviterCubit(repository: sl()));

  // ── Transfers ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<TransfersRemoteDataSource>(
    () => RealTransfersRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<TransfersRepository>(
    () => TransfersRepositoryImpl(sl()),
  );
  sl.registerFactory(() => TransfersBloc(repository: sl()));
  sl.registerFactory(() => LoftAdditionRequestsBloc(repository: sl()));

  // ── Electronic Clocks ─────────────────────────────────────────────────────
  sl.registerLazySingleton<ClocksRemoteDataSource>(
    () => RealClocksRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<ClocksRepository>(() => ClocksRepositoryImpl(sl()));
  sl.registerFactory(() => ClocksBloc(repository: sl()));
  sl.registerFactory(() => AgentRequestBloc(sl()));

  // ── Sponsors ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SponsorsRemoteDataSource>(
    () => RealSponsorsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<SponsorsRepository>(
    () => SponsorsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => SponsorsBloc(repository: sl()));
  sl.registerLazySingleton<SellerSponsorsRemoteDataSource>(
    () => RealSellerSponsorsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<SellerSponsorsRepository>(
    () => SellerSponsorsRepositoryImpl(sl()),
  );
  sl.registerFactory(() => SellerSponsorsBloc(repository: sl()));

  // ── Favorites ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FavoritesRemoteDataSource>(
    () => RealFavoritesRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(sl()),
  );

  // ── Support ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SupportRemoteDataSource>(
    () => RealSupportRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<SupportRepository>(
    () => SupportRepositoryImpl(sl()),
  );
  sl.registerFactory(() => SupportCubit(repository: sl()));

  // ── Advertise ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AdvertiseRemoteDataSource>(
    () => RealAdvertiseRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<AdvertiseRepository>(
    () => AdvertiseRepositoryImpl(sl()),
  );
  sl.registerFactory(
    () => AdvertiseCubit(repository: sl(), supportRepository: sl()),
  );
}
