import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'consignment_screen.dart';
import '../../../../core/di/dependencies.dart';
import '../../domain/entities/buyer_profile.dart';
import '../viewmodels/profile_view_model.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _shopNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _gisLinkController = TextEditingController();

  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      ref.read(profileViewModelProvider).loadProfile();
    });
  }

  void _initializeControllers(BuyerProfile profile) {
    if (_controllersInitialized) return;

    _shopNameController.text = profile.shopName;
    _phoneController.text = profile.phone;
    _gisLinkController.text = profile.gisLink ?? '';

    _controllersInitialized = true;
  }

  void _startEditing(ProfileViewModel viewModel) {
    final profile = viewModel.profile;
    if (profile == null) return;

    _shopNameController.text = profile.shopName;
    _phoneController.text = profile.phone;
    _gisLinkController.text = profile.gisLink ?? '';

    viewModel.startEditing();
  }

  Future<void> _saveProfile(ProfileViewModel viewModel) async {
    final success = await viewModel.saveProfile(
      shopName: _shopNameController.text,
      phone: _phoneController.text,
      gisLink: _gisLinkController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Профиль успешно обновлён'),
        ),
      );
    }
  }

  void _openConsignment() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ConsignmentScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _phoneController.dispose();
    _gisLinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(profileViewModelProvider);
    final profile = viewModel.profile;

    if (profile != null) {
      _initializeControllers(profile);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: [
          if (profile != null && !viewModel.isEditing)
            IconButton(
              onPressed: () => _startEditing(viewModel),
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Редактировать',
            ),
        ],
      ),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(ProfileViewModel viewModel) {
    if (viewModel.isLoading && viewModel.profile == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.profile == null) {
      return _buildErrorState(viewModel);
    }

    if (viewModel.isEditing) {
      return _buildEditForm(viewModel);
    }

    return _buildProfileInfo(viewModel);
  }

  Widget _buildErrorState(ProfileViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              viewModel.error ?? 'Не удалось загрузить профиль',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: viewModel.isLoading
                  ? null
                  : viewModel.loadProfile,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfo(ProfileViewModel viewModel) {
    final profile = viewModel.profile!;

    return RefreshIndicator(
      onRefresh: viewModel.loadProfile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(profile),
          const SizedBox(height: 24),

          _buildSectionTitle('Данные магазина'),
          const SizedBox(height: 12),

          _buildInfoTile(
            icon: Icons.store_outlined,
            title: 'Название магазина',
            value: profile.shopName,
          ),
          _buildInfoTile(
            icon: Icons.phone_outlined,
            title: 'Телефон',
            value: profile.phone,
          ),
          _buildInfoTile(
            icon: Icons.location_city_outlined,
            title: 'Город',
            value: profile.cityName ?? 'Не указан',
          ),
          _buildInfoTile(
            icon: Icons.map_outlined,
            title: 'Район',
            value: profile.districtName ?? 'Не указан',
          ),
          _buildInfoTile(
            icon: Icons.link,
            title: 'Ссылка 2ГИС',
            value: profile.gisLink?.isNotEmpty == true
                ? profile.gisLink!
                : 'Не указана',
          ),

          const SizedBox(height: 24),

          _buildSectionTitle('Финансы'),
          const SizedBox(height: 12),

          _buildConsignmentTile(viewModel),

          const SizedBox(height: 24),

          _buildSectionTitle('Аккаунт'),
          const SizedBox(height: 12),

          _buildInfoTile(
            icon: Icons.tag,
            title: 'Telegram ID',
            value: profile.tgId.toString(),
          ),

          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: () => _startEditing(viewModel),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Редактировать профиль'),
          ),
        ],
      ),
    );
  }

  Widget _buildConsignmentTile(ProfileViewModel viewModel) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.account_balance_wallet_outlined),
        ),
        title: const Text('Консигнация'),
        subtitle: Text(
          viewModel.isLoadingConsignments
              ? 'Загрузка данных...'
              : viewModel.consignmentError != null
                  ? 'Не удалось загрузить данные'
                  : 'Задолженности и кредитные лимиты поставщиков',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _openConsignment,
      ),
    );
  }

  Widget _buildHeader(BuyerProfile profile) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              child: Icon(
                Icons.store,
                size: 30,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.shopName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.phone,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  Widget _buildEditForm(ProfileViewModel viewModel) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Редактирование профиля',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),

        _buildTextField(
          controller: _shopNameController,
          label: 'Название магазина',
          icon: Icons.store_outlined,
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _phoneController,
          label: 'Номер телефона',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _gisLinkController,
          label: 'Ссылка 2ГИС',
          icon: Icons.link,
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 20),

        DropdownButtonFormField<int>(
          initialValue: viewModel.selectedCityId,
          decoration: const InputDecoration(
            labelText: 'Город',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_city),
          ),
          items: viewModel.cities.map((city) {
            return DropdownMenuItem<int>(
              value: city.id,
              child: Text(city.name),
            );
          }).toList(),
          onChanged: viewModel.isSaving
              ? null
              : viewModel.selectCity,
        ),

        const SizedBox(height: 16),

        if (viewModel.isLoadingDistricts)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(),
            ),
          )
        else
          DropdownButtonFormField<int>(
            initialValue: viewModel.selectedDistrictId,
            decoration: const InputDecoration(
              labelText: 'Район',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: viewModel.districts.map((district) {
              return DropdownMenuItem<int>(
                value: district.id,
                child: Text(district.name),
              );
            }).toList(),
            onChanged: viewModel.isSaving ||
                    viewModel.selectedCityId == null
                ? null
                : viewModel.selectDistrict,
          ),

        if (viewModel.error != null) ...[
          const SizedBox(height: 16),
          Text(
            viewModel.error!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],

        const SizedBox(height: 24),

        FilledButton(
          onPressed: viewModel.isSaving ||
                  viewModel.isLoadingDistricts
              ? null
              : () => _saveProfile(viewModel),
          child: viewModel.isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Сохранить'),
        ),

        const SizedBox(height: 8),

        TextButton(
          onPressed: viewModel.isSaving
              ? null
              : viewModel.cancelEditing,
          child: const Text('Отмена'),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}