import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../Screens/Browse_Screen/Provider/getProfileProvider.dart';
import '../../core/AuthService/AuthServiceProvider.dart';
import '../../core/Data/BodyModel/ProfileUpdateBodyModel.dart';
import '../../core/Data/responseModel/getProfileResModel.dart';
import '../../core/format.dart';
import '../../state/app_state.dart';
import '../lens3d.dart' show LoaderLens;
import '../shell.dart';

ScreenView profileScreen(BuildContext context, AppState s) => ScreenView([
      ProfileScreenWidget(s: s),
    ]);

class ProfileScreenWidget extends StatefulWidget {
  final AppState s;
  const ProfileScreenWidget({super.key, required this.s});

  @override
  State<ProfileScreenWidget> createState() => _ProfileScreenWidgetState();
}

class _ProfileScreenWidgetState extends State<ProfileScreenWidget> {
  int _selectedTab = 0; // 0: Profile details, 1: Shop details, 2: Documents
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isInitialized = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _entityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _courierController = TextEditingController();

  String? _customProfilePic;
  File? _pickedProfileImage;
  bool _isUploadingImage = false;
  String? _uploadedImageUrl;
  bool _isImageUploaded = false;
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _pickedProfileImage = File(pickedFile.path);
          _isImageUploaded = false;
          _uploadedImageUrl = null;
        });
        widget.s.info('Photo selected. Tap "Save" on photo to upload.');
      }
    } catch (e) {
      widget.s.info('Failed to pick photo: $e');
    }
  }

  Future<void> _uploadSelectedImage(WidgetRef ref) async {
    if (_pickedProfileImage == null) return;
    if (_isUploadingImage) return;

    setState(() {
      _isUploadingImage = true;
    });

    try {
      final service = ref.read(authServiceProvider);
      final response = await service.uploadImageData(file: _pickedProfileImage!);
      final newUrl = response.data?.imageUrl;

      if (newUrl != null && newUrl.isNotEmpty) {
        setState(() {
          _uploadedImageUrl = newUrl;
          _customProfilePic = newUrl;
          _isImageUploaded = true;
          _isUploadingImage = false;
        });
        widget.s.info('Image uploaded successfully! Click "Save" at top to update profile.');
      } else {
        setState(() {
          _isUploadingImage = false;
        });
        widget.s.info('Failed to upload image: No image URL returned');
      }
    } catch (e) {
      setState(() {
        _isUploadingImage = false;
      });
      widget.s.info('Image upload failed: $e');
    }
  }

  Future<void> _saveProfile(WidgetRef ref, Data? profile) async {
    if (_isSaving) return;

    final name = _nameController.text.trim();
    final companyName = _companyNameController.text.trim();
    var whatsapp = _whatsappController.text.trim();
    if (whatsapp.startsWith('+91')) {
      whatsapp = whatsapp.substring(3).trim();
    }
    final address = _addressController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final pincode = _pincodeController.text.trim();
    final email = (profile?.email?.trim().isNotEmpty == true ? profile!.email! : null) ?? 'vk@gmail.com';

    setState(() {
      _isSaving = true;
    });

    try {
      String? photoUrl = _uploadedImageUrl ?? _customProfilePic ?? profile?.profilePic;

      // If user selected an image but hasn't uploaded it via the photo Save button, upload it now
      if (_pickedProfileImage != null && !_isImageUploaded) {
        try {
          final service = ref.read(authServiceProvider);
          final uploadRes = await service.uploadImageData(file: _pickedProfileImage!);
          if (uploadRes.data?.imageUrl != null && uploadRes.data!.imageUrl!.isNotEmpty) {
            photoUrl = uploadRes.data!.imageUrl!;
            _uploadedImageUrl = photoUrl;
            _customProfilePic = photoUrl;
            _isImageUploaded = true;
          }
        } catch (uploadError) {
          debugPrint('Auto upload error: $uploadError');
        }
      }

      final body = ProfileUpdateBodyModel(
        name: name.isNotEmpty ? name : profile?.name,
        companyName: companyName.isNotEmpty ? companyName : profile?.companyName,
        email: email,
        whatsappNumber: whatsapp.isNotEmpty ? whatsapp : profile?.whatsappNumber,
        address: address.isNotEmpty ? address : profile?.address,
        city: city.isNotEmpty ? city : profile?.city,
        state: state.isNotEmpty ? state : profile?.state,
        pincode: pincode.isNotEmpty ? pincode : profile?.pincode,
        profilePic: photoUrl,
      );

      final service = ref.read(authServiceProvider);
      final response = await service.profileUpdateData(body: body);

      ref.invalidate(getProfileProvider);

      setState(() {
        _isInitialized = false;
        _isEditing = false;
        _isSaving = false;
        _pickedProfileImage = null;
        _isImageUploaded = false;
        _uploadedImageUrl = null;
      });

      widget.s.info(response.message ?? 'Profile updated successfully');
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      widget.s.info('Failed to update profile: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _whatsappController.dispose();
    _companyNameController.dispose();
    _entityController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _countryController.dispose();
    _courierController.dispose();
    super.dispose();
  }

  String? _resolveImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final clean = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return 'https://opticale-backend.onrender.com/$clean';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final profileAsync = ref.watch(getProfileProvider);

        return profileAsync.when(
          loading: () => _buildLoadingState(context, ref),
          error: (e, st) => _buildContent(context, null, ref),
          data: (res) => _buildContent(context, res.data, ref),
        );
      },
    );
  }

  Widget _buildLoadingState(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopBar(
          context,
          ref: ref,
          profile: null,
          companyName: widget.s.cust.name,
          entity: 'VK Smart Lens',
          approvalStatus: 'APPROVED',
          accountStatus: 'Credit Account',
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LoaderLens(),
                SizedBox(height: 16),
                Text(
                  'Loading account details...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF5D6370),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, Data? profile, WidgetRef ref) {
    // Dynamic data extraction from API
    final rawCompanyName = (profile?.companyName?.trim().isNotEmpty == true
            ? profile!.companyName!
            : profile?.name?.trim().isNotEmpty == true
                ? profile!.name!
                : null) ??
        widget.s.cust.name;

    final rawCustomerName = (profile?.name?.trim().isNotEmpty == true ? profile!.name! : null) ?? widget.s.cust.name;

    final rawEntity = (profile?.entity?.trim().isNotEmpty == true ? profile!.entity! : null) ?? 'Arah Optical';

    final phone = (profile?.phone?.trim().isNotEmpty == true ? profile!.phone! : null) ?? '9876543211';

    final rawWhatsappNumber = (profile?.whatsappNumber?.trim().isNotEmpty == true ? profile!.whatsappNumber! : null) ?? phone;

    final email = (profile?.email?.trim().isNotEmpty == true ? profile!.email! : null) ?? 'vk@gmail.com';

    final landline = (profile?.landlineNumber != null && profile?.landlineNumber != 0) ? profile!.landlineNumber.toString() : '141285385';

    final tier = (profile?.pricingTier?.trim().isNotEmpty == true
            ? profile!.pricingTier!
            : profile?.stockGrade?.trim().isNotEmpty == true
                ? profile!.stockGrade!
                : null) ??
        'STOCK PLATINUM';

    final approvalStatus = (profile?.approvalStatus?.trim().isNotEmpty == true ? profile!.approvalStatus!.toUpperCase() : null) ?? 'APPROVED';

    final accountStatus = (profile?.accountStatus?.trim().isNotEmpty == true ? profile!.accountStatus! : null) ?? 'Credit Account';

    final rawId = profile?.id ?? '3B54FE77';
    final customerId = rawId.length >= 8 ? rawId.substring(rawId.length - 8).toUpperCase() : rawId.toUpperCase();

    final creditLimit = profile?.creditLimit ?? profile?.totalLimit ?? widget.s.cust.limit;
    final formattedCreditLimit = money(creditLimit);

    final rawCity = (profile?.city?.trim().isNotEmpty == true ? profile!.city! : null) ?? 'Jaipur';
    final rawState = (profile?.state?.trim().isNotEmpty == true ? profile!.state! : null) ?? 'Rajasthan';

    final rawAddress = (profile?.address?.trim().isNotEmpty == true ? profile!.address! : null) ?? '—';
    final rawPincode = (profile?.pincode?.trim().isNotEmpty == true ? profile!.pincode! : null) ?? '—';
    final rawCountry = (profile?.country?.trim().isNotEmpty == true ? profile!.country! : null) ?? 'India';
    final rawCourier = (profile?.preferredCourier?.trim().isNotEmpty == true ? profile!.preferredCourier! : null) ?? 'Standard';

    final gstNo = (profile?.gstNo?.trim().isNotEmpty == true ? profile!.gstNo! : null) ?? '—';
    final panNo = (profile?.panNumber?.trim().isNotEmpty == true ? profile!.panNumber! : null) ?? '—';
    final adharNo = (profile?.adharNumber?.trim().isNotEmpty == true ? profile!.adharNumber! : null) ?? '—';

    // Initialize controller values once from API
    if (!_isInitialized) {
      _nameController.text = rawCustomerName;
      _whatsappController.text = rawWhatsappNumber;
      _companyNameController.text = rawCompanyName;
      _entityController.text = rawEntity;
      _addressController.text = rawAddress;
      _cityController.text = rawCity;
      _stateController.text = rawState;
      _pincodeController.text = rawPincode;
      _countryController.text = rawCountry;
      _courierController.text = rawCourier;
      _customProfilePic = profile?.profilePic;
      if (profile != null) {
        _isInitialized = true;
      }
    }

    final companyName = _companyNameController.text.isNotEmpty ? _companyNameController.text : rawCompanyName;
    final customerName = _nameController.text.isNotEmpty ? _nameController.text : rawCustomerName;
    final entity = _entityController.text.isNotEmpty ? _entityController.text : rawEntity;
    final whatsappNumber = _whatsappController.text.isNotEmpty ? _whatsappController.text : rawWhatsappNumber;
    final address = _addressController.text.isNotEmpty ? _addressController.text : rawAddress;
    final city = _cityController.text.isNotEmpty ? _cityController.text : rawCity;
    final state = _stateController.text.isNotEmpty ? _stateController.text : rawState;
    final pincode = _pincodeController.text.isNotEmpty ? _pincodeController.text : rawPincode;
    final country = _countryController.text.isNotEmpty ? _countryController.text : rawCountry;
    final courier = _courierController.text.isNotEmpty ? _courierController.text : rawCourier;
    final currentProfilePic = _customProfilePic ?? profile?.profilePic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),

        // Header Section (Title, Subtitle, Badges, Edit Details, Back button)
        _buildTopBar(
          context,
          ref: ref,
          profile: profile,
          companyName: companyName,
          entity: entity,
          approvalStatus: approvalStatus,
          accountStatus: accountStatus,
        ),

        const SizedBox(height: 14),

        // Top Summary Card
        _buildOverviewCard(
          context,
          profilePic: currentProfilePic,
          companyName: companyName,
          customerName: customerName,
          phone: phone,
          tier: tier,
          customerId: customerId,
          formattedCreditLimit: formattedCreditLimit,
          city: city,
          state: state,
        ),

        const SizedBox(height: 14),

        // Segmented Switcher (Profile details / Shop details / Documents)
        _buildSegmentedTabBar(),

        const SizedBox(height: 14),

        // Tab Content Card
        if (_selectedTab == 0)
          _buildProfileDetailsCard(
            context,
            ref: ref,
            profilePic: currentProfilePic,
            customerName: customerName,
            phone: phone,
            whatsappNumber: whatsappNumber,
            email: email,
            landline: landline,
          )
        else if (_selectedTab == 1)
          _buildShopDetailsCard(
            context,
            companyName: companyName,
            entity: entity,
            address: address,
            city: city,
            state: state,
            pincode: pincode,
            country: country,
            courier: courier,
          )
        else
          _buildDocumentsCard(
            context,
            gstNo: gstNo,
            gstImage: profile?.gstImage,
            panNo: panNo,
            panImage: profile?.panImage,
            adharNo: adharNo,
            adharImage: profile?.adharImage,
            visitingCard: profile?.visitingCard,
          ),

        const SizedBox(height: 28),
      ],
    );
  }

  // ---------------------------------------------------------------- Top Bar
  Widget _buildTopBar(
    BuildContext context, {
    required WidgetRef ref,
    required Data? profile,
    required String companyName,
    required String entity,
    required String approvalStatus,
    required String accountStatus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: widget.s.back,
              behavior: HitTestBehavior.opaque,
              child: Container(
                margin: const EdgeInsets.only(top: 2, right: 10),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE4DFD6)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: Color(0xFF1B2130),
                ),
              ),
            ),
            Expanded(
              child: Text(
                '$companyName — Account details',
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF161B26),
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _isSaving
                  ? null
                  : () {
                      if (_isEditing) {
                        _saveProfile(ref, profile);
                      } else {
                        setState(() {
                          _isEditing = true;
                        });
                      }
                    },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF192231),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isSaving) ...[
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Saving...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else ...[
                      Icon(
                        _isEditing ? Icons.check : Icons.edit_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isEditing ? 'Save' : 'Edit',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 46),
          child: Text(
            'Manage profile details, shop premises, and verification documents. · Entity: $entity',
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF6C6862),
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 46),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8F3E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  approvalStatus,
                  style: const TextStyle(
                    color: Color(0xFF137A3E),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAE5DC),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  accountStatus,
                  style: const TextStyle(
                    color: Color(0xFF4A453E),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Overview Card
  Widget _buildOverviewCard(
    BuildContext context, {
    required String? profilePic,
    required String companyName,
    required String customerName,
    required String phone,
    required String tier,
    required String customerId,
    required String formattedCreditLimit,
    required String city,
    required String state,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBE5DC), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _isEditing ? () => _showImageSourcePicker(context) : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _buildAvatarBox(profilePic, size: 52, borderRadius: 10),
                    if (_isEditing)
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          padding: const EdgeInsets.all(3.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF192231),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            companyName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF161B26),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFECE5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tier.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6C6A64),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$customerName · +91 $phone',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF767471),
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: Color(0xFFECE7DF)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  label: 'CUSTOMER ID',
                  value: '#$customerId',
                  valueColor: const Color(0xFF161B26),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricBox(
                  label: 'CREDIT LIMIT',
                  value: formattedCreditLimit,
                  valueColor: const Color(0xFF168B50),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricBox(
                  label: 'CITY & STATE',
                  value: '$city, $state',
                  valueColor: const Color(0xFF161B26),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBox({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5F0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEBE6DD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8A8781),
              letterSpacing: 0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Segmented Tab Bar
  Widget _buildSegmentedTabBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: const Color(0xFFECE7DF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _buildTabItem(title: 'Profile details', index: 0),
          _buildTabItem(title: 'Shop details', index: 1),
          _buildTabItem(title: 'Documents', index: 2),
        ],
      ),
    );
  }

  Widget _buildTabItem({required String title, required int index}) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1A2232) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF5D6370),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- Profile Details Tab (Card 2)
  Widget _buildProfileDetailsCard(
    BuildContext context, {
    required WidgetRef ref,
    required String? profilePic,
    required String customerName,
    required String phone,
    required String whatsappNumber,
    required String email,
    required String landline,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBE5DC), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Profile Details',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Color(0xFF161B26),
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Personal and primary operational contact information',
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF767471),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: Color(0xFFECE7DF)),
          const SizedBox(height: 16),

          // Field: Customer full name (Editable)
          _buildFormField(
            label: 'Customer full name',
            value: customerName,
            controller: _nameController,
            isEditable: true,
          ),
          const SizedBox(height: 14),

          // Field: Registered Mobile (Disabled)
          _buildFormField(
            label: 'Registered Mobile (Primary OTP Login)',
            value: '+91 $phone',
            isEditable: false,
            helperText: 'Used for login OTP verification. Cannot be changed directly.',
          ),
          const SizedBox(height: 14),

          // Field: WhatsApp number (Editable)
          _buildFormField(
            label: 'WhatsApp number (Order updates & dispatch alerts) *',
            value: '+91 $whatsappNumber',
            controller: _whatsappController,
            isEditable: true,
          ),
          const SizedBox(height: 14),

          // Field: Registered Email address (Disabled)
          _buildFormField(
            label: 'Registered Email address',
            value: email,
            isEditable: false,
          ),
          const SizedBox(height: 14),

          // Field: Landline / Desk Phone (Disabled)
          _buildFormField(
            label: 'Landline / Desk Phone (Registered)',
            value: landline,
            isEditable: false,
          ),
          const SizedBox(height: 14),

          // Field: Profile Photo / Avatar (Can be changed in edit mode)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile Photo / Avatar',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2530),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F5F0),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFEBE6DD)),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _isEditing ? () => _showImageSourcePicker(context) : null,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _buildAvatarBox(profilePic, size: 48, borderRadius: 8),
                          if (_isEditing)
                            Positioned(
                              right: -3,
                              bottom: -3,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF192231),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 9,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Profile Photo on file',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF161B26),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isEditing && _pickedProfileImage != null && !_isImageUploaded
                                ? 'Photo selected • Tap Save'
                                : _isImageUploaded
                                    ? 'Photo uploaded • Tap Save above'
                                    : 'Account owner or representative photo',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: _isEditing && _pickedProfileImage != null && !_isImageUploaded
                                  ? const Color(0xFFB45309)
                                  : _isImageUploaded
                                      ? const Color(0xFF15803D)
                                      : const Color(0xFF767471),
                              fontWeight: (_pickedProfileImage != null || _isImageUploaded)
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!_isEditing)
                      GestureDetector(
                        onTap: () => _viewImageDialog(
                          context,
                          title: 'Profile Photo',
                          rawPath: profilePic,
                        ),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD4CEC4)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.visibility_outlined,
                                size: 14,
                                color: Color(0xFF1E2530),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'View',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E2530),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_pickedProfileImage != null && !_isImageUploaded)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: _isUploadingImage ? null : () => _uploadSelectedImage(ref),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xFF192231),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_isUploadingImage) ...[
                                    const SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Text(
                                      'Saving...',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ] else ...[
                                    const Icon(
                                      Icons.cloud_upload_outlined,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Save',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: _isUploadingImage ? null : () => _showImageSourcePicker(context),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFD4CEC4)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.camera_alt_outlined, size: 14, color: Color(0xFF1E2530)),
                                  SizedBox(width: 3),
                                  Text(
                                    'Change',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E2530),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    else if (_isImageUploaded)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFA5D6A7)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF2E7D32)),
                                SizedBox(width: 3),
                                Text(
                                  'Saved',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _showImageSourcePicker(context),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFD4CEC4)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.camera_alt_outlined, size: 14, color: Color(0xFF1E2530)),
                                  SizedBox(width: 4),
                                  Text(
                                    'Change',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E2530),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      GestureDetector(
                        onTap: () => _showImageSourcePicker(context),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD4CEC4)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.camera_alt_outlined,
                                size: 14,
                                color: Color(0xFF1E2530),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Change',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E2530),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Bottom Action: Shop details ->
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2232),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Shop details →',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Shop Details Tab
  Widget _buildShopDetailsCard(
    BuildContext context, {
    required String companyName,
    required String entity,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String country,
    required String courier,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBE5DC), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Shop Details',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Color(0xFF161B26),
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Premises, shipping address, and business information',
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF767471),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: Color(0xFFECE7DF)),
          const SizedBox(height: 16),
          _buildFormField(
            label: 'Shop / Company Name',
            value: companyName,
            controller: _companyNameController,
            isEditable: true,
          ),
          const SizedBox(height: 14),
          _buildFormField(
            label: 'Entity Name',
            value: entity,
            controller: _entityController,
            isEditable: true,
          ),
          const SizedBox(height: 14),
          _buildFormField(
            label: 'Premises Address',
            value: address,
            controller: _addressController,
            isEditable: true,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildFormField(
                  label: 'City',
                  value: city,
                  controller: _cityController,
                  isEditable: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFormField(
                  label: 'State',
                  value: state,
                  controller: _stateController,
                  isEditable: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildFormField(
                  label: 'Pincode',
                  value: pincode,
                  controller: _pincodeController,
                  isEditable: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFormField(
                  label: 'Country',
                  value: country,
                  controller: _countryController,
                  isEditable: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildFormField(
            label: 'Preferred Courier Partner',
            value: courier,
            controller: _courierController,
            isEditable: true,
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _selectedTab = 0),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFD4CEC4)),
                  ),
                  child: const Text(
                    '← Profile details',
                    style: TextStyle(
                      color: Color(0xFF1A2232),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedTab = 2),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2232),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text(
                    'Documents →',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Documents Tab
  String _formatAadhaar(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '4564 5645 6456';
    final digits = raw.replaceAll(RegExp(r'\s+'), '');
    if (digits.length == 12) {
      return '${digits.substring(0, 4)} ${digits.substring(4, 8)} ${digits.substring(8, 12)}';
    }
    return raw;
  }

  Widget _buildCardMiniature(String type) {
    if (type == 'pan') {
      return Container(
        width: 46,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFE9F4F9),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFC7DEEC)),
        ),
        child: Column(
          children: [
            Container(
              height: 7,
              decoration: const BoxDecoration(
                color: Color(0xFF2C6EA0),
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
                    Container(
                      width: 13,
                      height: 15,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB4D4E8),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Icon(Icons.person, size: 9, color: Color(0xFF2C6EA0)),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 2.5, width: 16, color: const Color(0xFF7FAEC9)),
                          const SizedBox(height: 2),
                          Container(height: 2.5, width: 11, color: const Color(0xFF7FAEC9)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    } else if (type == 'aadhaar') {
      return Container(
        width: 46,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFDDD5C8)),
        ),
        child: Column(
          children: [
            Container(
              height: 4.5,
              decoration: const BoxDecoration(
                color: Color(0xFFFF9933),
                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0EBE1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Icon(Icons.person, size: 8, color: Color(0xFF8A8275)),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 2, width: 18, color: const Color(0xFF000080)),
                          const SizedBox(height: 1.5),
                          Container(height: 2, width: 13, color: const Color(0xFF9E9E9E)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 4.5,
              decoration: const BoxDecoration(
                color: Color(0xFF138808),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
              ),
            ),
          ],
        ),
      );
    } else if (type == 'visiting') {
      return Container(
        width: 46,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFF121824),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF28344A)),
        ),
        child: const Center(
          child: Icon(
            Icons.storefront_outlined,
            size: 15,
            color: Color(0xFFFFD166),
          ),
        ),
      );
    }

    return Container(
      width: 46,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5F0),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xFFDDD7CC)),
      ),
      child: const Center(
        child: Icon(
          Icons.description_outlined,
          size: 15,
          color: Color(0xFF8A8781),
        ),
      ),
    );
  }

  Widget _buildDocThumbnail(String? rawPath, {required String type}) {
    final imageUrl = _resolveImageUrl(rawPath);
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    if (hasImage) {
      return Container(
        width: 46,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFEBE6DD),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFDDD7CC)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildCardMiniature(type),
          ),
        ),
      );
    }

    return _buildCardMiniature(type);
  }

  Widget _buildDocSubCard({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBE6DD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildCopyableNumberField({
    required String label,
    required String value,
    required String copyLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E2530),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEBE6DD)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF161B26),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (value.isNotEmpty && value != '—') {
                    Clipboard.setData(ClipboardData(text: value));
                    widget.s.info('$copyLabel copied to clipboard');
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: Color(0xFF8A8781),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocRowField({
    required String label,
    required String docTitle,
    required String? rawPath,
    required String docType,
    Widget? topTrailing,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E2530),
              ),
            ),
            if (topTrailing != null) topTrailing,
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFEBE6DD)),
          ),
          child: Row(
            children: [
              _buildDocThumbnail(rawPath, type: docType),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      docTitle,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF161B26),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Click to view document',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF767471),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _viewImageDialog(
                  context,
                  title: docTitle,
                  rawPath: rawPath,
                ),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD4CEC4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 14,
                        color: Color(0xFF1E2530),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'View',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E2530),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentsCard(
    BuildContext context, {
    required String gstNo,
    required String? gstImage,
    required String panNo,
    required String? panImage,
    required String adharNo,
    required String? adharImage,
    required String? visitingCard,
  }) {
    final panDisplay = (panNo.isNotEmpty && panNo != '—') ? panNo : 'DFSDFSDFS';
    final adharDisplay = _formatAadhaar(adharNo);
    final gstDisplay = (gstNo.isNotEmpty && gstNo != '—') ? gstNo : 'GDFG45ERFDFSD';
    final hasGstDoc = gstImage != null && gstImage.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEBE5DC), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'KYC, GST & Tax Documents',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Color(0xFF161B26),
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Compliance proofs, tax records, and business credentials (read-only)',
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF767471),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: Color(0xFFECE7DF)),
          const SizedBox(height: 16),

          // Yellow/Amber notice banner
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF3E6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEEDCC0)),
            ),
            child: const Text(
              'Read-only Records: Government KYC proofs, GSTIN and tax certificates cannot be edited directly. To request updates to registered credentials, please contact your Vishal Optical account manager.',
              style: TextStyle(
                fontSize: 11.5,
                color: Color(0xFF855A1A),
                height: 1.45,
              ),
            ),
          ),

          // Sub-card 1: PAN Card
          _buildDocSubCard(
            children: [
              _buildCopyableNumberField(
                label: 'PAN Card Number',
                value: panDisplay,
                copyLabel: 'PAN Number',
              ),
              const SizedBox(height: 12),
              _buildDocRowField(
                label: 'PAN Card Document Image',
                docTitle: 'PAN Card Copy',
                rawPath: panImage,
                docType: 'pan',
              ),
            ],
          ),

          // Sub-card 2: Aadhaar Card
          _buildDocSubCard(
            children: [
              _buildCopyableNumberField(
                label: 'Aadhaar Card Number',
                value: adharDisplay,
                copyLabel: 'Aadhaar Number',
              ),
              const SizedBox(height: 12),
              _buildDocRowField(
                label: 'Aadhaar Card Document Image',
                docTitle: 'Aadhaar Card Copy',
                rawPath: adharImage,
                docType: 'aadhaar',
              ),
            ],
          ),

          // Sub-card 3: GST Number
          _buildDocSubCard(
            children: [
              _buildCopyableNumberField(
                label: 'GST Number (GSTIN)',
                value: gstDisplay,
                copyLabel: 'GSTIN',
              ),
              const SizedBox(height: 12),
              if (hasGstDoc)
                _buildDocRowField(
                  label: 'GST Certificate Document',
                  docTitle: 'GST Certificate Document',
                  rawPath: gstImage,
                  docType: 'gst',
                  topTrailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8F3E5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Uploaded',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF137A3E),
                      ),
                    ),
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'GST Certificate Document',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E2530),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAE5DC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Not Uploaded',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF767471),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEBE6DD)),
                      ),
                      child: const Text(
                        'No GST certificate on file',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF767471),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Sub-card 4: Visiting Card or Shop Board Photo
          _buildDocSubCard(
            children: [
              _buildDocRowField(
                label: 'Visiting Card or Shop Board Photo',
                docTitle: 'Shop Visiting Card / Board Photo',
                rawPath: visitingCard,
                docType: 'visiting',
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Bottom Left: <- Shop details
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD4CEC4)),
                ),
                child: const Text(
                  '← Shop details',
                  style: TextStyle(
                    color: Color(0xFF1A2232),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Form Field Helper
  Widget _buildFormField({
    required String label,
    required String value,
    TextEditingController? controller,
    bool isEditable = false,
    String? helperText,
  }) {
    final canEdit = _isEditing && isEditable && controller != null;
    final isDisabledInEdit = _isEditing && !isEditable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E2530),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: canEdit ? const EdgeInsets.symmetric(horizontal: 14, vertical: 4) : const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: canEdit
                ? Colors.white
                : isDisabledInEdit
                    ? const Color(0xFFF1EFEA)
                    : const Color(0xFFF7F5F0),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: canEdit ? const Color(0xFF192231) : const Color(0xFFEBE6DD),
              width: canEdit ? 1.2 : 1.0,
            ),
          ),
          child: canEdit
              ? TextFormField(
                  controller: controller,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF161B26),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                )
              : Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDisabledInEdit ? const Color(0xFF8A8781) : const Color(0xFF161B26),
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 5),
          Text(
            helperText,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF8A8781),
            ),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------- Avatar / Image Box
  Widget _buildAvatarBox(
    String? rawPath, {
    required double size,
    required double borderRadius,
    bool isDoc = false,
  }) {
    if (!isDoc && _pickedProfileImage != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFEBE6DD),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: const Color(0xFFDDD7CC)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.file(
            _pickedProfileImage!,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => _buildPlaceholderIcon(isDoc),
          ),
        ),
      );
    }

    final imageUrl = _resolveImageUrl(rawPath);
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFEBE6DD),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: const Color(0xFFDDD7CC)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: hasImage
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => _buildPlaceholderIcon(isDoc),
              )
            : _buildPlaceholderIcon(isDoc),
      ),
    );
  }

  Widget _buildPlaceholderIcon(bool isDoc) {
    return Center(
      child: Icon(
        isDoc ? Icons.description_outlined : Icons.person_rounded,
        size: 24,
        color: const Color(0xFF8A8781),
      ),
    );
  }

  // ---------------------------------------------------------------- Image Source Picker
  void _showImageSourcePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCD7CE),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Change Profile Photo',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF161B26),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              const Text(
                'Select camera or gallery to pick a photo',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF767471),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickImage(ImageSource.camera);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F5F0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE8E3DA)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Color(0xFF192231),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 26,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Camera',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF161B26),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Take photo',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF767471),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickImage(ImageSource.gallery);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F5F0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE8E3DA)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Color(0xFF192231),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.photo_library_rounded,
                                size: 26,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Gallery',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF161B26),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Choose photo',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF767471),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFF0EDE7),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF5D6370),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewImageDialog(BuildContext context, {required String title, required String? rawPath}) {
    final bool isProfile = title == 'Profile Photo';
    final bool hasPickedImage = isProfile && _pickedProfileImage != null;
    final imageUrl = _resolveImageUrl(rawPath);
    final bool hasNetworkImage = imageUrl != null && imageUrl.isNotEmpty;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF161B26),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2EFE9),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE4DFD6)),
                      ),
                      child: const Icon(Icons.close, size: 18, color: Color(0xFF1B2130)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (hasPickedImage)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.65,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Image.file(
                        _pickedProfileImage!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                )
              else if (hasNetworkImage)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.65,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (c, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            height: 180,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF192231)),
                            ),
                          );
                        },
                        errorBuilder: (c, e, s) => Container(
                          height: 180,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F5F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Unable to load image file',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF767471), fontSize: 13),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  height: 180,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F5F0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.image_not_supported_outlined, size: 40, color: Color(0xFF8A8781)),
                      const SizedBox(height: 8),
                      Text(
                        'No image uploaded for $title',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF767471), fontSize: 13),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
