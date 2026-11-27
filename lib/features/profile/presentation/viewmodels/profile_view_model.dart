import 'package:flutter/foundation.dart';
import '../../domain/entities/buyer_consignment.dart';
import '../../domain/entities/buyer_profile.dart';
import '../../domain/entities/profile_location.dart';
import '../../domain/usecases/get_buyer_consignments_use_case.dart';
import '../../domain/usecases/get_buyer_profile_use_case.dart';
import '../../domain/usecases/get_profile_cities_use_case.dart';
import '../../domain/usecases/get_profile_districts_use_case.dart';
import '../../domain/usecases/update_buyer_profile_use_case.dart';
import '../../../../core/network/api_exception.dart';

class ProfileViewModel extends ChangeNotifier {
  final GetBuyerProfileUseCase _getProfileUseCase;
  final UpdateBuyerProfileUseCase _updateProfileUseCase;
  final GetProfileCitiesUseCase _getCitiesUseCase;
  final GetProfileDistrictsUseCase _getDistrictsUseCase;
  final GetBuyerConsignmentsUseCase _getConsignmentsUseCase;

  ProfileViewModel({
    required GetBuyerProfileUseCase getProfileUseCase,
    required UpdateBuyerProfileUseCase updateProfileUseCase,
    required GetProfileCitiesUseCase getCitiesUseCase,
    required GetProfileDistrictsUseCase getDistrictsUseCase,
    required GetBuyerConsignmentsUseCase getConsignmentsUseCase,
  })  : _getProfileUseCase = getProfileUseCase,
        _updateProfileUseCase = updateProfileUseCase,
        _getCitiesUseCase = getCitiesUseCase,
        _getDistrictsUseCase = getDistrictsUseCase,
        _getConsignmentsUseCase = getConsignmentsUseCase;

  BuyerProfile? _profile;
  BuyerProfile? get profile => _profile;

  List<BuyerConsignment> _consignments = [];
  List<BuyerConsignment> get consignments => _consignments;

  bool _isLoadingConsignments = false;
  bool get isLoadingConsignments => _isLoadingConsignments;

  String? _consignmentError;
  String? get consignmentError => _consignmentError;

  List<ProfileLocation> _cities = [];
  List<ProfileLocation> get cities => _cities;

  List<ProfileLocation> _districts = [];
  List<ProfileLocation> get districts => _districts;

  int? _selectedCityId;
  int? get selectedCityId => _selectedCityId;

  int? _selectedDistrictId;
  int? get selectedDistrictId => _selectedDistrictId;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _isLoadingDistricts = false;
  bool get isLoadingDistricts => _isLoadingDistricts;

  bool _isEditing = false;
  bool get isEditing => _isEditing;

  String? _error;
  String? get error => _error;

  bool _disposed = false;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  String _errorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Произошла ошибка. Попробуйте ещё раз.';
  }


  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      _profile = await _getProfileUseCase();
    } catch (e) {
      _error = _errorMessage(e);
    } finally {
      _isLoading = false;
      _notify();
    }

    if (_profile != null) {
      await loadConsignments();
    }
  }

  Future<void> startEditing() async {
    if (_profile == null) return;

    _error = null;
    _isEditing = true;

    _selectedCityId = _profile!.cityId;
    _selectedDistrictId = _profile!.districtId;

    _notify();

    try {
      _cities = await _getCitiesUseCase();

      if (_selectedCityId != null) {
        await _loadDistricts(_selectedCityId!);
      }
    } catch (e) {
      _error = _errorMessage(e);
      _notify();
    }
  }

  Future<void> selectCity(int? cityId) async {
    if (cityId == null || cityId == _selectedCityId) return;

    _selectedCityId = cityId;
    _selectedDistrictId = null;
    _districts = [];

    _notify();

    await _loadDistricts(cityId);
  }

  Future<void> _loadDistricts(int cityId) async {
    _isLoadingDistricts = true;
    _error = null;
    _notify();

    try {
      _districts = await _getDistrictsUseCase(cityId);
    } catch (e) {
      _error = _errorMessage(e);
    } finally {
      _isLoadingDistricts = false;
      _notify();
    }
  }

  void selectDistrict(int? districtId) {
    _selectedDistrictId = districtId;
    _notify();
  }

  void cancelEditing() {
    _isEditing = false;
    _error = null;

    _selectedCityId = _profile?.cityId;
    _selectedDistrictId = _profile?.districtId;

    _notify();
  }

  Future<bool> saveProfile({
    required String shopName,
    required String phone,
    required String gisLink,
  }) async {
    if (_isSaving) return false;

    if (shopName.trim().isEmpty) {
      _error = 'Введите название магазина.';
      _notify();
      return false;
    }

    if (phone.trim().isEmpty) {
      _error = 'Введите номер телефона.';
      _notify();
      return false;
    }

    if (_selectedCityId == null || _selectedDistrictId == null) {
      _error = 'Выберите город и район.';
      _notify();
      return false;
    }

    _isSaving = true;
    _error = null;
    _notify();

    try {
      final updatedProfile = await _updateProfileUseCase(
        data: {
          'shop_name': shopName.trim(),
          'phone': phone.trim(),
          'gis_link': gisLink.trim(),
          'city_id': _selectedCityId,
          'district_id': _selectedDistrictId,
        },
      );

      _profile = updatedProfile;
      _isEditing = false;

      return true;
    } catch (e) {
      _error = _errorMessage(e);
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }


  Future<void> loadConsignments() async {
    if (_isLoadingConsignments) return;

    _isLoadingConsignments = true;
    _consignmentError = null;
    _notify();

    try {
      _consignments = await _getConsignmentsUseCase();
    } catch (e) {
      _consignmentError = _errorMessage(e);
    } finally {
      _isLoadingConsignments = false;
      _notify();
    }
  }


  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}