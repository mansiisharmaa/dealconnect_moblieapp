import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/custom_text_field.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final FirestoreService _firestore = FirestoreService();
  final AuthService _auth = AuthService();
  String _selectedRoleFilter = 'All'; // All, Customer, Dealer, Admin, Suspended

  void _showAddAdminDialog(BuildContext context, int currentAdminCount) {
    if (currentAdminCount >= 2) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.shield_outlined, color: Colors.orange),
              SizedBox(width: 8),
              Text('Admin Limit Reached'),
            ],
          ),
          content: const Text(
            'Maximum 2 Admin accounts are allowed in the system for security reasons.\n\n'
            'To add another admin, you must first demote or remove one of the 2 existing admins.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Understood'),
            ),
          ],
        ),
      );
      return;
    }

    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.security, color: Color(0xFF1E40AF)),
                const SizedBox(width: 8),
                Text(
                  'Add Administrator (${currentAdminCount + 1} of 2)',
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Admin accounts have full platform permissions and approval privileges.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: nameCtrl,
                        label: 'Full Name',
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: emailCtrl,
                        label: 'Email Address',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: phoneCtrl,
                        label: 'Phone Number',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: passCtrl,
                        label: 'Password',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                        validator: (val) {
                          if (val == null || val.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() => isSubmitting = true);

                        try {
                          await _auth.createAdminByExistingAdmin(
                            name: nameCtrl.text.trim(),
                            email: emailCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                            password: passCtrl.text.trim(),
                          );

                          if (context.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Color(0xFF0D9488),
                                content: Text(
                                  'Second Admin account created and saved to Firebase!',
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => isSubmitting = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red.shade700,
                                content: Text('Failed to add admin: $e'),
                              ),
                            );
                          }
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Create Admin'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showChangeRoleDialog(
    BuildContext context,
    AppUser user,
    int currentAdminCount,
  ) {
    String selectedRole = user.role;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text('Change Role for "${user.name}"'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRoleOptionTile(
                  title: 'Customer',
                  subtitle: 'Browse and rent properties',
                  roleKey: 'customer',
                  currentSelection: selectedRole,
                  onSelect: () =>
                      setDialogState(() => selectedRole = 'customer'),
                ),
                _buildRoleOptionTile(
                  title: 'Dealer',
                  subtitle: 'Add and manage property listings',
                  roleKey: 'dealer',
                  currentSelection: selectedRole,
                  onSelect: () => setDialogState(() => selectedRole = 'dealer'),
                ),
                _buildRoleOptionTile(
                  title: 'Admin ($currentAdminCount/2)',
                  subtitle: 'Full system management & approvals',
                  roleKey: 'admin',
                  currentSelection: selectedRole,
                  onSelect: () {
                    if (user.role != 'admin' && currentAdminCount >= 2) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Colors.orange,
                          content: Text(
                            'Cannot promote to Admin. Maximum 2 admins limit already reached.',
                          ),
                        ),
                      );
                      return;
                    }
                    setDialogState(() => selectedRole = 'admin');
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  if (selectedRole != user.role) {
                    await _firestore.updateUserRole(user.uid, selectedRole);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'User role updated to ${selectedRole.toUpperCase()}.',
                          ),
                        ),
                      );
                    }
                  }
                },
                child: const Text('Update Role'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmToggleBlock(BuildContext context, AppUser user) {
    final willBlock = !user.isBlocked;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(willBlock ? 'Suspend User' : 'Restore User'),
        content: Text(
          willBlock
              ? 'Are you sure you want to suspend "${user.name}"? They will not be able to log in.'
              : 'Are you sure you want to unblock "${user.name}"? Their access will be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: willBlock ? Colors.redAccent : Colors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _firestore.toggleBlockUser(user.uid, user.isBlocked);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      willBlock
                          ? 'User account suspended.'
                          : 'User account restored.',
                    ),
                  ),
                );
              }
            },
            child: Text(willBlock ? 'Suspend' : 'Restore'),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    Color bg;
    Color fg;
    String label;

    switch (role.toLowerCase()) {
      case 'admin':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFF92400E);
        label = 'ADMIN';
        break;
      case 'dealer':
        bg = const Color(0xFFE0E7FF);
        fg = const Color(0xFF4338CA);
        label = 'DEALER';
        break;
      default:
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1E40AF);
        label = 'CUSTOMER';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildRoleOptionTile({
    required String title,
    required String subtitle,
    required String roleKey,
    required String currentSelection,
    required VoidCallback onSelect,
  }) {
    final isSelected = currentSelection == roleKey;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected ? const Color(0xFF1E40AF) : const Color(0xFFE2E8F0),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        onTap: onSelect,
        dense: true,
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected
                ? const Color(0xFF1E40AF)
                : const Color(0xFF0F172A),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        trailing: Icon(
          isSelected
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked,
          color: isSelected ? const Color(0xFF1E40AF) : const Color(0xFF94A3B8),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String title, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [
          StreamBuilder<List<AppUser>>(
            stream: _firestore.getAllUsers(),
            builder: (context, snapshot) {
              final users = snapshot.data ?? [];
              final adminCount = users.where((u) => u.role == 'admin').length;

              return TextButton.icon(
                onPressed: () => _showAddAdminDialog(context, adminCount),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(
                  adminCount >= 2 ? 'Admins (2/2)' : '+ Add Admin',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: adminCount >= 2
                      ? Colors.grey
                      : const Color(0xFF1E40AF),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 950),
          child: StreamBuilder<List<AppUser>>(
            stream: _firestore.getAllUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allUsers = snapshot.data ?? [];
              final totalCount = allUsers.length;
              final customerCount = allUsers
                  .where((u) => u.role == 'customer')
                  .length;
              final dealerCount = allUsers
                  .where((u) => u.role == 'dealer')
                  .length;
              final adminCount = allUsers
                  .where((u) => u.role == 'admin')
                  .length;
              final blockedCount = allUsers.where((u) => u.isBlocked).length;

              // Filter users
              final displayedUsers = allUsers.where((u) {
                if (_selectedRoleFilter == 'All') return true;
                if (_selectedRoleFilter == 'Customer') {
                  return u.role == 'customer';
                }
                if (_selectedRoleFilter == 'Dealer') {
                  return u.role == 'dealer';
                }
                if (_selectedRoleFilter == 'Admin') {
                  return u.role == 'admin';
                }
                if (_selectedRoleFilter == 'Suspended') {
                  return u.isBlocked;
                }
                return true;
              }).toList();

              return Column(
                children: [
                  // Top Stats Summary Banner
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn(
                          'Total Users',
                          totalCount.toString(),
                          const Color(0xFF0F172A),
                        ),
                        Container(
                          height: 28,
                          width: 1,
                          color: const Color(0xFFE2E8F0),
                        ),
                        _buildStatColumn(
                          'Customers',
                          customerCount.toString(),
                          const Color(0xFF1E40AF),
                        ),
                        Container(
                          height: 28,
                          width: 1,
                          color: const Color(0xFFE2E8F0),
                        ),
                        _buildStatColumn(
                          'Dealers',
                          dealerCount.toString(),
                          const Color(0xFF4338CA),
                        ),
                        Container(
                          height: 28,
                          width: 1,
                          color: const Color(0xFFE2E8F0),
                        ),
                        _buildStatColumn(
                          'Admins',
                          '$adminCount / 2',
                          const Color(0xFFB45309),
                        ),
                      ],
                    ),
                  ),

                  // Role Filter Chips
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children:
                            [
                              'All ($totalCount)',
                              'Customer ($customerCount)',
                              'Dealer ($dealerCount)',
                              'Admin ($adminCount/2)',
                              'Suspended ($blockedCount)',
                            ].map((filterLabel) {
                              final roleKey = filterLabel.split(' ').first;
                              final isSel = _selectedRoleFilter == roleKey;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ChoiceChip(
                                  label: Text(filterLabel),
                                  selected: isSel,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(
                                        () => _selectedRoleFilter = roleKey,
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  ),

                  // Users List
                  Expanded(
                    child: displayedUsers.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.group_off_rounded,
                                    size: 64,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No users found in "$_selectedRoleFilter"',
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
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                            itemCount: displayedUsers.length,
                            itemBuilder: (context, index) {
                              final user = displayedUsers[index];
                              final initials = user.name.trim().isNotEmpty
                                  ? user.name
                                        .trim()
                                        .split(' ')
                                        .map((s) => s.isNotEmpty ? s[0] : '')
                                        .take(2)
                                        .join()
                                        .toUpperCase()
                                  : 'U';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      // Avatar
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: user.role == 'admin'
                                            ? const Color(0xFFFEF3C7)
                                            : user.role == 'dealer'
                                            ? const Color(0xFFE0E7FF)
                                            : const Color(0xFFDBEAFE),
                                        foregroundColor: user.role == 'admin'
                                            ? const Color(0xFF92400E)
                                            : user.role == 'dealer'
                                            ? const Color(0xFF4338CA)
                                            : const Color(0xFF1E40AF),
                                        child: Text(
                                          initials,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),

                                      // User Info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    user.name.isNotEmpty
                                                        ? user.name
                                                        : 'Anonymous User',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15,
                                                      color: Color(0xFF0F172A),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                _buildRoleBadge(user.role),
                                                if (user.isBlocked) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red.shade50,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      'SUSPENDED',
                                                      style: TextStyle(
                                                        color:
                                                            Colors.red.shade800,
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              user.email,
                                              style: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 13,
                                              ),
                                            ),
                                            if (user.phone.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                user.phone,
                                                style: const TextStyle(
                                                  color: Color(0xFF94A3B8),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),

                                      // Action Buttons: Role edit & Suspend toggle
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.manage_accounts_outlined,
                                              size: 20,
                                            ),
                                            tooltip: 'Change Role',
                                            color: theme.colorScheme.primary,
                                            onPressed: () =>
                                                _showChangeRoleDialog(
                                                  context,
                                                  user,
                                                  adminCount,
                                                ),
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              user.isBlocked
                                                  ? Icons.lock_open_rounded
                                                  : Icons.block_rounded,
                                              size: 20,
                                            ),
                                            tooltip: user.isBlocked
                                                ? 'Unblock User'
                                                : 'Suspend User',
                                            color: user.isBlocked
                                                ? Colors.green
                                                : Colors.red.shade600,
                                            onPressed: () =>
                                                _confirmToggleBlock(
                                                  context,
                                                  user,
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
          ),
        ),
      ),
    );
  }
}
