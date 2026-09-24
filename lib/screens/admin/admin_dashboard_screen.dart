import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../customer/customer_profile_screen.dart';
import 'add_edit_property_screen.dart';
import 'manage_approvals_screen.dart';
import 'manage_users_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirestoreService _firestore = FirestoreService();
  final AuthService _auth = AuthService();
  String _selectedStatus = 'All'; // All, Approved, Pending, Rejected

  AppUser? _currentUser;
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  void _loadCurrentUser() async {
    final user = await _auth.getCurrentUserDetails();
    if (mounted) {
      setState(() {
        _currentUser = user;
        _isLoadingUser = false;
      });
    }
  }

  void _confirmDelete(BuildContext context, String propertyId, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Property'),
        content: Text(
          'Are you sure you want to delete "$title"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _firestore.deleteProperty(propertyId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Listing deleted successfully.'),
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    switch (status.toLowerCase()) {
      case 'approved':
        bg = const Color(0xFFDEF7EC);
        fg = const Color(0xFF03543F);
        break;
      case 'pending':
        bg = const Color(0xFFFEF08A);
        fg = const Color(0xFF713F12);
        break;
      default:
        bg = const Color(0xFFFDE8E8);
        fg = const Color(0xFF9B1C1C);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _currentUser?.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              isAdmin
                  ? Icons.admin_panel_settings_rounded
                  : Icons.storefront_rounded,
              size: 24,
              color: const Color(0xFF1E40AF),
            ),
            const SizedBox(width: 8),
            Text(
              isAdmin ? 'Admin Portal' : 'Dealer Portal',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.rule_folder_outlined),
              tooltip: 'Pending Approvals',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ManageApprovalsScreen(),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.group_outlined),
              tooltip: 'Manage Users (Admin Only)',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
              ),
            ),
          ],
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'My Profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CustomerProfileScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Listing'),
        backgroundColor: const Color(0xFF1E40AF),
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditPropertyScreen()),
        ),
      ),
      body: _isLoadingUser
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: StreamBuilder<List<AppUser>>(
                  stream: _firestore.getAllUsers(),
                  builder: (context, userSnapshot) {
                    final allUsers = userSnapshot.data ?? [];
                    final customerCount = allUsers
                        .where((u) => u.role == 'customer')
                        .length;
                    final dealerCount = allUsers
                        .where((u) => u.role == 'dealer')
                        .length;
                    final adminCount = allUsers
                        .where((u) => u.role == 'admin')
                        .length;

                    return StreamBuilder<List<Property>>(
                      stream: isAdmin
                          ? _firestore.getAllProperties()
                          : _firestore.getPropertiesByDealer(
                              _currentUser?.uid ?? '',
                            ),
                      builder: (context, propSnapshot) {
                        if (propSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final allProperties = propSnapshot.data ?? [];
                        final pendingCount = allProperties
                            .where((p) => p.status.toLowerCase() == 'pending')
                            .length;
                        final approvedCount = allProperties
                            .where((p) => p.status.toLowerCase() == 'approved')
                            .length;

                        final displayed = _selectedStatus == 'All'
                            ? allProperties
                            : allProperties
                                  .where(
                                    (p) =>
                                        p.status.toLowerCase() ==
                                        _selectedStatus.toLowerCase(),
                                  )
                                  .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // KPI Metric Cards (Responsive Grid / Row)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final isWide = constraints.maxWidth >= 700;

                                  final metricCards = [
                                    _buildMetricCard(
                                      title: 'Listings',
                                      value: allProperties.length.toString(),
                                      icon: Icons.apartment_rounded,
                                      color: const Color(0xFF1E40AF),
                                      subtitle: 'Total created',
                                    ),
                                    if (isAdmin)
                                      _buildMetricCard(
                                        title: 'Registered Users',
                                        value: allUsers.length.toString(),
                                        icon: Icons.group_rounded,
                                        color: const Color(0xFF4F46E5),
                                        subtitle:
                                            '$customerCount Cust • $dealerCount Deal • $adminCount/2 Adm',
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ManageUsersScreen(),
                                          ),
                                        ),
                                      ),
                                    _buildMetricCard(
                                      title: 'Pending',
                                      value: pendingCount.toString(),
                                      icon: Icons.hourglass_top_rounded,
                                      color: Colors.orange.shade800,
                                      subtitle: 'Awaiting approval',
                                      onTap: isAdmin
                                          ? () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const ManageApprovalsScreen(),
                                              ),
                                            )
                                          : null,
                                    ),
                                    _buildMetricCard(
                                      title: 'Live Approved',
                                      value: approvedCount.toString(),
                                      icon: Icons.check_circle_rounded,
                                      color: const Color(0xFF0D9488),
                                      subtitle: 'Visible to customers',
                                    ),
                                  ];

                                  if (isWide) {
                                    return Row(
                                      children: metricCards
                                          .map(
                                            (card) => Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                    ),
                                                child: card,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    );
                                  }

                                  // Two columns on narrower screens
                                  return GridView.count(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    childAspectRatio: 1.8,
                                    children: metricCards,
                                  );
                                },
                              ),
                            ),

                            // Filter Chips
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children:
                                      [
                                        'All',
                                        'Approved',
                                        'Pending',
                                        'Rejected',
                                      ].map((status) {
                                        final isSel = _selectedStatus == status;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 8.0,
                                          ),
                                          child: ChoiceChip(
                                            label: Text(status),
                                            selected: isSel,
                                            onSelected: (selected) {
                                              if (selected) {
                                                setState(
                                                  () =>
                                                      _selectedStatus = status,
                                                );
                                              }
                                            },
                                          ),
                                        );
                                      }).toList(),
                                ),
                              ),
                            ),

                            // Listings View
                            Expanded(
                              child: displayed.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.real_estate_agent_outlined,
                                              size: 64,
                                              color: Colors.grey.shade400,
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              'No properties found in "$_selectedStatus"',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        4,
                                        16,
                                        80,
                                      ),
                                      itemCount: displayed.length,
                                      itemBuilder: (context, index) {
                                        final prop = displayed[index];
                                        return Card(
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 6,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            side: const BorderSide(
                                              color: Color(0xFFE2E8F0),
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Row(
                                              children: [
                                                // Thumbnail
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  child: Container(
                                                    width: 80,
                                                    height: 80,
                                                    color: const Color(
                                                      0xFFF1F5F9,
                                                    ),
                                                    child:
                                                        prop.imageUrl.isNotEmpty
                                                        ? Image.network(
                                                            prop.imageUrl,
                                                            fit: BoxFit.cover,
                                                            errorBuilder:
                                                                (
                                                                  context,
                                                                  error,
                                                                  stackTrace,
                                                                ) => const Icon(
                                                                  Icons
                                                                      .apartment_rounded,
                                                                  color: Color(
                                                                    0xFF94A3B8,
                                                                  ),
                                                                ),
                                                          )
                                                        : const Icon(
                                                            Icons
                                                                .home_work_outlined,
                                                            color: Color(
                                                              0xFF94A3B8,
                                                            ),
                                                          ),
                                                  ),
                                                ),
                                                const SizedBox(width: 14),

                                                // Details
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              prop.title,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 15,
                                                                color: Color(
                                                                  0xFF0F172A,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          _buildStatusBadge(
                                                            prop.status,
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        '${prop.propertyType} • ${prop.location}',
                                                        style: const TextStyle(
                                                          color: Color(
                                                            0xFF64748B,
                                                          ),
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        '₹${prop.rent.toStringAsFixed(0)} / mo • ${prop.bedrooms} BHK',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Color(
                                                            0xFF0D9488,
                                                          ),
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                // Action Buttons
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.edit_outlined,
                                                        size: 20,
                                                      ),
                                                      tooltip: 'Edit listing',
                                                      color: const Color(
                                                        0xFF1E40AF,
                                                      ),
                                                      onPressed: () =>
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (_) =>
                                                                  AddEditPropertyScreen(
                                                                    property:
                                                                        prop,
                                                                  ),
                                                            ),
                                                          ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons
                                                            .delete_outline_rounded,
                                                        size: 20,
                                                      ),
                                                      tooltip: 'Delete listing',
                                                      color:
                                                          Colors.red.shade600,
                                                      onPressed: () =>
                                                          _confirmDelete(
                                                            context,
                                                            prop.id!,
                                                            prop.title,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
    );
  }
}
