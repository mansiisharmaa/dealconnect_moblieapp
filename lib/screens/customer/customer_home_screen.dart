import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/property_card.dart';
import 'property_detail_screen.dart';
import 'favorites_screen.dart';
import 'customer_profile_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedType = 'All';
  RangeValues _priceRange = const RangeValues(0, 100000);
  String _selectedFurnishing = 'All';
  int _selectedBedrooms = 0; // 0 means any

  final List<Map<String, dynamic>> _propertyCategories = [
    {'label': 'All', 'icon': Icons.apps_rounded},
    {'label': 'Flat', 'icon': Icons.apartment_rounded},
    {'label': 'PG', 'icon': Icons.hotel_rounded},
    {'label': 'House', 'icon': Icons.cottage_rounded},
    {'label': 'Apartment', 'icon': Icons.business_rounded},
    {'label': 'Rent', 'icon': Icons.key_rounded},
    {'label': 'Room', 'icon': Icons.meeting_room_rounded},
  ];

  void _openFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Properties',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              _selectedType = 'All';
                              _priceRange = const RangeValues(0, 100000);
                              _selectedFurnishing = 'All';
                              _selectedBedrooms = 0;
                            });
                          },
                          child: const Text('Reset All'),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      'Property Type',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _propertyCategories.map((cat) {
                        final String type = cat['label'];
                        return ChoiceChip(
                          avatar: Icon(cat['icon'], size: 16),
                          label: Text(type),
                          selected: _selectedType == type,
                          onSelected: (selected) {
                            setModalState(() => _selectedType = type);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Budget / Month',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '₹${_priceRange.start.toInt()} - ₹${_priceRange.end.toInt()}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: _priceRange,
                      min: 0,
                      max: 100000,
                      divisions: 20,
                      labels: RangeLabels(
                        '₹${_priceRange.start.toInt()}',
                        '₹${_priceRange.end.toInt()}',
                      ),
                      onChanged: (values) =>
                          setModalState(() => _priceRange = values),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Rooms (BHK)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [0, 1, 2, 3, 4].map((bhk) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(bhk == 0 ? 'Any BHK' : '$bhk BHK'),
                              selected: _selectedBedrooms == bhk,
                              onSelected: (sel) =>
                                  setModalState(() => _selectedBedrooms = bhk),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Furnishing Status',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children:
                          [
                            'All',
                            'Furnished',
                            'Semi-Furnished',
                            'Unfurnished',
                          ].map((f) {
                            return ChoiceChip(
                              label: Text(f),
                              selected: _selectedFurnishing == f,
                              onSelected: (sel) =>
                                  setModalState(() => _selectedFurnishing = f),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String currentUserId = _authService.currentUser?.uid ?? '';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.home_work_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'DealConnect',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Saved Favorites',
            icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Account Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CustomerProfileScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search & Filter Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(
                          () => _searchQuery = val.trim().toLowerCase(),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search city, locality, title...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.tune_rounded),
                        tooltip: 'Filter listings',
                        onPressed: _openFilterModal,
                      ),
                    ),
                  ],
                ),
              ),

              // Category Chip Strip
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: _propertyCategories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _propertyCategories[index];
                    final isSelected = _selectedType == cat['label'];
                    return FilterChip(
                      avatar: Icon(
                        cat['icon'],
                        size: 16,
                        color: isSelected ? Colors.white : Colors.grey.shade700,
                      ),
                      label: Text(cat['label']),
                      selected: isSelected,
                      selectedColor: theme.colorScheme.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade800,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        setState(
                          () => _selectedType = selected ? cat['label'] : 'All',
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),

              // Listings Body
              Expanded(
                child: StreamBuilder<List<String>>(
                  stream: _firestoreService.getFavoriteIds(currentUserId),
                  builder: (context, favSnapshot) {
                    final favIds = favSnapshot.data ?? [];

                    return StreamBuilder<List<Property>>(
                      stream: _firestoreService.getApprovedProperties(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final allProperties = snapshot.data ?? [];

                        // Client-side filtering
                        final filtered = allProperties.where((prop) {
                          final matchesSearch =
                              _searchQuery.isEmpty ||
                              prop.title.toLowerCase().contains(_searchQuery) ||
                              prop.location.toLowerCase().contains(
                                _searchQuery,
                              );
                          final matchesType =
                              _selectedType == 'All' ||
                              prop.propertyType.toLowerCase() ==
                                  _selectedType.toLowerCase();
                          final matchesPrice =
                              prop.rent >= _priceRange.start &&
                              prop.rent <= _priceRange.end;
                          final matchesBHK =
                              _selectedBedrooms == 0 ||
                              prop.bedrooms == _selectedBedrooms;
                          final matchesFurnishing =
                              _selectedFurnishing == 'All' ||
                              prop.furnishing.toLowerCase() ==
                                  _selectedFurnishing.toLowerCase();

                          return matchesSearch &&
                              matchesType &&
                              matchesPrice &&
                              matchesBHK &&
                              matchesFurnishing;
                        }).toList();

                        if (filtered.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 64,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'No Properties Found',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Try adjusting your search keywords or filter criteria.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Reset All Filters'),
                                    onPressed: () {
                                      setState(() {
                                        _searchController.clear();
                                        _searchQuery = '';
                                        _selectedType = 'All';
                                        _priceRange = const RangeValues(
                                          0,
                                          100000,
                                        );
                                        _selectedFurnishing = 'All';
                                        _selectedBedrooms = 0;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        // Responsive Layout: Grid for Web/Tablet (> 650px), List for Mobile
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final isWideScreen = constraints.maxWidth >= 650;

                            if (isWideScreen) {
                              return GridView.builder(
                                padding: const EdgeInsets.all(16),
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 380,
                                      mainAxisExtent: 320,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                    ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final prop = filtered[index];
                                  final isFav = favIds.contains(prop.id);

                                  return PropertyCard(
                                    property: prop,
                                    isFavorite: isFav,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PropertyDetailScreen(
                                          property: prop,
                                        ),
                                      ),
                                    ),
                                    onFavoriteToggle: () {
                                      if (prop.id != null) {
                                        _firestoreService.toggleFavorite(
                                          currentUserId,
                                          prop.id!,
                                          isFav,
                                        );
                                      }
                                    },
                                  );
                                },
                              );
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.only(bottom: 24),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final prop = filtered[index];
                                final isFav = favIds.contains(prop.id);

                                return PropertyCard(
                                  property: prop,
                                  isFavorite: isFav,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PropertyDetailScreen(property: prop),
                                    ),
                                  ),
                                  onFavoriteToggle: () {
                                    if (prop.id != null) {
                                      _firestoreService.toggleFavorite(
                                        currentUserId,
                                        prop.id!,
                                        isFav,
                                      );
                                    }
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
