import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/sellers/domain/usecases/get_ready_order_use_case.dart';
import '../network/api_client.dart';
import '../storage/token_storage.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/presentation/viewmodels/login_view_model.dart';
import '../../features/sellers/data/datasources/sellers_remote_data_source.dart';
import '../../features/sellers/data/repositories/sellers_repository_impl.dart';
import '../../features/sellers/domain/repositories/sellers_repository.dart';
import '../../features/warehouse/data/datasources/warehouse_remote_data_source.dart';
import '../../features/warehouse/data/repositories/warehouse_repository_impl.dart';
import '../../features/warehouse/domain/repositories/warehouse_repository.dart';
import '../../features/warehouse/domain/usecases/get_warehouse_use_case.dart';
import '../../features/warehouse/domain/usecases/update_warehouse_product_use_case.dart';
import '../../features/warehouse/domain/usecases/delete_warehouse_product_use_case.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_buyer_profile_use_case.dart';
import '../../features/profile/domain/usecases/update_buyer_profile_use_case.dart';
import '../../features/profile/domain/usecases/get_profile_cities_use_case.dart';
import '../../features/profile/domain/usecases/get_profile_districts_use_case.dart';
import '../../features/profile/presentation/viewmodels/profile_view_model.dart';
import '../../features/warehouse/presentation/viewmodels/warehouse_view_model.dart';
import '../../features/sellers/domain/usecases/get_sellers_use_case.dart';
import '../../features/sellers/domain/usecases/get_seller_categories_use_case.dart';
import '../../features/sellers/domain/usecases/get_category_products_use_case.dart';
import '../../features/sellers/domain/usecases/search_seller_products_use_case.dart';
import '../../features/sellers/presentation/viewmodels/ready_order_view_model.dart';
import '../../features/sellers/presentation/viewmodels/ready_order_details_view_model.dart';
import '../../features/sellers/presentation/viewmodels/sellers_view_model.dart';
import '../../features/sellers/presentation/viewmodels/seller_categories_view_model.dart';
import '../../features/sellers/presentation/viewmodels/seller_products_view_model.dart';
import '../../features/orders/data/datasources/orders_remote_data_source.dart';
import '../../features/orders/data/repositories/orders_repository_impl.dart';
import '../../features/orders/domain/repositories/orders_repository.dart';
import '../../features/orders/domain/usecases/create_order_use_case.dart';
import '../../features/orders/presentation/viewmodels/create_order_view_model.dart';
import '../../features/orders/domain/usecases/get_buyer_orders_use_case.dart';
import '../../features/orders/domain/usecases/get_order_details_use_case.dart';
import '../../features/orders/presentation/viewmodels/orders_view_model.dart';
import '../../features/sellers/domain/usecases/search_category_products_use_case.dart';
import '../../features/prepayment/data/datasources/prepayment_remote_data_source.dart';
import '../../features/prepayment/data/repositories/prepayment_repository_impl.dart';
import '../../features/prepayment/domain/repositories/prepayment_repository.dart';
import '../../features/prepayment/domain/usecases/get_prepayment_settings_use_case.dart';
import '../../features/prepayment/presentation/viewmodels/prepayment_view_model.dart';
import '../../features/profile/domain/usecases/get_buyer_consignments_use_case.dart';
import '../../features/sellers/domain/usecases/get_favorite_sellers_use_case.dart';
import '../../features/sellers/domain/usecases/add_favorite_use_case.dart';
import '../../features/sellers/domain/usecases/remove_favorite_use_case.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.read(tokenStorageProvider));
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.read(apiClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.read(authRemoteDataSourceProvider),
    ref.read(tokenStorageProvider),
  );
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.read(authRepositoryProvider));
});

final loginViewModelProvider = ChangeNotifierProvider<LoginViewModel>((ref) {
  return LoginViewModel(
    ref.read(loginUseCaseProvider),
    ref.read(tokenStorageProvider),
  );
});

final buyerTgProvider = FutureProvider<int?>((ref) async {
  return ref.read(tokenStorageProvider).getBuyerTg();
});

final ordersRemoteDataSourceProvider =
    Provider<OrdersRemoteDataSource>((ref) {
  return OrdersRemoteDataSource(
    ref.read(apiClientProvider),
  );
});

final ordersRepositoryProvider =
    Provider<OrdersRepository>((ref) {
  return OrdersRepositoryImpl(
    ref.read(ordersRemoteDataSourceProvider),
  );
});

final createOrderUseCaseProvider =
    Provider<CreateOrderUseCase>((ref) {
  return CreateOrderUseCase(
    ref.read(ordersRepositoryProvider),
  );
});

final createOrderViewModelProvider =
    ChangeNotifierProvider.autoDispose<CreateOrderViewModel>((ref) {
  return CreateOrderViewModel(
    ref.read(createOrderUseCaseProvider),
  );
});

final getBuyerOrdersUseCaseProvider =
    Provider<GetBuyerOrdersUseCase>((ref) {
  return GetBuyerOrdersUseCase(
    ref.read(ordersRepositoryProvider),
  );
});

final getOrderDetailsUseCaseProvider =
    Provider<GetOrderDetailsUseCase>((ref) {
  return GetOrderDetailsUseCase(
    ref.read(ordersRepositoryProvider),
  );
});

final ordersViewModelProvider =
    ChangeNotifierProvider.autoDispose.family<OrdersViewModel, int>(
  (ref, buyerTg) {
    return OrdersViewModel(
      getBuyerOrdersUseCase: ref.read(
        getBuyerOrdersUseCaseProvider,
      ),
      buyerTg: buyerTg,
    );
  },
);

final orderDetailsProvider =
    FutureProvider.autoDispose.family(
  (ref, String key) async {
    final parts = key.split(':');
    final buyerTg = int.parse(parts[0]);
    final orderId = int.parse(parts[1]);

    return ref.read(getOrderDetailsUseCaseProvider)(
      buyerTg: buyerTg,
      orderId: orderId,
    );
  },
);

final prepaymentRemoteDataSourceProvider =
    Provider<PrepaymentRemoteDataSource>((ref) {
  return PrepaymentRemoteDataSource(
    ref.read(apiClientProvider),
  );
});

final prepaymentRepositoryProvider =
    Provider<PrepaymentRepository>((ref) {
  return PrepaymentRepositoryImpl(
    ref.read(prepaymentRemoteDataSourceProvider),
  );
});

final getPrepaymentSettingsUseCaseProvider =
    Provider<GetPrepaymentSettingsUseCase>((ref) {
  return GetPrepaymentSettingsUseCase(
    ref.read(prepaymentRepositoryProvider),
  );
});

final prepaymentViewModelProvider =
    ChangeNotifierProvider<PrepaymentViewModel>((ref) {
  return PrepaymentViewModel(
    ref.read(getPrepaymentSettingsUseCaseProvider),
  );
});

final sellersRemoteDataSourceProvider = Provider<SellersRemoteDataSource>((
  ref,
) {
  return SellersRemoteDataSource(ref.read(apiClientProvider));
});

final sellersRepositoryProvider = Provider<SellersRepository>((ref) {
  return SellersRepositoryImpl(ref.read(sellersRemoteDataSourceProvider));
});

final getSellersUseCaseProvider = Provider<GetSellersUseCase>((ref) {
  return GetSellersUseCase(ref.read(sellersRepositoryProvider));
});

final getFavoriteSellersUseCaseProvider =
    Provider<GetFavoriteSellersUseCase>((ref) {
  return GetFavoriteSellersUseCase(
    ref.read(sellersRepositoryProvider),
  );
});

final addFavoriteUseCaseProvider =
    Provider<AddFavoriteUseCase>((ref) {
  return AddFavoriteUseCase(
    ref.read(sellersRepositoryProvider),
  );
});

final removeFavoriteUseCaseProvider =
    Provider<RemoveFavoriteUseCase>((ref) {
  return RemoveFavoriteUseCase(
    ref.read(sellersRepositoryProvider),
  );
});

final getSellerCategoriesUseCaseProvider = Provider<GetSellerCategoriesUseCase>(
  (ref) {
    return GetSellerCategoriesUseCase(ref.read(sellersRepositoryProvider));
  },
);

final getCategoryProductsUseCaseProvider = Provider<GetCategoryProductsUseCase>(
  (ref) {
    return GetCategoryProductsUseCase(ref.read(sellersRepositoryProvider));
  },
);

final searchSellerProductsUseCaseProvider =
    Provider<SearchSellerProductsUseCase>((ref) {
      return SearchSellerProductsUseCase(ref.read(sellersRepositoryProvider));
    });

final searchCategoryProductsUseCaseProvider =
    Provider<SearchCategoryProductsUseCase>((ref) {
      return SearchCategoryProductsUseCase(ref.read(sellersRepositoryProvider),);
  });

final sellersViewModelProvider =
      ChangeNotifierProvider.autoDispose<SellersViewModel>((ref) {
      return SellersViewModel(
      getSellersUseCase: ref.read(getSellersUseCaseProvider),
      addFavoriteUseCase: ref.read(addFavoriteUseCaseProvider),
      removeFavoriteUseCase: ref.read(removeFavoriteUseCaseProvider),
    );
  });

final sellerCategoriesViewModelProvider = ChangeNotifierProvider.autoDispose
    .family<SellerCategoriesViewModel, int>((ref, sellerId) {
      return SellerCategoriesViewModel(
        getCategoriesUseCase: ref.read(getSellerCategoriesUseCaseProvider),
        searchProductsUseCase: ref.read(searchSellerProductsUseCaseProvider),
        sellerId: sellerId,
      );
    });

final sellerProductsViewModelProvider =
    ChangeNotifierProvider.autoDispose
        .family<SellerProductsViewModel, SellerProductsParams>(
  (ref, params) {
    return SellerProductsViewModel(
      getProductsUseCase: ref.read(getCategoryProductsUseCaseProvider),
      searchProductsUseCase:
          ref.read(searchCategoryProductsUseCaseProvider),
      sellerId: params.sellerId,
      categoryId: params.categoryId,
    );
  },
);

final getReadyOrderUseCaseProvider =
    Provider<GetReadyOrderUseCase>((ref) {
  return GetReadyOrderUseCase(
    ref.read(sellersRepositoryProvider),
  );
});

final readyOrderDetailsViewModelProvider =
    ChangeNotifierProvider.autoDispose
        .family<ReadyOrderDetailsViewModel, ReadyOrderDetailsParams>(
  (ref, params) {
    return ReadyOrderDetailsViewModel(
      getReadyOrderUseCase: ref.read(getReadyOrderUseCaseProvider),
      sellerId: params.sellerId,
      buyerTg: params.buyerTg,
    );
  },
);

final readyOrderViewModelProvider =
      ChangeNotifierProvider.autoDispose<ReadyOrderViewModel>((ref) {
    return ReadyOrderViewModel(
      getFavoriteSellersUseCase:
          ref.read(getFavoriteSellersUseCaseProvider),
      removeFavoriteUseCase:
          ref.read(removeFavoriteUseCaseProvider),
    );
});

final warehouseRemoteDataSourceProvider =
    Provider<WarehouseRemoteDataSource>((ref) {
  return WarehouseRemoteDataSource(
    ref.read(apiClientProvider),
  );
});

final warehouseRepositoryProvider =
    Provider<WarehouseRepository>((ref) {
  return WarehouseRepositoryImpl(
    ref.read(warehouseRemoteDataSourceProvider),
  );
});

final getWarehouseUseCaseProvider =
    Provider<GetWarehouseUseCase>((ref) {
  return GetWarehouseUseCase(
    ref.read(warehouseRepositoryProvider),
  );
});

final updateWarehouseProductUseCaseProvider =
    Provider<UpdateWarehouseProductUseCase>((ref) {
  return UpdateWarehouseProductUseCase(
    ref.read(warehouseRepositoryProvider),
  );
});

final deleteWarehouseProductUseCaseProvider =
    Provider<DeleteWarehouseProductUseCase>((ref) {
  return DeleteWarehouseProductUseCase(
    ref.read(warehouseRepositoryProvider),
  );
});

final warehouseViewModelProvider =
    ChangeNotifierProvider.autoDispose.family<WarehouseViewModel, int>(
  (ref, buyerTg) {
    return WarehouseViewModel(
      getWarehouseUseCase: ref.read(getWarehouseUseCaseProvider),
      updateWarehouseProductUseCase:
          ref.read(updateWarehouseProductUseCaseProvider),
      deleteWarehouseProductUseCase:
          ref.read(deleteWarehouseProductUseCaseProvider),
      buyerTg: buyerTg,
    );
  },
);

final profileRemoteDataSourceProvider =
    Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSource(
    ref.read(apiClientProvider),
  );
});

final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    ref.read(profileRemoteDataSourceProvider),
  );
});

final getBuyerProfileUseCaseProvider =
    Provider<GetBuyerProfileUseCase>((ref) {
  return GetBuyerProfileUseCase(
    ref.read(profileRepositoryProvider),
  );
});

final getBuyerConsignmentsUseCaseProvider =
    Provider<GetBuyerConsignmentsUseCase>((ref) {
  return GetBuyerConsignmentsUseCase(
    ref.read(profileRepositoryProvider),
  );
});

final updateBuyerProfileUseCaseProvider =
    Provider<UpdateBuyerProfileUseCase>((ref) {
  return UpdateBuyerProfileUseCase(
    ref.read(profileRepositoryProvider),
  );
});

final getProfileCitiesUseCaseProvider =
    Provider<GetProfileCitiesUseCase>((ref) {
  return GetProfileCitiesUseCase(
    ref.read(profileRepositoryProvider),
  );
});

final getProfileDistrictsUseCaseProvider =
    Provider<GetProfileDistrictsUseCase>((ref) {
  return GetProfileDistrictsUseCase(
    ref.read(profileRepositoryProvider),
  );
});

final profileViewModelProvider =
    ChangeNotifierProvider.autoDispose<ProfileViewModel>((ref) {
  return ProfileViewModel(
    getProfileUseCase: ref.read(getBuyerProfileUseCaseProvider),
    updateProfileUseCase: ref.read(updateBuyerProfileUseCaseProvider),
    getCitiesUseCase: ref.read(getProfileCitiesUseCaseProvider),
    getDistrictsUseCase: ref.read(getProfileDistrictsUseCaseProvider),
    getConsignmentsUseCase:
        ref.read(getBuyerConsignmentsUseCaseProvider),
  );
});