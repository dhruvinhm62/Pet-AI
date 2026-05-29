import 'package:dog_ai_app/modules/auth/models/user_model.dart';
import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/app_name.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class EditUserDetailsScreen extends StatefulWidget {
  const EditUserDetailsScreen({super.key});

  @override
  State<EditUserDetailsScreen> createState() => _EditUserDetailsScreenState();
}

class _EditUserDetailsScreenState extends State<EditUserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _authRepository = Get.find<AuthRepository>();
  final _secureStorage = SecureStorage();

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserDetails() async {
    setState(() {
      _isInitialLoading = true;
    });

    try {
      final result = await _authRepository.getUser();
      result.fold(
        (failure) {
          Fluttertoast.showToast(msg: failure.message);
          Get.back();
          setState(() {
            _isInitialLoading = false;
          });
        },
        (user) {
          setState(() {
            _currentUser = user;
            _nameController.text = user.fullName;
            _emailController.text = user.email;
            _isInitialLoading = false;
          });
        },
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'Fehler beim Laden der Benutzerdaten');
      setState(() {
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Check if any changes were made
    if (_nameController.text.trim() == _currentUser?.fullName && _emailController.text.trim() == _currentUser?.email) {
      Fluttertoast.showToast(msg: 'Keine Änderungen vorgenommen');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    LoadingDialog.show();

    try {
      final result = await _authRepository.updateUser(_nameController.text.trim(), _emailController.text.trim());

      LoadingDialog.dismiss(Get.context!);

      result.fold(
        (failure) {
          setState(() {
            _isLoading = false;
          });
          Fluttertoast.showToast(msg: failure.message);
        },
        (success) async {
          // Update the user data in secure storage
          if (_currentUser != null) {
            final updatedUser = UserModel(
              userId: _currentUser!.userId,
              fullName: _nameController.text.trim(),
              email: _emailController.text.trim(),
              createdAt: _currentUser!.createdAt,
              updatedAt: DateTime.now().toIso8601String(),
            );
            await _secureStorage.writeUser(updatedUser);
          }

          setState(() {
            _isLoading = false;
          });
          Fluttertoast.showToast(msg: 'Profil erfolgreich aktualisiert');
          Get.back();
        },
      );
    } catch (e) {
      LoadingDialog.dismiss(Get.context!);
      setState(() {
        _isLoading = false;
      });
      Fluttertoast.showToast(msg: 'Ein Fehler ist aufgetreten. Bitte versuchen Sie es erneut.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Benutzerdaten bearbeiten',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          centerTitle: true,
        ),
        body: const Center(child: CupertinoActivityIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Benutzerdaten bearbeiten',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with logo and app name
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset(AppAssets.blackdogsvg, width: 61, fit: BoxFit.contain),
                    const SizedBox(width: 6),
                    const PetAppName(),
                  ],
                ),
                const SizedBox(height: 30),

                // Title
                Text(
                  'Profil bearbeiten',
                  style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bearbeiten Sie Ihre persönlichen Informationen',
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
                ),

                // Name Field
                // Text(
                //   'Vollständiger Name',
                //   style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                // ),
                // const SizedBox(height: 8),
                // TextFormField(
                //   controller: _nameController,
                //   onTapOutside: (event) => FocusScope.of(context).unfocus(),
                //   cursorColor: AppColors.black,
                //   decoration: InputDecoration(
                //     hintText: 'Ihr vollständiger Name',
                //     hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(12),
                //       borderSide: BorderSide(color: Colors.grey[300]!),
                //     ),
                //     enabledBorder: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(12),
                //       borderSide: BorderSide(color: Colors.grey[300]!),
                //     ),
                //     focusedBorder: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(12),
                //       borderSide: BorderSide(color: AppColors.black),
                //     ),
                //     contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                //   ),
                //   style: GoogleFonts.inter(fontSize: 16),
                //   validator: (value) {
                //     if (value == null || value.trim().isEmpty) {
                //       return 'Bitte geben Sie Ihren vollständigen Namen ein';
                //     }
                //     if (value.trim().length < 2) {
                //       return 'Der Name muss mindestens 2 Zeichen lang sein';
                //     }
                //     return null;
                //   },
                // ),
                const SizedBox(height: 24),

                // Email Field
                Text(
                  'E-Mail-Adresse',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  onTapOutside: (event) => FocusScope.of(context).unfocus(),
                  cursorColor: AppColors.black,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'ihre.email@beispiel.com',
                    hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.black),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  style: GoogleFonts.inter(fontSize: 16),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bitte geben Sie Ihre E-Mail-Adresse ein';
                    }
                    if (!GetUtils.isEmail(value.trim())) {
                      return 'Bitte geben Sie eine gültige E-Mail-Adresse ein';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),

                // Info Text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Nach der Aktualisierung müssen Sie sich möglicherweise erneut anmelden.',
                          style: GoogleFonts.inter(fontSize: 14, color: Colors.blue[800], fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          margin: const EdgeInsets.only(bottom: 14),
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text('Änderungen speichern', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}
