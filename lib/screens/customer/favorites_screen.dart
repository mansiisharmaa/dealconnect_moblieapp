import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/property_card.dart';
import 'property_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final firestore = FirestoreService();
    final uid = auth.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Properties')),
      body: StreamBuilder<List<String>>(
        stream: firestore.getFavoriteIds(uid),
        builder: (context, favSnapshot) {
          if (favSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final favIds = favSnapshot.data ?? [];

          if (favIds.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 72,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Saved Properties Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the heart icon on any listing to save it here for quick reference.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Explore Listings'),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            );
          }

          return StreamBuilder<List<Property>>(
            stream: firestore.getApprovedProperties(),
            builder: (context, propSnapshot) {
              if (propSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final savedProps = (propSnapshot.data ?? [])
                  .where((p) => favIds.contains(p.id))
                  .toList();

              if (savedProps.isEmpty) {
                return Center(
                  child: Text(
                    'No active listings found in your favorites.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 650;

                      if (isWide) {
                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 380,
                                mainAxisExtent: 320,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                          itemCount: savedProps.length,
                          itemBuilder: (context, index) {
                            final prop = savedProps[index];
                            return PropertyCard(
                              property: prop,
                              isFavorite: true,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PropertyDetailScreen(property: prop),
                                ),
                              ),
                              onFavoriteToggle: () {
                                if (prop.id != null) {
                                  firestore.toggleFavorite(uid, prop.id!, true);
                                }
                              },
                            );
                          },
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: savedProps.length,
                        itemBuilder: (context, index) {
                          final prop = savedProps[index];
                          return PropertyCard(
                            property: prop,
                            isFavorite: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PropertyDetailScreen(property: prop),
                              ),
                            ),
                            onFavoriteToggle: () {
                              if (prop.id != null) {
                                firestore.toggleFavorite(uid, prop.id!, true);
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
