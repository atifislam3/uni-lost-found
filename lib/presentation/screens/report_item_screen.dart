import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/item_model.dart';
import '../providers/item_provider.dart';

class ReportItemScreen extends ConsumerStatefulWidget {
  const ReportItemScreen({super.key});

  @override
  ConsumerState<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends ConsumerState<ReportItemScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  
  ItemStatus _selectedStatus = ItemStatus.lost;
  File? _selectedImage;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Slightly compress to save Storage space
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitForm() async {
    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Trigger validation on all CustomTextfields
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final viewModel = ref.read(itemViewModelProvider.notifier);
      
      // Upload to Firebase and RTDB via Riverpod ViewModel
      await viewModel.reportItem(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        status: _selectedStatus,
        contactNumber: _contactController.text.trim(),
        reportedBy: 'guest_user', // This would dynamically be User UID if we enforce auth for users
        image: _selectedImage,
      );

      if (!mounted) return;

      // Show Success Message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Submitted! Admin will review.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Wait exactly 2 seconds as requested
      await Future.delayed(const Duration(seconds: 2));
      
      if (!mounted) return;
      
      // Clear form
      _formKey.currentState!.reset();
      _titleController.clear();
      _locationController.clear();
      _descriptionController.clear();
      _contactController.clear();
      setState(() {
        _selectedImage = null;
      });

      // Navigate back
      Navigator.of(context).pop();

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(), // Dismiss keyboard on outside tap
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Report Item'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // STATUS DROPDOWN
                Text(
                  'Item Status',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SizedBox(height: 8.h),
                DropdownButtonFormField<ItemStatus>(
                  value: _selectedStatus,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: ItemStatus.lost,
                      child: Text('Lost'),
                    ),
                    DropdownMenuItem(
                      value: ItemStatus.found,
                      child: Text('Found'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    }
                  },
                ),
                SizedBox(height: 20.h),

                // TITLE
                CustomTextfield(
                  label: 'Title',
                  hint: 'E.g., Blue iPhone 13 Case',
                  controller: _titleController,
                  icon: Icons.title,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    if (value.length > 100) {
                      return 'Must be under 100 characters';
                    }
                    return null;
                  },
                ),

                // LOCATION
                CustomTextfield(
                  label: 'Location',
                  hint: 'E.g., Library 2nd Floor',
                  controller: _locationController,
                  icon: Icons.location_on,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Location is required';
                    }
                    return null;
                  },
                ),

                // DESCRIPTION
                CustomTextfield(
                  label: 'Description',
                  hint: 'Provide more details about the item...',
                  controller: _descriptionController,
                  icon: Icons.description,
                  maxLines: 4,
                  validator: (value) {
                    if (value != null && value.length > 500) {
                      return 'Description must be under 500 characters';
                    }
                    return null;
                  },
                ),

                // CONTACT NUMBER
                CustomTextfield(
                  label: 'Contact Number',
                  hint: 'E.g., 03001234567',
                  controller: _contactController,
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Contact number is required';
                    }
                    // Regex: exactly 10 to 15 numeric digits
                    final regex = RegExp(r'^[0-9]{10,15}$');
                    if (!regex.hasMatch(value.trim())) {
                      return 'Enter 10-15 digits only, no + or spaces';
                    }
                    return null;
                  },
                ),
                
                SizedBox(height: 10.h),

                // IMAGE PICKER
                Text(
                  'Item Image (Optional)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                SizedBox(height: 8.h),
                
                _selectedImage != null
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.r),
                            child: Image.file(
                              _selectedImage!,
                              width: double.infinity,
                              height: 200.h,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedImage = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : InkWell(
                        onTap: _showImageSourceActionSheet,
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          width: double.infinity,
                          height: 150.h,
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: Theme.of(context).dividerColor,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 40.w, color: Colors.grey),
                              SizedBox(height: 12.h),
                              Text(
                                'Tap to add an image',
                                style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                              ),
                            ],
                          ),
                        ),
                      ),
                
                SizedBox(height: 32.h),

                // SUBMIT BUTTON
                CustomButton(
                  text: 'Submit Report',
                  isLoading: _isLoading,
                  onPressed: _submitForm,
                ),
                
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
