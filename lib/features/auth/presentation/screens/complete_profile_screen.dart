import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'package:prop_crm/core/constants/app_colors.dart';
import 'package:prop_crm/core/constants/app_strings.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/constants/route_names.dart';
import 'package:prop_crm/core/utilities/extensions.dart';
import 'package:prop_crm/core/utilities/formatters.dart';
import 'package:prop_crm/core/utilities/validators.dart';
import 'package:prop_crm/core/widgets/app_button.dart';
import 'package:prop_crm/core/widgets/app_network_image.dart';
import 'package:prop_crm/core/widgets/app_text_field.dart';
import 'package:prop_crm/core/widgets/custom_app_bar.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();

  String? _selectedGender;
  DateTime? _selectedDateOfBirth;
  String? _selectedAvatarUrl;
  File? _imageFile;
  String? _webImagePath;
  bool _isLoading = false;

  final Set<String> _selectedPreferences = {'Hair Styling', 'Spa & Massage'};

  final List<String> _genderOptions = [
    'female',
    'male',
    'non-binary',
    'Other',
    'Prefer not to say',
  ];

  final List<String> _servicePreferences = [
    'Hair Styling',
    'Facial & Skin Care',
    'Manicure & Pedicure',
    'Spa & Massage',
    'Bridal & Grooming',
  ];

  static const List<String> _presetAvatars = [
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=300&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=300&q=80',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final user = auth.currentUser;
      final phone = (user?.phone.isNotEmpty == true)
          ? user!.phone
          : (auth.currentPhone ?? '');
      final email = (user?.email.isNotEmpty == true)
          ? user!.email
          : (auth.currentEmail ?? '');
      final name = user?.name ?? '';

      if (_nameController.text.isEmpty && name.isNotEmpty) {
        _nameController.text = name;
      }
      if (_phoneController.text.isEmpty && phone.isNotEmpty) {
        _phoneController.text = phone;
      }
      if (_emailController.text.isEmpty && email.isNotEmpty) {
        _emailController.text = email;
      }
      if (_selectedGender == null &&
          user?.gender != null &&
          user!.gender!.isNotEmpty) {
        final match = _genderOptions.firstWhere(
          (g) => g.toLowerCase() == user.gender!.toLowerCase(),
          orElse: () => _genderOptions.first,
        );
        setState(() {
          _selectedGender = match;
        });
      }
      if (_selectedDateOfBirth == null &&
          user?.dateOfBirth != null &&
          user!.dateOfBirth!.isNotEmpty) {
        final parsed = AppFormatters.parseDob(user.dateOfBirth);
        if (parsed != null) {
          setState(() {
            _selectedDateOfBirth = parsed;
            _dobController.text = AppFormatters.formatIndianDate(parsed);
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final initialDate = _selectedDateOfBirth ?? DateTime(2000, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(data: Theme.of(context), child: child!);
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateOfBirth = picked;
        _dobController.text = AppFormatters.formatIndianDate(picked);
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.of(context).pop();
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (picked != null) {
        setState(() {
          _selectedAvatarUrl = null;
          if (kIsWeb) {
            _webImagePath = picked.path;
            _imageFile = null;
          } else {
            _imageFile = File(picked.path);
            _webImagePath = null;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Could not pick image: $e');
      }
    }
  }

  void _selectPresetAvatar(String url) {
    Navigator.of(context).pop();
    setState(() {
      _selectedAvatarUrl = url;
      _imageFile = null;
      _webImagePath = null;
    });
  }

  void _removePhoto() {
    Navigator.of(context).pop();
    setState(() {
      _selectedAvatarUrl = null;
      _imageFile = null;
      _webImagePath = null;
    });
  }

  void _showPhotoOptionsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final hasPhoto =
            _imageFile != null ||
            _webImagePath != null ||
            _selectedAvatarUrl != null;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.appColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Profile Photo',
                  style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose how you want to add your profile picture (Optional)',
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.appColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.photo_camera_rounded,
                      color: context.appColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text('Take Photo', style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary)),
                  subtitle: Text(
                    'Capture with device camera',
                    style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                  ),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.appColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.photo_library_rounded,
                      color: context.appColors.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Choose from Gallery',
                    style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary),
                  ),
                  subtitle: Text(
                    'Select from photo library',
                    style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                  ),
                  contentPadding: EdgeInsets.zero,
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                const SizedBox(height: 8),
                Text(
                  'Or Choose an Avatar',
                  style: AppTypography.labelLarge.copyWith(
                    color: context.appColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _presetAvatars.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final url = _presetAvatars[index];
                      final isSelected = _selectedAvatarUrl == url;
                      return GestureDetector(
                        onTap: () => _selectPresetAvatar(url),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? context.appColors.primary
                                  : context.appColors.border,
                              width: isSelected ? 3 : 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: AppNetworkImage(
                              imageUrl: url,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (hasPhoto) ...[
                  const Divider(height: 24),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Remove Current Photo',
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    contentPadding: EdgeInsets.zero,
                    onTap: _removePhoto,
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarPreview() {
    Widget imageContent;

    if (_imageFile != null && !kIsWeb) {
      imageContent = Image.file(
        _imageFile!,
        width: 104,
        height: 104,
        fit: BoxFit.cover,
      );
    } else if (_webImagePath != null) {
      imageContent = AppNetworkImage(
        imageUrl: _webImagePath!,
        width: 104,
        height: 104,
        fit: BoxFit.cover,
      );
    } else if (_selectedAvatarUrl != null) {
      imageContent = AppNetworkImage(
        imageUrl: _selectedAvatarUrl!,
        width: 104,
        height: 104,
        fit: BoxFit.cover,
      );
    } else {
      final nameText = _nameController.text.trim();
      imageContent = Center(
        child: Text(
          nameText.isNotEmpty ? nameText.initials : 'LX',
          style: AppTypography.displayMedium.copyWith(
            color: context.appColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final hasPhoto =
        _imageFile != null ||
        _webImagePath != null ||
        _selectedAvatarUrl != null;

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.primaryLight,
                  border: Border.all(
                    color: context.appColors.primary.withValues(alpha: 0.3),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.appColors.shadow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(child: imageContent),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _showPhotoOptionsSheet,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.appColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.appColors.surface, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: context.appColors.primary.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _showPhotoOptionsSheet,
            child: Text(
              hasPhoto ? 'Change Photo (Optional)' : 'Add Photo (Optional)',
              style: AppTypography.labelLarge.copyWith(
                color: context.appColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCompleteProfile() async {
    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();
    if (_isLoading || authProvider.isLoading) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDateOfBirth == null) {
      context.showErrorSnackBar(
        'Please select your date of birth to continue.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });
    final dobFormatted = _selectedDateOfBirth != null
        ? AppFormatters.formatBackendDate(_selectedDateOfBirth!)
        : null;

    String? photo = _selectedAvatarUrl ?? _webImagePath;
    if (_imageFile != null && !kIsWeb) {
      final uploadedUrl = await authProvider.uploadProfilePhoto(_imageFile!);
      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        photo = uploadedUrl;
      }
    }

    final success = await authProvider.completeProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().isNotEmpty
          ? _phoneController.text.trim()
          : null,
      email: _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : null,
      gender: _selectedGender,
      dateOfBirth: dobFormatted,
      profileImage: photo,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (success) {
      context.showSuccessSnackBar('Profile completed successfully!');
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.mainNav, (route) => false);
    } else {
      context.showErrorSnackBar(
        authProvider.errorMessage ?? 'Failed to update profile',
      );
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: CustomAppBar(
        title: 'Profile Setup',
        showBackButton: false,
        showBottomBorder: false,
        actions: [
          IconButton(
            icon: Icon(
              Icons.logout_rounded,
              color: context.appColors.textSecondary,
            ),
            tooltip: 'Sign Out',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.completeProfileTitle,
                  style: AppTypography.displayMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.completeProfileSubtitle,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),

                // 1. Profile Photo
                _buildAvatarPreview(),
                const SizedBox(height: 28),

                // 2. Full Name Field (Required)
                AppTextField(
                  controller: _nameController,
                  label: 'Full Name *',
                  hint: 'Enter your full name',
                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    color: context.appColors.textTertiary,
                    size: 20,
                  ),
                  validator: AppValidators.validateName,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),

                // 3. Mobile Number (Profile Field)
                AppTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: AppStrings.phoneHint,
                  prefixText: '+91',
                  prefixIcon: Icon(
                    Icons.phone_iphone_rounded,
                    color: context.appColors.textTertiary,
                    size: 20,
                  ),
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (val) {
                    if (val != null && val.trim().isNotEmpty) {
                      return AppValidators.validatePhone(val);
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),

                // 4. Gender Selection
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gender (Optional)',
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      key: ValueKey(_selectedGender),
                      initialValue: _selectedGender,
                      decoration: InputDecoration(
                        hintText: 'Select gender',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          color: context.appColors.textTertiary,
                        ),
                        prefixIcon: Icon(
                          Icons.wc_rounded,
                          color: context.appColors.textTertiary,
                          size: 20,
                        ),
                        suffixIcon: _selectedGender != null
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear_rounded,
                                  size: 18,
                                  color: context.appColors.textTertiary,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedGender = null;
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: context.appColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: context.appColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: context.appColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: context.appColors.primary,
                            width: 1.8,
                          ),
                        ),
                      ),
                      dropdownColor: context.appColors.surface,
                      items: _genderOptions.map((gender) {
                        return DropdownMenuItem<String>(
                          value: gender,
                          child: Text(
                            gender,
                            style: AppTypography.bodyLarge.copyWith(
                              color: context.appColors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedGender = val;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 5. Date of Birth Field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date of Birth *',
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _selectDateOfBirth,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.appColors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.cake_outlined,
                              color: context.appColors.textTertiary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedDateOfBirth != null
                                    ? DateFormat(
                                        'dd/MM/yyyy',
                                      ).format(_selectedDateOfBirth!)
                                    : 'Select date of birth',
                                style: AppTypography.bodyLarge.copyWith(
                                  color: _selectedDateOfBirth != null
                                      ? context.appColors.textPrimary
                                      : context.appColors.textTertiary,
                                ),
                              ),
                            ),
                            if (_selectedDateOfBirth != null)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedDateOfBirth = null;
                                    _dobController.clear();
                                  });
                                },
                                child: Icon(
                                  Icons.clear_rounded,
                                  size: 18,
                                  color: context.appColors.textTertiary,
                                ),
                              )
                            else
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 18,
                                color: context.appColors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 6. Preferred Salon Services (Optional enhancement)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preferred Salon Services (Optional)',
                      style: AppTypography.titleSmall.copyWith(
                        color: context.appColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select services you are interested in for customized recommendations',
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _servicePreferences.map((pref) {
                        final isSelected = _selectedPreferences.contains(pref);
                        return FilterChip(
                          label: Text(pref),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedPreferences.add(pref);
                              } else {
                                _selectedPreferences.remove(pref);
                              }
                            });
                          },
                          selectedColor: context.appColors.primaryLight,
                          backgroundColor: context.appColors.surface,
                          checkmarkColor: context.appColors.primary,
                          labelStyle: AppTypography.bodySmall.copyWith(
                            color: isSelected
                                ? context.appColors.primary
                                : context.appColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected
                                  ? context.appColors.primary
                                  : context.appColors.border,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // Save & Continue Button
                AppButton(
                  text: 'Save & Continue',
                  isLoading: _isLoading,
                  onPressed: _handleCompleteProfile,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
