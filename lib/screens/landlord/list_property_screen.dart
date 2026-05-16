import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/local_listing_service.dart';

// =============================================
// MODEL CLASS
// =============================================
class PropertyData {
  final String title;
  final String propertyType;
  final String address;
  final double latitude;
  final double longitude;
  final String mapLocation;
  final double monthlyRent;
  final double deposit;
  final int bedrooms;
  final String availabilityStatus;
  final List<String> amenities;
  final List<File> roomPhotos;
  final List<File> crPhotos;
  final List<File> exteriorPhotos;
  final List<File> amenitiesPhotos;

  PropertyData({
    required this.title,
    required this.propertyType,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.mapLocation,
    required this.monthlyRent,
    required this.deposit,
    required this.bedrooms,
    required this.availabilityStatus,
    required this.amenities,
    required this.roomPhotos,
    required this.crPhotos,
    required this.exteriorPhotos,
    required this.amenitiesPhotos,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'property_type': propertyType,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'map_location': mapLocation,
      'monthly_rent': monthlyRent,
      'deposit': deposit,
      'bedrooms': bedrooms,
      'availability_status': availabilityStatus,
      'amenities': amenities,
      // Note: Ang mga files ay kailangang i-upload sa storage (e.g., Firebase)
      // bago i-save ang URL sa JSON.
    };
  }
}

// =============================================
// PROPERTY SERVICE
// =============================================
class PropertyService {
  static Future<bool> publishListing(PropertyData property) async {
    // Save locally so renter listing screens can show it.
    final currentUser = FirebaseAuth.instance.currentUser;
    await LocalListingService.addListing(
      title: property.title,
      location: property.address.isNotEmpty
          ? property.address
          : property.mapLocation,
      propertyType: property.propertyType,
      pricePerNight: property.monthlyRent,
      bedrooms: property.bedrooms,
      latitude: property.latitude,
      longitude: property.longitude,
      features: property.amenities,
      landlordId: currentUser?.uid ?? '',
      landlordName: currentUser?.displayName ?? 'Landlord',
    );
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  static Future<bool> saveAsDraft(PropertyData property) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}

class ListPropertyScreen extends StatefulWidget {
  const ListPropertyScreen({super.key});

  @override
  State<ListPropertyScreen> createState() => _ListPropertyScreenState();
}

class _ListPropertyScreenState extends State<ListPropertyScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _mapSearchController = TextEditingController();
  final TextEditingController _rentController = TextEditingController();
  final TextEditingController _depositController = TextEditingController();
  final TextEditingController _bedroomsController = TextEditingController();

  // Map Variables
  final MapController _mapController = MapController();
  double _selectedLat = 14.5995; // Default: Manila
  double _selectedLon = 120.9842;

  // Photo Logic
  final ImagePicker _picker = ImagePicker();
  List<File> _roomPhotos = [];
  List<File> _crPhotos = [];
  List<File> _exteriorPhotos = [];
  List<File> _amenitiesPhotos = [];

  // Selections
  String _selectedPropertyType = 'Dorm';
  String _availabilityStatus = 'Available Now';
  bool _wifi = false,
      _ac = false,
      _bed = false,
      _kitchen = false,
      _parking = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    _mapSearchController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _bedroomsController.dispose();
    super.dispose();
  }

  // Function para kumuha ng litrato
  Future<void> _pickPhotos(List<File> photoList, int maxCount) async {
    if (photoList.length >= maxCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Maximum $maxCount photos lang pwede dito.')),
      );
      return;
    }

    final List<XFile>? images = await _picker.pickMultiImage(
      imageQuality: 80,
    );

    if (images != null && images.isNotEmpty) {
      setState(() {
        for (var img in images) {
          if (photoList.length < maxCount) {
            photoList.add(File(img.path));
          }
        }
      });
    }
  }

  List<String> _getSelectedAmenities() {
    final amenities = <String>[];
    if (_wifi) amenities.add('WiFi');
    if (_ac) amenities.add('AC');
    if (_bed) amenities.add('Bed');
    if (_kitchen) amenities.add('Kitchen');
    if (_parking) amenities.add('Parking');
    return amenities;
  }

  PropertyData _buildPropertyData() {
    return PropertyData(
      title: _titleController.text.trim(),
      propertyType: _selectedPropertyType,
      address: _addressController.text.trim(),
      latitude: _selectedLat,
      longitude: _selectedLon,
      mapLocation: _mapSearchController.text.trim(),
      monthlyRent:
          double.tryParse(_rentController.text.replaceAll(',', '')) ?? 0,
      deposit:
          double.tryParse(_depositController.text.replaceAll(',', '')) ?? 0,
      bedrooms: int.tryParse(_bedroomsController.text.trim()) ?? 1,
      availabilityStatus: _availabilityStatus,
      amenities: _getSelectedAmenities(),
      roomPhotos: _roomPhotos,
      crPhotos: _crPhotos,
      exteriorPhotos: _exteriorPhotos,
      amenitiesPhotos: _amenitiesPhotos,
    );
  }

  Future<void> _handlePublish() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final success =
          await PropertyService.publishListing(_buildPropertyData());
      if (mounted && success) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Property published!')));
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF2F3847);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Add Property',
            style: TextStyle(
                color: textDark, fontSize: 24, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            children: [
              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Basic Information',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    _label('Property Title'),
                    const SizedBox(height: 8),
                    _textField(
                        controller: _titleController,
                        hint: 'e.g. Cozy Studio near LRT'),
                    const SizedBox(height: 15),
                    _dropdownField(
                      label: 'Property Type',
                      value: _selectedPropertyType,
                      options: const ['Dorm', 'Studio', 'Apartment', 'House'],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _selectedPropertyType = value);
                      },
                    ),
                    const SizedBox(height: 15),
                    _label('Bedrooms'),
                    const SizedBox(height: 8),
                    _textField(
                      controller: _bedroomsController,
                      hint: 'e.g. 1',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),
                    _label('Full Address'),
                    const SizedBox(height: 8),
                    _textField(
                        controller: _addressController,
                        hint: 'Street, City, Postal code',
                        maxLines: 2),
                    const SizedBox(height: 15),
                    _label('Monthly Rent'),
                    const SizedBox(height: 8),
                    _textField(
                      controller: _rentController,
                      hint: 'e.g. 12000',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),
                    _label('Deposit'),
                    const SizedBox(height: 8),
                    _textField(
                      controller: _depositController,
                      hint: 'e.g. 5000',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 15),
                    _dropdownField(
                      label: 'Availability Status',
                      value: _availabilityStatus,
                      options: const ['Available Now', 'Next Month', 'Occupied'],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _availabilityStatus = value);
                      },
                    ),
                    const SizedBox(height: 15),
                    _label('Amenities'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _amenityChip('WiFi', _wifi, (value) {
                          setState(() => _wifi = value);
                        }),
                        _amenityChip('AC', _ac, (value) {
                          setState(() => _ac = value);
                        }),
                        _amenityChip('Bed', _bed, (value) {
                          setState(() => _bed = value);
                        }),
                        _amenityChip('Kitchen', _kitchen, (value) {
                          setState(() => _kitchen = value);
                        }),
                        _amenityChip('Parking', _parking, (value) {
                          setState(() => _parking = value);
                        }),
                      ],
                    ),
                    const SizedBox(height: 15),
                    _label('Map Location'),
                    const SizedBox(height: 8),
                    // Functional Map Integration
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: LatLng(_selectedLat, _selectedLon),
                            initialZoom: 15,
                            onTap: (tapPosition, point) {
                              setState(() {
                                _selectedLat = point.latitude;
                                _selectedLon = point.longitude;
                              });
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.livein.app',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(_selectedLat, _selectedLon),
                                  width: 40,
                                  height: 40,
                                  child: const Icon(Icons.location_on,
                                      color: Colors.red, size: 40),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Tap on map to set exact location',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Property Photos Section
              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Property Photos',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    _photoPickerBox('Room Photos *', _roomPhotos, 10),
                    const SizedBox(height: 15),
                    _photoPickerBox('CR / Bathroom Photos', _crPhotos, 5),
                    const SizedBox(height: 15),
                    _photoPickerBox('Exterior Photos', _exteriorPhotos, 5),
                    const SizedBox(height: 15),
                    _photoPickerBox('Amenities Photos', _amenitiesPhotos, 5),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Submit Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _handlePublish,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Publish Listing',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // Widget para sa Photo Picker Box
  Widget _photoPickerBox(String label, List<File> photos, int max) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _pickPhotos(photos, max),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: Colors.grey.shade300, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                const Icon(Icons.cloud_upload_outlined,
                    color: Colors.grey, size: 30),
                const SizedBox(height: 5),
                Text(
                    photos.isEmpty
                        ? 'Tap to upload photos'
                        : '${photos.length} photos selected',
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
        ),
        if (photos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      image: DecorationImage(
                          image: FileImage(photos[index]), fit: BoxFit.cover),
                    ),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        onTap: () => setState(() => photos.removeAt(index)),
                        child: const Icon(Icons.cancel,
                            color: Colors.red, size: 20),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: child,
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
          fontWeight: FontWeight.w600, color: Color(0xFF4B5563)));

  Widget _textField(
      {required TextEditingController controller,
      required String hint,
      int maxLines = 1,
      TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300)),
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: options
              .map((option) => DropdownMenuItem(
                    value: option,
                    child: Text(option),
                  ))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }

  Widget _amenityChip(String label, bool value, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
      selectedColor: const Color(0xFFDCEAFE),
      checkmarkColor: const Color(0xFF2563EB),
    );
  }
}
