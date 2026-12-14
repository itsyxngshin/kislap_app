import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../providers/settings_provider.dart';
import '../../models/household_characteristics.dart';

typedef UserRecord = Map<String, dynamic>;

class AdminUsersScreen extends ConsumerStatefulWidget {
  /// Optional pre-loaded user records. When omitted (e.g., `const AdminUsersScreen()`),
  /// the screen automatically fetches users and their appliances from Supabase.
  final List<UserRecord>? users;

  const AdminUsersScreen({
    super.key,
    this.users,
  });

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _selectedCategory = 'all'; // 'all', 'small', 'medium', 'large'
  String _searchQuery = '';
  List<UserRecord> _fetchedUsers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.users == null) {
      _fetchUsersFromSupabase();
    }
  }

  Future<void> _fetchUsersFromSupabase() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final profilesResponse = await supabase.from('profiles').select();
      final appliancesResponse = await supabase.from('appliances').select();

      final Map<String, List<UserRecord>> appliancesByUser = {};
      for (final rawApp in appliancesResponse) {
        final app = Map<String, dynamic>.from(rawApp as Map);
        final userId = app['user_id']?.toString() ?? '';
        if (userId.isNotEmpty) {
          appliancesByUser.putIfAbsent(userId, () => []).add(app);
        }
      }

      final List<UserRecord> combined = [];
      for (final rawProfile in profilesResponse) {
        final profile = Map<String, dynamic>.from(rawProfile as Map);
        final id = profile['id']?.toString() ?? '';
        profile['appliances'] = appliancesByUser[id] ?? <UserRecord>[];
        combined.add(profile);
      }

      if (mounted) {
        setState(() {
          _fetchedUsers = combined;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('AdminUsersScreen fetch error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getUserTier(UserRecord user) {
    return classifyHouseholdSize(
      savedCategory: user['household_size']?.toString() ??
          user['household_category']?.toString(),
      kvaRating: (user['household_kva'] as num?)?.toDouble() ??
          (user['total_kva'] as num?)?.toDouble(),
    );
  }

  String _tierDisplayLabel(String tierId) {
    switch (tierId) {
      case 'small':
        return 'Small (3–9 kVA)';
      case 'medium':
        return 'Medium (10–24 kVA)';
      case 'large':
        return 'Large (25–75 kVA)';
      default:
        return 'All';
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
    final canPop = Navigator.canPop(context);

    final List<UserRecord> activeUsers = widget.users ?? _fetchedUsers;

    final int allCount = activeUsers.length;
    final int smallCount =
        activeUsers.where((u) => _getUserTier(u) == 'small').length;
    final int mediumCount =
        activeUsers.where((u) => _getUserTier(u) == 'medium').length;
    final int largeCount =
        activeUsers.where((u) => _getUserTier(u) == 'large').length;

    final filteredUsers = activeUsers.where((user) {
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

    return Container(
      decoration: AppTheme.globalBackground(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: canPop
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                iconTheme: IconThemeData(color: textColor),
                title: Text(
                  isPh ? 'Mga Nakarehistrong User' : 'Registered Users',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              )
            : null,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(24, canPop ? 8 : 20, 24, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!canPop) ...[
                      Text(
                        isPh ? 'Mga Nakarehistrong User' : 'Registered Users',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: isPh
                            ? 'Maghanap ng pangalan o email...'
                            : 'Search user name or email...',
                        hintStyle: TextStyle(color: hintColor, fontSize: 13),
                        prefixIcon:
                            Icon(Icons.search, color: hintColor, size: 20),
                        filled: true,
                        fillColor: surfaceColor.withOpacity(0.5),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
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
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.appYellow,
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: widget.users == null
                            ? _fetchUsersFromSupabase
                            : () async {},
                        color: AppColors.appYellow,
                        child: filteredUsers.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  const SizedBox(height: 120),
                                  Center(
                                    child: Text(
                                      isPh
                                          ? 'Walang nahanap na user sa kategoryang ito.'
                                          : 'No users found in this household category.',
                                      style: TextStyle(
                                        color: hintColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding:
                                    const EdgeInsets.fromLTRB(24, 4, 24, 120),
                                itemCount: filteredUsers.length,
                                itemBuilder: (context, index) {
                                  final user = filteredUsers[index];
                                  final tierId = _getUserTier(user);
                                  final badgeColor = _tierBadgeColor(tierId);
                                  final appliances =
                                      (user['appliances'] as List<dynamic>?) ??
                                          [];
                                  final double tariffRate =
                                      (user['tariff_rate'] as num?)
                                              ?.toDouble() ??
                                          12.35;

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
                                      childrenPadding:
                                          const EdgeInsets.fromLTRB(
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
                                              color:
                                                  badgeColor.withOpacity(0.18),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: badgeColor
                                                    .withOpacity(0.5),
                                              ),
                                            ),
                                            child: Text(
                                              _tierDisplayLabel(tierId),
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
                                        Divider(
                                          color: hintColor.withOpacity(0.15),
                                        ),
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
                                          ...appliances.map((rawApp) {
                                            final app =
                                                Map<String, dynamic>.from(
                                                    rawApp as Map);
                                            final appName = app['name'] ??
                                                app['custom_name'] ??
                                                app['appliance_name'] ??
                                                'Appliance';
                                            final watts = app['watts'] ??
                                                app['preset_wattage'] ??
                                                0;
                                            final qty = app['quantity'] ?? 1;
                                            final hrs =
                                                app['hours_per_day'] ??
                                                    app['user_assigned_hours'] ??
                                                    0;
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 4,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
