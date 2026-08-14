import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../data/dummy_data.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _ageController;
  String _selectedGoal = 'Build Muscle & Lose Fat';
  String? _profileImagePath;
  final _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _weightController = TextEditingController();
    _heightController = TextEditingController();
    _ageController = TextEditingController();
    _loadProfile();
  }

  void _loadProfile() async {
    final profile = await _authService.getUserProfile();
    if (mounted && profile != null) {
      setState(() {
        _nameController.text = profile['name'] ?? '';
        _weightController.text = profile['weight']?.toString() ?? DummyData.currentUser.weight.toString();
        _heightController.text = profile['height']?.toString() ?? DummyData.currentUser.height.toString();
        _ageController.text = profile['age']?.toString() ?? '28';
        _selectedGoal = profile['goal'] ?? DummyData.currentUser.goal;
        _profileImagePath = profile['profileImagePath'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _profileImagePath = image.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to pick image from gallery.')),
      );
    }
  }

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    await _authService.updateUserProfile({
      'name': _nameController.text.trim(),
      'weight': double.tryParse(_weightController.text.trim()) ?? 0.0,
      'height': int.tryParse(_heightController.text.trim()) ?? 0,
      'age': int.tryParse(_ageController.text.trim()) ?? 28,
      'goal': _selectedGoal,
      if (_profileImagePath != null) 'profileImagePath': _profileImagePath,
    });
    
    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pop(true); // Return true to indicate change
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Edit Profile'),
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.surfaceHighlight,
                      backgroundImage: _profileImagePath != null
                          ? FileImage(File(_profileImagePath!))
                          : NetworkImage(DummyData.currentUser.avatarUrl) as ImageProvider,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.black, size: 20),
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            CustomTextField(
              hintText: 'Full Name',
              prefixIcon: Icons.person_outline,
              controller: _nameController,
              validator: (val) {
                if (val == null || val.trim().isEmpty) return 'Name is required';
                return null;
              },
            ),
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    hintText: 'Age',
                    prefixIcon: Icons.cake_outlined,
                    controller: _ageController,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (int.tryParse(val) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    hintText: 'Weight (kg)',
                    prefixIcon: Icons.monitor_weight_outlined,
                    controller: _weightController,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (double.tryParse(val) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            CustomTextField(
              hintText: 'Height (cm)',
              prefixIcon: Icons.height,
              controller: _heightController,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Required';
                if (int.tryParse(val) == null) return 'Invalid';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Goals Dropdown Placeholder
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceHighlight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedGoal,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  items: [
                    'Build Muscle & Lose Fat',
                    'Aggressive Weight Loss',
                    'Marathon Endurance Training',
                    'Yoga Flexibility & Core',
                    'General Maintenance & Health'
                  ].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedGoal = val);
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            CustomButton(
              text: 'Save Changes',
              onPressed: _saveProfile,
            ),
          ],
        ),
        ),
      ),
    );
  }
}
