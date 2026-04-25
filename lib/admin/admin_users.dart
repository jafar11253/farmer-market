import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/firestore_service.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final firestoreService = FirestoreService();
  List<Map<String, dynamic>> users = [];
  bool isLoading = true;
  String filterRole = 'all';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() async {
    setState(() => isLoading = true);
    try {
      final fetchedUsers = filterRole == 'all'
          ? await firestoreService.getAllUsers()
          : await firestoreService.getUsersByRole(filterRole);

      if (mounted) {
        setState(() {
          users = fetchedUsers;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading users: $e')),
        );
      }
    }
  }

  void _deleteUser(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await firestoreService.deleteUser(userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(success ? 'User deleted' : 'Error deleting user')),
        );
        if (success) _loadUsers();
      }
    }
  }

  void _showUserDetails(Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _UserDetailsBottomSheet(user: user),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Header & Filters ──────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'User Management',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'All',
                      isSelected: filterRole == 'all',
                      onSelected: () {
                        setState(() => filterRole = 'all');
                        _loadUsers();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Farmers',
                      isSelected: filterRole == 'farmer',
                      onSelected: () {
                        setState(() => filterRole = 'farmer');
                        _loadUsers();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Buyers',
                      isSelected: filterRole == 'buyer',
                      onSelected: () {
                        setState(() => filterRole = 'buyer');
                        _loadUsers();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Admins',
                      isSelected: filterRole == 'admin',
                      onSelected: () {
                        setState(() => filterRole = 'admin');
                        _loadUsers();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Users List ────────────────────────────────────────────────
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : users.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_off, size: 80, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          const Text(
                            'No users found',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => _loadUsers(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return _UserCard(
                            user: user,
                            onDelete: () => _deleteUser(user['id']),
                            onViewDetails: () => _showUserDetails(user),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      backgroundColor: Colors.grey[100],
      selectedColor: const Color(0xFF1B5E20),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onDelete;
  final VoidCallback onViewDetails;

  const _UserCard({
    required this.user,
    required this.onDelete,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFF1B5E20).withOpacity(0.2),
            backgroundImage: user['profileImageUrl'] != null && user['profileImageUrl'].isNotEmpty
                ? CachedNetworkImageProvider(user['profileImageUrl'])
                : null,
            child: user['profileImageUrl'] == null || user['profileImageUrl'].isEmpty
                ? Icon(
                    user['role'] == 'farmer' ? Icons.person_3 : Icons.shopping_cart,
                    color: const Color(0xFF1B5E20),
                    size: 28,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name'] ?? 'No name',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  user['email'] ?? 'No email',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  'Role: ${user['role']?.toUpperCase() ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 11,
                    color: _getRoleColor(user['role']),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton(
            itemBuilder: (context) {
              return [
                PopupMenuItem(
                  onTap: onViewDetails,
                  child: const Text('View Details'),
                ),
                PopupMenuItem(
                  onTap: onDelete,
                  child: const Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'farmer':
        return Colors.green;
      case 'buyer':
        return Colors.blue;
      case 'admin':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _UserDetailsBottomSheet extends StatelessWidget {
  final Map<String, dynamic> user;

  const _UserDetailsBottomSheet({required this.user});

  @override
  Widget build(BuildContext context) {
    final createdAt = user['createdAt'];
    final dateString = createdAt != null
        ? DateTime.fromMillisecondsSinceEpoch(createdAt.seconds * 1000).toString().split('.')[0]
        : 'N/A';

    return DraggableScrollableSheet(
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Profile Picture
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF1B5E20),
                      width: 3,
                    ),
                    color: Colors.grey[200],
                  ),
                  child: user['profileImageUrl'] != null && user['profileImageUrl'].isNotEmpty
                      ? ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: user['profileImageUrl'],
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(),
                            errorWidget: (context, url, error) => Icon(
                              user['role'] == 'farmer' ? Icons.person_3 : Icons.shopping_cart,
                              size: 60,
                              color: const Color(0xFF1B5E20),
                            ),
                          ),
                        )
                      : Icon(
                          user['role'] == 'farmer' ? Icons.person_3 : Icons.shopping_cart,
                          size: 60,
                          color: const Color(0xFF1B5E20),
                        ),
                ),
                const SizedBox(height: 20),

                // User Name
                Text(
                  user['name'] ?? 'No Name',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Role Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getRoleColor(user['role']).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user['role']?.toUpperCase() ?? 'N/A',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getRoleColor(user['role']),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Details Section
                _DetailTile(
                  icon: Icons.email,
                  label: 'Email',
                  value: user['email'] ?? 'N/A',
                ),
                const SizedBox(height: 12),

                _DetailTile(
                  icon: Icons.location_on,
                  label: 'District',
                  value: user['district'] ?? 'N/A',
                ),
                const SizedBox(height: 12),

                // Bio (if farmer)
                if (user['bio'] != null && user['bio'].isNotEmpty)
                  Column(
                    children: [
                      _DetailTile(
                        icon: Icons.description,
                        label: 'Bio',
                        value: user['bio'],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),

                _DetailTile(
                  icon: Icons.calendar_today,
                  label: 'Joined',
                  value: dateString,
                ),
                const SizedBox(height: 12),

                // Status
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (user['isActive'] ?? false) ? Colors.green[50] : Colors.red[50],
                    border: Border.all(
                      color: (user['isActive'] ?? false) ? Colors.green[300]! : Colors.red[300]!,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        (user['isActive'] ?? false) ? Icons.check_circle : Icons.block,
                        color: (user['isActive'] ?? false) ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        (user['isActive'] ?? false) ? 'Account Active' : 'Account Inactive',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: (user['isActive'] ?? false) ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'farmer':
        return Colors.green;
      case 'buyer':
        return Colors.blue;
      case 'admin':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1B5E20), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
