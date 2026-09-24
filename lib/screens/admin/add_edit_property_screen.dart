import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/custom_text_field.dart';

class AddEditPropertyScreen extends StatefulWidget {
  final Property? property;

  const AddEditPropertyScreen({super.key, this.property});

  @override
  State<AddEditPropertyScreen> createState() => _AddEditPropertyScreenState();
}

class _AddEditPropertyScreenState extends State<AddEditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _rent = TextEditingController();
  final _area = TextEditingController();
  final _bedrooms = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerPhone = TextEditingController();
  final _imageUrl = TextEditingController();

  String _propertyType = 'Flat';
  String _furnishing = 'Semi-Furnished';
  String _status = 'approved';
  bool _isLoading = false;

  final FirestoreService _firestore = FirestoreService();
  final AuthService _auth = AuthService();

  @override
  void initState() {
    super.initState();
    if (widget.property != null) {
      final p = widget.property!;
      _title.text = p.title;
      _description.text = p.description;
      _location.text = p.location;
      _rent.text = p.rent.toInt().toString();
      _area.text = p.areaSqFt.toInt().toString();
      _bedrooms.text = p.bedrooms.toString();
      _ownerName.text = p.ownerName;
      _ownerPhone.text = p.ownerPhone;
      _imageUrl.text = p.imageUrl;
      _propertyType = p.propertyType;
      _furnishing = p.furnishing;
      _status = p.status;
    } else {
      _bedrooms.text = '2';
      _area.text = '1000';
      _ownerName.text = _auth.currentUser?.displayName ?? 'Dealer Office';
      _ownerPhone.text = '+91 9876543210';
      _imageUrl.text =
          'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=800';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _rent.dispose();
    _area.dispose();
    _bedrooms.dispose();
    _ownerName.dispose();
    _ownerPhone.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final double rentVal = double.tryParse(_rent.text.trim()) ?? 0.0;
      final double areaVal = double.tryParse(_area.text.trim()) ?? 0.0;
      final int bedroomsVal = int.tryParse(_bedrooms.text.trim()) ?? 1;

      final newProperty = Property(
        id: widget.property?.id,
        title: _title.text.trim(),
        description: _description.text.trim(),
        location: _location.text.trim(),
        propertyType: _propertyType,
        rent: rentVal,
        areaSqFt: areaVal,
        bedrooms: bedroomsVal,
        furnishing: _furnishing,
        ownerName: _ownerName.text.trim(),
        ownerPhone: _ownerPhone.text.trim(),
        imageUrl: _imageUrl.text.trim(),
        status: _status,
        createdBy: widget.property?.createdBy ?? (_auth.currentUser?.uid ?? ''),
      );

      if (widget.property == null) {
        await _firestore.addProperty(newProperty);
      } else {
        await _firestore.updateProperty(
          widget.property!.id!,
          newProperty.toMap(),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF0D9488),
            content: Text(
              widget.property == null
                  ? 'Property listing created!'
                  : 'Listing updated successfully!',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Error saving listing: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E40AF),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.property != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Listing' : 'Create New Listing'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: Basic Details
                  _buildSectionHeader('Basic Details'),
                  CustomTextField(
                    controller: _title,
                    label: 'Property Title',
                    hintText: 'e.g. Luxury 2 BHK Apartment in Whitefield',
                    prefixIcon: Icons.title_rounded,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: _description,
                    label: 'Description',
                    hintText: 'Describe key amenities, nearby landmarks, society rules...',
                    prefixIcon: Icons.description_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    controller: _location,
                    label: 'Location (Area, City)',
                    hintText: 'e.g. Indiranagar, Bengaluru',
                    prefixIcon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 16),

                  // Section: Pricing & Space
                  _buildSectionHeader('Pricing & Specifications'),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _rent,
                          label: 'Monthly Rent (₹)',
                          hintText: '25000',
                          prefixIcon: Icons.currency_rupee_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _area,
                          label: 'Area (sq.ft)',
                          hintText: '1200',
                          prefixIcon: Icons.square_foot_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _bedrooms,
                          label: 'Bedrooms (BHK)',
                          hintText: '2',
                          prefixIcon: Icons.bed_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _propertyType,
                          decoration: InputDecoration(
                            labelText: 'Property Type',
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                          items:
                              [
                                    'Flat',
                                    'PG',
                                    'Apartment',
                                    'House',
                                    'Room',
                                    'Rent',
                                  ]
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (val) =>
                              setState(() => _propertyType = val ?? 'Flat'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _furnishing,
                    decoration: InputDecoration(
                      labelText: 'Furnishing Condition',
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                    ),
                    items: ['Furnished', 'Semi-Furnished', 'Unfurnished']
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _furnishing = val ?? 'Semi-Furnished'),
                  ),
                  const SizedBox(height: 16),

                  // Section: Owner / Contact
                  _buildSectionHeader('Owner / Dealer Contact'),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _ownerName,
                          label: 'Contact Person Name',
                          hintText: 'Mr. Sharma',
                          prefixIcon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _ownerPhone,
                          label: 'Phone Number',
                          hintText: '+91 9876543210',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Section: Media & Preview
                  _buildSectionHeader('Photo Preview & Image URL'),
                  CustomTextField(
                    controller: _imageUrl,
                    label: 'Image URL',
                    hintText: 'https://images.unsplash.com/...',
                    prefixIcon: Icons.image_outlined,
                  ),
                  const SizedBox(height: 10),

                  // Live Thumbnail preview
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _imageUrl,
                    builder: (context, value, _) {
                      final url = value.text.trim();
                      if (url.isEmpty) return const SizedBox.shrink();
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 160,
                          width: double.infinity,
                          color: const Color(0xFFF1F5F9),
                          child: Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                                  child: Text(
                                    'Invalid Image URL (could not load preview)',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProperty,
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              isEditing ? 'Update Listing' : 'Publish Listing',
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
