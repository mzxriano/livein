import 'package:flutter/material.dart';

class EditPropertyScreen extends StatefulWidget {
  const EditPropertyScreen(
      {super.key, required Map<String, Object> propertyData});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final TextEditingController _titleController =
      TextEditingController(text: 'Modern Studio Apartment');
  final TextEditingController _addressController = TextEditingController(
    text: '123 University Ave, Downtown',
  );
  final TextEditingController _mapSearchController =
      TextEditingController(text: '123 University Ave, Downtown');
  final TextEditingController _rentController =
      TextEditingController(text: '8200');
  final TextEditingController _depositController =
      TextEditingController(text: '8200');

  String _selectedPropertyType = 'Studio';
  String _availabilityStatus = 'Available Now';

  bool _wifi = true;
  bool _ac = true;
  bool _bed = false;
  bool _kitchen = false;
  bool _parking = true;

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    _mapSearchController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const borderColor = Color(0xFFE5E7EB);
    const primaryBlue = Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textDark),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text(
          'Edit Property',
          style: TextStyle(
            color: textDark,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
          children: [
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Basic Information'),
                  const SizedBox(height: 14),
                  _label('Property Title'),
                  const SizedBox(height: 8),
                  _textField(
                    controller: _titleController,
                    hint: 'e.g., Cozy Studio near Campus',
                  ),
                  const SizedBox(height: 14),
                  _label('Property Type'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _propertyTypeButton(
                          label: 'Dorm',
                          selected: _selectedPropertyType == 'Dorm',
                          onTap: () {
                            setState(() {
                              _selectedPropertyType = 'Dorm';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _propertyTypeButton(
                          label: 'Apartment',
                          selected: _selectedPropertyType == 'Apartment',
                          onTap: () {
                            setState(() {
                              _selectedPropertyType = 'Apartment';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _propertyTypeButton(
                          label: 'Studio',
                          selected: _selectedPropertyType == 'Studio',
                          onTap: () {
                            setState(() {
                              _selectedPropertyType = 'Studio';
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _label('Full Address'),
                  const SizedBox(height: 8),
                  _textField(
                    controller: _addressController,
                    hint: 'Enter complete address with street, city',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  _label('Map Location'),
                  const SizedBox(height: 8),
                  _searchField(
                    controller: _mapSearchController,
                    hint: 'Search address on map...',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 170,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDEAF8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_pin,
                          color: Color(0xFFEF4444),
                          size: 46,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Update property location here',
                          style: TextStyle(
                            fontSize: 15,
                            color: textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Property Photos'),
                  const SizedBox(height: 14),
                  _label('Current Photos'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _photoThumb(),
                      const SizedBox(width: 10),
                      _photoThumb(),
                      const SizedBox(width: 10),
                      _photoThumb(addNew: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _plainLabel('Replace / Add New Photos'),
                  const SizedBox(height: 8),
                  _uploadBox(
                    subtitle: 'Tap to replace or upload new photos',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Amenities'),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _amenityTile(
                          icon: Icons.wifi,
                          label: 'WiFi',
                          value: _wifi,
                          onChanged: (value) {
                            setState(() {
                              _wifi = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _amenityTile(
                          icon: Icons.ac_unit,
                          label: 'AC',
                          value: _ac,
                          onChanged: (value) {
                            setState(() {
                              _ac = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _amenityTile(
                          icon: Icons.bed,
                          label: 'Bed',
                          value: _bed,
                          onChanged: (value) {
                            setState(() {
                              _bed = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _amenityTile(
                          icon: Icons.kitchen,
                          label: 'Kitchen',
                          value: _kitchen,
                          onChanged: (value) {
                            setState(() {
                              _kitchen = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _amenityTile(
                    icon: Icons.local_parking,
                    label: 'Parking',
                    value: _parking,
                    onChanged: (value) {
                      setState(() {
                        _parking = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Pricing & Availability'),
                  const SizedBox(height: 14),
                  _label('Monthly Rent'),
                  const SizedBox(height: 8),
                  _moneyField(controller: _rentController),
                  const SizedBox(height: 14),
                  _label('Deposit'),
                  const SizedBox(height: 8),
                  _moneyField(controller: _depositController),
                  const SizedBox(height: 14),
                  _label('Availability Status'),
                  const SizedBox(height: 8),
                  Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _availabilityStatus,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        style: const TextStyle(
                          fontSize: 15,
                          color: textDark,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Available Now',
                            child: Text('Available Now'),
                          ),
                          DropdownMenuItem(
                            value: 'Paused',
                            child: Text('Paused'),
                          ),
                          DropdownMenuItem(
                            value: 'Occupied',
                            child: Text('Occupied'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _availabilityStatus = value;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Review changes before saving updates',
                style: TextStyle(
                  fontSize: 12.5,
                  color: textMuted,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE5E7EB),
                        foregroundColor: textDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Property updated UI only'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Color(0xFF2F3847),
      ),
    );
  }

  Widget _label(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF4B5563),
        ),
        children: const [
          TextSpan(
            text: '  *',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _plainLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF4B5563),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
        fontSize: 15,
        color: Color(0xFF2F3847),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 15,
          color: Color(0xFF9CA3AF),
          height: 1.3,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFF3B82F6),
            width: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _searchField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 15,
          color: Color(0xFF9CA3AF),
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: Color(0xFF9CA3AF),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFF3B82F6),
            width: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _propertyTypeButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF60A5FA) : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18,
              color:
                  selected ? const Color(0xFF3B82F6) : const Color(0xFF9CA3AF),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF2F3847),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadBox({required String subtitle}) {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFFD1D5DB),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.cloud_upload_outlined,
            color: Color(0xFF9CA3AF),
            size: 34,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap to upload',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoThumb({bool addNew = false}) {
    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        color: addNew ? const Color(0xFFEFF6FF) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: addNew ? const Color(0xFFBFDBFE) : const Color(0xFFE5E7EB),
        ),
      ),
      child: Icon(
        addNew ? Icons.add_a_photo_outlined : Icons.image_outlined,
        color: addNew ? const Color(0xFF2563EB) : const Color(0xFF9CA3AF),
        size: 28,
      ),
    );
  }

  Widget _moneyField({required TextEditingController controller}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(
        fontSize: 15,
        color: Color(0xFF2F3847),
      ),
      decoration: InputDecoration(
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 8),
          child: Center(
            widthFactor: 1,
            child: Text(
              '₱',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFF3B82F6),
            width: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _amenityTile({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD1D5DB)),
        ),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: (newValue) => onChanged(newValue ?? false),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(3),
              ),
              activeColor: const Color(0xFF3B82F6),
            ),
            Icon(
              icon,
              size: 20,
              color: const Color(0xFF6B7280),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF374151),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
