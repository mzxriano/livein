import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/local_profile_service.dart';

// =============================================
// MAIN EDIT PROFILE SCREEN
// =============================================
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers para sa form fields
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  String _selectedGender = 'Lalaki';
  DateTime? _selectedBirthdate;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  String _avatarUrl = '';
  bool _isVerified = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // Load profile mula sa database
  Future<void> _loadProfile() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final data = await LocalProfileService.fetchProfile();

      if (mounted) {
        setState(() {
          _fullNameController.text = data['name'] ?? data['full_name'] ?? '';
          _emailController.text = data['email'] ?? '';
          _phoneController.text = data['phone'] ?? '';
          _addressController.text = data['address'] ?? '';
          _bioController.text = data['bio'] ?? '';
          _selectedGender = data['gender'] ?? 'Lalaki';
          _avatarUrl = data['avatar_url'] ?? '';
          _isVerified = data['is_verified'] ?? false;

          if (data['birthdate'] != null) {
            _selectedBirthdate = DateTime.tryParse(data['birthdate']);
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Hindi ma-load: ${e.toString()}";
          _isLoading = false;
        });
      }
    }
  }

  // Date picker para sa kaarawan
  Future<void> _selectBirthdate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthdate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const Color(0xFF425E7A),
            colorScheme: ColorScheme.fromSwatch().copyWith(
              primary: const Color(0xFF425E7A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedBirthdate) {
      setState(() {
        _selectedBirthdate = picked;
      });
    }
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null) return;

      setState(() {
        _avatarUrl = picked.path;
      });
    } catch (e) {
      _showErrorSnackBar('Hindi ma-load ang larawan');
    }
  }

  ImageProvider? _avatarProvider() {
    if (_avatarUrl.isEmpty) return null;
    if (_avatarUrl.startsWith('http')) {
      return NetworkImage(_avatarUrl);
    }
    return FileImage(File(_avatarUrl));
  }

  // Save logic sa Firestore
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final data = {
        'name': _fullNameController.text
            .trim(), // 'name' ang ginamit natin sa profile screen
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'bio': _bioController.text.trim(),
        'gender': _selectedGender,
        'birthdate': _selectedBirthdate?.toIso8601String(),
        'avatar_url': _avatarUrl,
        'is_verified': _isVerified,
      };

      final success = await LocalProfileService.saveProfile(data);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Na-save na ang iyong mga pagbabago!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(
            context, true); // I-notify ang previous screen na nag-update
      } else {
        _showErrorSnackBar('Bigo sa pag-save. Pakisubukan muli.');
      }
    } catch (e) {
      if (mounted) _showErrorSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error: $message'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF425E7A);
    const bgColor = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('I-edit ang Profile',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('I-save',
                    style: TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Profile Avatar Section
                        Center(
                          child: Stack(
                            children: [
                              GestureDetector(
                                onTap: _pickAvatar,
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Colors.grey[200],
                                  backgroundImage: _avatarProvider(),
                                  child: _avatarUrl.isEmpty
                                      ? const Icon(Icons.person,
                                          size: 50, color: Colors.grey)
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                      color: primaryBlue,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.camera_alt,
                                      color: Colors.white, size: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Input Fields Container
                        _buildSectionContainer([
                          _buildTextField(_fullNameController, 'Buong Pangalan',
                              Icons.person_outline),
                          const SizedBox(height: 15),
                          _buildTextField(_emailController, 'Email Address',
                              Icons.email_outlined,
                              enabled: true,
                              keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 15),
                          _buildTextField(_phoneController,
                              'Numero ng Telepono', Icons.phone_outlined,
                              keyboardType: TextInputType.phone),
                          const SizedBox(height: 15),
                          _buildGenderSelector(primaryBlue),
                          const SizedBox(height: 15),
                          _buildBirthdateField(),
                          const SizedBox(height: 15),
                          _buildTextField(_addressController, 'Address',
                              Icons.location_on_outlined,
                              maxLines: 2),
                          const SizedBox(height: 15),
                          _buildTextField(
                              _bioController, 'Bio', Icons.info_outline,
                              maxLines: 3, hint: 'Ikwento ang iyong sarili...'),
                        ]),

                        const SizedBox(height: 30),
                        TextButton(
                          onPressed: () {
                            // TODO: Add delete logic here if needed
                          },
                          child: const Text('Burahin ang Account',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildSectionContainer(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Column(children: children),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool enabled = true,
      TextInputType keyboardType = TextInputType.text,
      int maxLines = 1,
      String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black54)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: Colors.black45),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!)),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector(Color primary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kasarian',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Row(
          children: [
            _genderBtn('Lalaki', _selectedGender == 'Lalaki', primary),
            const SizedBox(width: 10),
            _genderBtn('Babae', _selectedGender == 'Babae', primary),
          ],
        ),
      ],
    );
  }

  Widget _genderBtn(String label, bool isSelected, Color primary) {
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGender = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? primary : Colors.grey[300]!),
          ),
          child: Center(
            child: Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildBirthdateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kaarawan',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.black54)),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectBirthdate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 20, color: Colors.black45),
                const SizedBox(width: 10),
                Text(_selectedBirthdate == null
                    ? 'Pumili ng Petsa'
                    : "${_selectedBirthdate!.day}/${_selectedBirthdate!.month}/${_selectedBirthdate!.year}"),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
