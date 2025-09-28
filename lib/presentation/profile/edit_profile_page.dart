import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';
import 'dart:convert';
import '../../app/routes/app_routes.dart';
import '../../data/models/user_model.dart';
import '../../data/models/role_enum.dart';
import '../auth/auth_cubit.dart';
import '../common/widgets/modals/modal_service.dart';
import '../common/widgets/safe_avatar.dart';
import 'edit_profile_cubit.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  File? _selectedImage;
  String? _currentAvatarBase64;
  String? _selectedImageBase64;
  late EditProfileCubit _editProfileCubit;

  @override
  void initState() {
    super.initState();
    _editProfileCubit = EditProfileCubit();
    
    // Initialize with current user data
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      _nameController.text = authState.user.name;
      _currentAvatarBase64 = authState.user.avatar;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _editProfileCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _editProfileCubit,
      child: BlocConsumer<EditProfileCubit, EditProfileState>(
        listener: (context, state) {
          if (state is EditProfileSuccess) {
            // Update the auth state with new user data
            context.read<AuthCubit>().emit(AuthAuthenticated(
              user: state.updatedUser,
              accessToken: (context.read<AuthCubit>().state as AuthAuthenticated).accessToken,
            ));
            
            ModalService.showSuccess(
              title: 'Profile Updated!',
              message: 'Your profile has been updated successfully.',
              onConfirm: () {
                Get.back();
              },
            );
          } else if (state is EditProfileError) {
            ModalService.showError(
              title: 'Update Failed',
              message: state.message,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is EditProfileLoading;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Edit Profile'),
              centerTitle: true,
              actions: [
                TextButton(
                  onPressed: isLoading ? null : _saveProfile,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: isLoading ? Colors.grey : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    
                    // Avatar Section
                    _buildAvatarSection(),
                    
                    const SizedBox(height: 40),
                    
                    // Name Field
                    _buildNameField(),
                    
                    const SizedBox(height: 40),
                    
                    // Save Button
                    _buildSaveButton(isLoading),
                    
                    const SizedBox(height: 20),
                    
                    // Cancel Button
                    _buildCancelButton(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Column(
      children: [
        // Current Avatar
        GestureDetector(
          onTap: _pickImage,
          child: Stack(
            children: [
              _selectedImage != null
                  ? CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: FileImage(_selectedImage!),
                    )
                  : SafeAvatar(
                      avatarBase64: _currentAvatarBase64,
                      radius: 60,
                      fallbackText: _nameController.text.isNotEmpty ? _nameController.text : 'User',
                      backgroundColor: Colors.grey[300]!,
                      textColor: Colors.grey[600]!,
                    ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        Text(
          'Tap to change profile picture',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        
        const SizedBox(height: 4),
        
        Text(
          'Image will be cropped to a perfect circle',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[500],
            fontStyle: FontStyle.italic,
          ),
        ),
        
        if (_selectedImage != null) ...[
          const SizedBox(height: 8),
          Text(
            'New image selected',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Full Name',
        prefixIcon: Icon(Icons.person),
        border: OutlineInputBorder(),
        hintText: 'Enter your full name',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your name';
        }
        if (value.length < 2) {
          return 'Name must be at least 2 characters';
        }
        return null;
      },
    );
  }

  Widget _buildSaveButton(bool isLoading) {
    return ElevatedButton(
      onPressed: isLoading ? null : _saveProfile,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Text(
              'Update Profile',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }

  Widget _buildCancelButton() {
    return TextButton(
      onPressed: () => Get.back(),
      child: const Text(
        'Cancel',
        style: TextStyle(fontSize: 16),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image != null) {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        try {
          // Crop the image to a circle
          final croppedFile = await ImageCropper().cropImage(
            sourcePath: image.path,
            aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
            uiSettings: [
              AndroidUiSettings(
                toolbarTitle: 'Crop Profile Picture',
                toolbarColor: Colors.blue,
                toolbarWidgetColor: Colors.white,
                initAspectRatio: CropAspectRatioPreset.square,
                lockAspectRatio: true,
                backgroundColor: Colors.black,
                activeControlsWidgetColor: Colors.blue,
                cropFrameColor: Colors.white,
                cropGridColor: Colors.white.withOpacity(0.3),
                hideBottomControls: false,
                statusBarColor: Colors.blue,
              ),
              IOSUiSettings(
                title: 'Crop Profile Picture',
                aspectRatioLockEnabled: true,
                resetAspectRatioEnabled: false,
                aspectRatioPickerButtonHidden: true,
                rotateButtonsHidden: false,
                rotateClockwiseButtonHidden: false,
                doneButtonTitle: 'Done',
                cancelButtonTitle: 'Cancel',
                minimumAspectRatio: 1.0,
              ),
            ],
            compressFormat: ImageCompressFormat.png,
            compressQuality: 90,
          );

          // Close loading dialog
          if (mounted) Navigator.of(context).pop();

          if (croppedFile != null) {
            // Convert cropped image to base64
            final base64String = await _convertImageToBase64(File(croppedFile.path));
            
            setState(() {
              _selectedImage = File(croppedFile.path);
              _selectedImageBase64 = base64String;
            });
          }
        } catch (cropError) {
          // Close loading dialog
          if (mounted) Navigator.of(context).pop();
          
          ModalService.showError(
            title: 'Cropping Failed',
            message: 'Failed to crop the image. Please try again.',
          );
        }
      }
    } catch (e) {
      ModalService.showError(
        title: 'Image Selection Failed',
        message: 'Failed to select image. Please try again.',
      );
    }
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      _editProfileCubit.updateProfile(
        name: _nameController.text.trim(),
        avatarBase64: _selectedImageBase64,
      );
    }
  }


  // Helper method to convert image file to base64
  Future<String> _convertImageToBase64(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return base64Encode(bytes);
  }
}
