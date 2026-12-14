import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_colors.dart';
import '../../providers/settings_provider.dart';
import '../../models/household_characteristics.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  /// Pass your fetched Supabase/SQLite user records (each containing user info,
  /// household_size / household_kva, tariff_rate, and appliances list).
  final List> users;

  const AdminUsersScreen({
    super.key,
    required this.users,
  });

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _selectedCategory = 'all'; // 'all', 'small', 'medium', 'large'
  String _searchQuery = '';

  String _getUserTier(Map<String, dynamic> user) {
    return classifyHouseholdSize(
      savedCategory: user['household_size']?.toString() ??
          user['household_category']?.toString(),
      kvaRating: (user['household_kva'] as num?)?.toDouble() ??
          (user['total_kva'] as num?)?.toDouble(),
    );
  }

  String _tierDisplayLabel(String tierId, bool isPh) {
    switch (tierId) {
      case 'small':
        return isPh ? 'Small (3–9 kVA)' : 'Small (3–9 kVA)';
      case 'medium':
        return isPh ? 'Medium (10–24 kVA)' : 'Medium (10–24 kVA)';
      case 'large':
        return isPh ? 'Large (25–75 kVA)' : 'Large (25–75 kVA)';
      default:
        return isPh ? 'Lahat' : 'All';
    }
  }

  Color _tierBadgeColor(String tierId) {
    switch (tierId) {
      case 'small':
        return Colors.tealAccent.shade400;
      case 'medium':
        return AppColors.appYellow;
      case 'large':
        return Colors.orangeAccent;
      default:
        return AppColors.appYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPh = ref.watch(settingsProvider).language == 'ph';
    final textColor = Theme.of(context).colorScheme.onSurface;
    final hintColor = textColor.withOpacity(0.6);
    final surfaceColor = Theme.of(context).colorScheme.surface;

    // Count users per household tier
    final int allCount = widget.users.length;
    final int smallCount =
        widget.users.where((u) => _getUserTier(u) == 'small').length;
    final int mediumCount =
        widget.users.where((u) => _getUserTier(u) == 'medium').length;
    final int largeCount =
        widget.users.where((u) => _getUserTier(u) == 'large').length;

    // Filter by selected category tab and search text
    final filteredUsers = widget.users.where((user) {
      final tier = _getUserTier(user);
      final matchesCategory =
          _selectedCategory == 'all' || tier == _selectedCategory;
      final name = (user['full_name'] ?? user['email'] ?? '')
          .toString()
          .toLowerCase();
      final matchesSearch =
          _searchQuery.isEmpty || name.contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    final tabs = [
      {'id': 'all', 'label': '${isPh ? 'Lahat' : 'All'} ($allCount)'},
      {'id': 'small', 'label': 'Small ($smallCount)'},
      {'id': 'medium', 'label': 'Medium ($mediumCount)'},
      {'id': 'large', 'label': 'Large ($largeCount)'},
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPh ? 'Mga Nakarehistrong User' : 'Registered Users',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: isPh
                          ? 'Maghanap ng pangalan o email...'
                          : 'Search user name or email...',
                      hintStyle: TextStyle(color: hintColor, fontSize: 13),
                      prefixIcon: Icon(Icons.search, color: hintColor, size: 20),
                      filled: true,
                      fillColor: surfaceColor.withOpacity(0.5),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Household Classification Tabs (Same pattern as Appliances Tab)
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tab = tabs[index];
                  final isSelected = _selectedCategory == tab['id'];
                  return ChoiceChip(
                    label: Text(
                      tab['label']!,
                      style: TextStyle(
                        color: isSelected ? Colors.black87 : textColor,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.appYellow,
                    backgroundColor: surfaceColor.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.appYellow
                            : textColor.withOpacity(0.1),
                      ),
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedCategory = tab['id']!),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Filtered User List with Expandable Appliance & Billing Drawer
            Expanded(
              child: filteredUsers.isEmpty
                  ? Center(
                      child: Text(
                        isPh
                            ? 'Walang nahanap na user sa kategoryang ito.'
                            : 'No users found in this household category.',
                        style: TextStyle(color: hintColor, fontSize: 14),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 120),
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        final tierId = _getUserTier(user);
                        final badgeColor = _tierBadgeColor(tierId);
                        final appliances =
                            (user['appliances'] as List<dynamic>?) ?? [];
                        final double tariffRate =
                            (user['tariff_rate'] as num?)?.toDouble() ?? 12.35;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: surfaceColor.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: textColor.withOpacity(0.08),
                            ),
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            iconColor: AppColors.appYellow,
                            collapsedIconColor: hintColor,
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    user['full_name']?.toString() ??
                                        user['email']?.toString() ??
                                        'User',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: badgeColor.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    _tierDisplayLabel(tierId, isPh),
                                    style: TextStyle(
                                      color: badgeColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${user['email'] ?? ''} • ₱${tariffRate.toStringAsFixed(2)}/kWh • ${appliances.length} ${isPh ? 'gamit' : 'items'}',
                                style: TextStyle(
                                  color: hintColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            children: [
                              Divider(color: hintColor.withOpacity(0.15)),
                              if (appliances.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    isPh
                                        ? 'Wala pang naka-sync na appliances.'
                                        : 'No synced appliances recorded.',
                                    style: TextStyle(
                                      color: hintColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                )
                              else
                                ...appliances.map((app) {
                                  final appName = app['custom_name'] ??
                                      app['appliance_name'] ??
                                      'Appliance';
                                  final watts = app['preset_wattage'] ?? 0;
                                  final qty = app['quantity'] ?? 1;
                                  final hrs = app['user_assigned_hours'] ?? 0;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '$appName (x$qty)',
                                            style: TextStyle(
                                              color: textColor,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${watts}W • ${hrs}h/day',
                                          style: TextStyle(
                                            color: hintColor,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
