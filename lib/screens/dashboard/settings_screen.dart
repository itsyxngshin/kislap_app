import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../auth/sign_in_screen.dart';
import '../../services/database_helper.dart';
import '../../widgets/custom_text_field.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/navigation_provider.dart';
import '../admin/admin_dashboard_shell.dart';

typedef PeriodRecord = Map<String, dynamic>;

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _tariffController = TextEditingController();
  String _householdSize = 'Small';

  String _fullName = '';
  String _email = '';
  int _roleId = 1;
  bool _isLoading = true;
  bool _isSaving = false;

  List<PeriodRecord> _periods = [];
  final List<String> _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  final List<String> _monthsPh = [
    'Enero', 'Pebrero', 'Marso', 'Abril', 'Mayo', 'Hunyo',
    'Hulyo', 'Agosto', 'Setyembre', 'Oktubre', 'Nobyembre', 'Disyembre',
  ];
  final List<int> _years = List.generate(
    DateTime.now().year - 2023,
    (index) => 2024 + index,
  ).reversed.toList();

  @override
  void initState() {
    super.initState();
    _loadInitialData(showSpinner: true);
  }

  @override
  void dispose() {
    _budgetController.dispose();
    _tariffController.dispose();
    super.dispose();
  }

  String _normalizeHouseholdSize(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Small';
    final normalized = raw.trim().toLowerCase();
    if (normalized.startsWith('med')) return 'Medium';
    if (normalized.startsWith('large')) return 'Large';
    return 'Small';
  }

  String _getPreviousBillingMonth(bool isPh) {
    final now = DateTime.now();
    int prevMonth = now.month - 1;
    int prevYear = now.year;
    if (prevMonth == 0) {
      prevMonth = 12;
      prevYear--;
    }
    return isPh
        ? '${_monthsPh[prevMonth - 1]} $prevYear'
        : '${_monthsEn[prevMonth - 1]} $prevYear';
  }

  Future<void> _loadInitialData({bool showSpinner = false}) async {
    if (showSpinner && mounted) {
      setState(() => _isLoading = true);
    }

    final db = await DatabaseHelper.instance.database;
    final user = Supabase.instance.client.auth.currentUser;

    double resolvedBudget = 0.0;
    double resolvedTariff = 0.0;
    String resolvedHouseholdSize = _householdSize;

    // 1. Read local SQLite user_settings first (works offline & as fallback)
    try {
      final localSettings = await db.query('user_settings', limit: 1);
      if (localSettings.isNotEmpty) {
        final row = localSettings.first;
        if (row['monthly_budget'] != null) {
          resolvedBudget = (row['monthly_budget'] as num).toDouble();
        }
        if (row['tariff_rate'] != null) {
          resolvedTariff = (row['tariff_rate'] as num).toDouble();
        }
        if (row['household_size'] != null &&
            row['household_size'].toString().trim().isNotEmpty) {
          resolvedHouseholdSize =
              _normalizeHouseholdSize(row['household_size'].toString());
        }
      }
    } catch (e) {
      debugPrint('Failed to read local user_settings: $e');
    }

    // 2. Sync profile & periods from Supabase when authenticated
    if (user == null) {
      _fullName = 'Guest User';
      _email = 'Local Offline Mode';
    } else {
      _email = user.email ?? '';

      String fallbackName = user.userMetadata?['full_name'] as String? ?? '';
      if (fallbackName.isEmpty) fallbackName = _email.split('@').first;
      if (fallbackName.isEmpty) fallbackName = 'User';
      _fullName = fallbackName;

      try {
        final profileData = await Supabase.instance.client
            .from('profiles')
            .select('full_name, monthly_budget, household_size, role_id')
            .eq('id', user.id)
            .maybeSingle();

        if (profileData != null) {
          if (profileData['full_name'] != null &&
              profileData['full_name'].toString().trim().isNotEmpty) {
            _fullName = profileData['full_name'];
          }

          _roleId = profileData['role_id'] as int? ?? 1;

          if (profileData['household_size'] != null &&
              profileData['household_size'].toString().trim().isNotEmpty) {
            resolvedHouseholdSize =
                _normalizeHouseholdSize(profileData['household_size'].toString());
          }

          final double cloudBudget = profileData['monthly_budget'] != null
              ? (profileData['monthly_budget'] as num).toDouble()
              : 0.0;

          if (cloudBudget > 0) {
            resolvedBudget = cloudBudget;

            final existingSettings =
                await db.query('user_settings', where: 'id = 1');
            final PeriodRecord settingsData = {
              'monthly_budget': resolvedBudget,
              'household_size': resolvedHouseholdSize,
              'language': ref.read(settingsProvider).language,
              'theme_mode':
                  ref.read(settingsProvider).themeMode == ThemeMode.dark
                      ? 'dark'
                      : 'light',
            };

            if (existingSettings.isEmpty) {
              settingsData['id'] = 1;
              settingsData['tariff_rate'] = resolvedTariff;
              await db.insert('user_settings', settingsData);
            } else {
              await db.update('user_settings', settingsData, where: 'id = 1');
            }
          }
        }

        final cloudPeriods = await Supabase.instance.client
            .from('recording_periods')
            .select()
            .eq('user_id', user.id)
            .order('period_month', ascending: false);

        if (cloudPeriods.isNotEmpty) {
          Batch batch = db.batch();
          batch.delete('recording_periods');
          for (var p in cloudPeriods) {
            batch.insert('recording_periods', {
              'period_month': p['period_month'],
              'period_name': p['period_name'],
              'start_date': p['start_date'],
              'end_date': p['end_date'],
              'billing_rate': (p['billing_rate'] as num).toDouble(),
            });
          }
          await batch.commit(noResult: true);
        }
      } catch (e) {
        debugPrint('Failed to sync cloud data: $e');
      }
    }

    // 3. Load latest billing rate from recording_periods (with user_settings fallback)
    List<PeriodRecord> periodData = [];
    try {
      periodData =
          await db.query('recording_periods', orderBy: 'period_month DESC');
      if (periodData.isNotEmpty) {
        resolvedTariff = (periodData.first['billing_rate'] as num).toDouble();
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _householdSize = resolvedHouseholdSize;
        _periods = periodData;
        _budgetController.text =
            resolvedBudget > 0 ? resolvedBudget.toStringAsFixed(2) : '';
        _tariffController.text =
            resolvedTariff > 0 ? resolvedTariff.toStringAsFixed(2) : '';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPeriods() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final data =
          await db.query('recording_periods', orderBy: 'period_month DESC');
      if (mounted) setState(() => _periods = data);
    } catch (_) {}
  }

  Future<void> _saveConfiguration() async {
    setState(() => _isSaving = true);
    try {
      final double budget = double.tryParse(_budgetController.text) ?? 0.0;
      final double tariff = double.tryParse(_tariffController.text) ?? 0.0;
      final db = await DatabaseHelper.instance.database;
      final user = Supabase.instance.client.auth.currentUser;
      final isPh = ref.read(settingsProvider).language == 'ph';

      final PeriodRecord settingsData = {
        'monthly_budget': budget,
        'tariff_rate': tariff,
        'household_size': _householdSize,
        'language': isPh ? 'ph' : 'en',
        'theme_mode': ref.read(settingsProvider).themeMode == ThemeMode.dark
            ? 'dark'
            : 'light',
      };

      final localExisting = await db.query('user_settings', where: 'id = 1');
      if (localExisting.isEmpty) {
        settingsData['id'] = 1;
        await db.insert('user_settings', settingsData);
      } else {
        await db.update('user_settings', settingsData, where: 'id = 1');
      }

      final now = DateTime.now();
      int prevMonth = now.month - 1;
      int prevYear = now.year;
      if (prevMonth == 0) {
        prevMonth = 12;
        prevYear--;
      }

      final String paddedMonth = prevMonth.toString().padLeft(2, '0');
      final String periodMonth = '$prevYear-$paddedMonth-01';
      final int lastDay = DateTime(prevYear, prevMonth + 1, 0).day;
      final String endDate = '$prevYear-$paddedMonth-$lastDay';
      final String periodName = _getPreviousBillingMonth(isPh);

      await db.insert(
        'recording_periods',
        {
          'period_month': periodMonth,
          'period_name': periodName,
          'start_date': periodMonth,
          'end_date': endDate,
          'billing_rate': tariff,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      if (user != null) {
        await Supabase.instance.client.from('profiles').update({
          'monthly_budget': budget,
          'household_size': _householdSize,
        }).eq('id', user.id);

        await Supabase.instance.client.from('recording_periods').upsert(
          {
            'user_id': user.id,
            'period_month': periodMonth,
            'period_name': periodName,
            'start_date': periodMonth,
            'end_date': endDate,
            'billing_rate': tariff,
          },
          onConflict: 'user_id, period_month',
        );
      }

      if (mounted) ref.read(inventoryProvider.notifier).build();
      await _loadPeriods();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isPh ? 'Na-save na!' : 'Configuration saved!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: AppColors.adminRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _isLoading = true);
    await Supabase.instance.client.auth.signOut();

    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('user_appliances').catchError((_) => 0);
      await db.delete('user_inventory').catchError((_) => 0);
      await db.delete('recording_periods').catchError((_) => 0);
      await db.delete('user_settings').catchError((_) => 0);
    } catch (e) {
      debugPrint('Error wiping local DB: $e');
    }

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  void _showAddPeriodModal(bool isPh) {
    String selectedMonth = isPh
        ? _monthsPh[DateTime.now().month - 1]
        : _monthsEn[DateTime.now().month - 1];
    int selectedYear = DateTime.now().year;
    final TextEditingController rateController = TextEditingController();

    final surfaceColor = Theme.of(context).colorScheme.surface;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final hintColor = textColor.withOpacity(0.6);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 24,
              ),
              decoration: BoxDecoration(
                color: surfaceColor.withOpacity(0.95),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border:
                    Border.all(color: AppColors.appYellow.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isPh ? 'Itala ang Nakaraang Bill' : 'Log Previous Bill',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: hintColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isPh
                        ? 'I-record ang nakaraang singil para makita ang trend ng iyong paggamit.'
                        : 'Record past billing rates to track your usage history.',
                    style: TextStyle(color: hintColor, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          value: selectedMonth,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: textColor.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          dropdownColor: surfaceColor,
                          items: (isPh ? _monthsPh : _monthsEn)
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(
                                    m,
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setModalState(() => selectedMonth = val!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<int>(
                          value: selectedYear,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: textColor.withOpacity(0.05),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          dropdownColor: surfaceColor,
                          items: _years
                              .map(
                                (y) => DropdownMenuItem(
                                  value: y,
                                  child: Text(
                                    y.toString(),
                                    style: TextStyle(color: textColor),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setModalState(() => selectedYear = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    controller: rateController,
                    hint: 'Utility Rate (₱/kWh)',
                    icon: Icons.bolt,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final rate = double.tryParse(rateController.text);
                        if (rate == null || rate <= 0) return;

                        int monthIndex = (isPh ? _monthsPh : _monthsEn)
                                .indexOf(selectedMonth) +
                            1;
                        String paddedMonth =
                            monthIndex.toString().padLeft(2, '0');
                        String periodMonth = '$selectedYear-$paddedMonth-01';
                        int lastDay =
                            DateTime(selectedYear, monthIndex + 1, 0).day;

                        try {
                          final db = await DatabaseHelper.instance.database;

                          await db.insert(
                            'recording_periods',
                            {
                              'period_month': periodMonth,
                              'period_name': '$selectedMonth $selectedYear',
                              'start_date': periodMonth,
                              'end_date': '$selectedYear-$paddedMonth-$lastDay',
                              'billing_rate': rate,
                            },
                            conflictAlgorithm: ConflictAlgorithm.replace,
                          );

                          final user =
                              Supabase.instance.client.auth.currentUser;
                          if (user != null) {
                            await Supabase.instance.client
                                .from('recording_periods')
                                .upsert(
                              {
                                'user_id': user.id,
                                'period_month': periodMonth,
                                'period_name': '$selectedMonth $selectedYear',
                                'start_date': periodMonth,
                                'end_date':
                                    '$selectedYear-$paddedMonth-$lastDay',
                                'billing_rate': rate,
                              },
                              onConflict: 'user_id, period_month',
                            );
                          }

                          if (mounted) {
                            Navigator.pop(context);
                            _loadPeriods();
                          }
                        } catch (e) {
                          debugPrint('Supabase insert failed: $e');
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.appYellow,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isPh ? 'I-save' : 'Save Period',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Refresh budget & rates whenever the user switches to the Settings tab (Index 4)
    ref.listen(dashboardTabProvider, (previous, next) {
      if (next == 4) {
        _loadInitialData(showSpinner: false);
      }
    });

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.appYellow),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final hintColor = textColor.withOpacity(0.6);
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final Color successColor =
        isDark ? Colors.greenAccent : Colors.green.shade700;

    final isPh = ref.watch(settingsProvider).language == 'ph';
    final devices = ref.watch(inventoryProvider);

    double optimizedDailyKwh = 0.0;
    for (var device in devices) {
      optimizedDailyKwh +=
          ((device.presetWattage * device.quantity) / 1000) *
              device.adjustedHours;
    }
    final double optimizedMonthlyKwh = optimizedDailyKwh * 30;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: AppTheme.globalBackground(context),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              left: 24,
              right: 24,
              top: 20,
              bottom: 120,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPh ? 'Mga Setting' : 'Settings',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 25),

                // 1. Profile Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surfaceColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: textColor.withOpacity(0.05)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(
                          color: AppColors.appYellow.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.appYellow.withOpacity(0.5),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _fullName.isNotEmpty
                                ? _fullName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: AppColors.appYellow,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _fullName,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _email,
                              style: TextStyle(color: hintColor, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),

                // 2. Dynamic Past Month Projection
                if (_periods.isNotEmpty && optimizedMonthlyKwh > 0) ...[
                  Text(
                    isPh
                        ? 'PROYEKSYON BASE SA NAKARAAN'
                        : 'PREVIOUS RATE PROJECTION',
                    style: TextStyle(
                      color: hintColor,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.appYellow.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.appYellow.withOpacity(0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.history_toggle_off,
                              color: AppColors.appYellow,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isPh
                                    ? 'Kung inilapat mo ang halaga mula noong ${_periods.first['period_name']} (₱${(_periods.first['billing_rate'] as num).toStringAsFixed(2)}/kWh) sa iyong kasalukuyang konsumo (${optimizedMonthlyKwh.toStringAsFixed(1)} kWh):'
                                    : 'If you applied your rate from ${_periods.first['period_name']} (₱${(_periods.first['billing_rate'] as num).toStringAsFixed(2)}/kWh) to your current optimized setup (${optimizedMonthlyKwh.toStringAsFixed(1)} kWh):',
                                style: TextStyle(
                                  color: textColor.withOpacity(0.9),
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isPh ? 'Est. na Bayarin' : 'Projected Bill',
                          style: TextStyle(
                            color: AppColors.appYellow.withOpacity(0.8),
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          '₱${(optimizedMonthlyKwh * (_periods.first['billing_rate'] as num).toDouble()).toStringAsFixed(2)}',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 35),
                ],

                // 3. Financial Configuration
                Text(
                  isPh ? 'BATAYANG PINANSYAL' : 'FINANCIAL BASELINE',
                  style: TextStyle(
                    color: hintColor,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surfaceColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: textColor.withOpacity(0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPh ? 'Limitasyon sa Budget' : 'Monthly Budget Limit',
                        style: TextStyle(color: hintColor, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _budgetController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            color: hintColor.withOpacity(0.5),
                            fontWeight: FontWeight.normal,
                          ),
                          prefixText: '₱ ',
                          prefixStyle: TextStyle(color: textColor, fontSize: 18),
                          filled: true,
                          fillColor: surfaceColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.appYellow.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.appYellow.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: AppColors.appYellow,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isPh
                                    ? 'Halaga noong ${_getPreviousBillingMonth(true)}'
                                    : 'Rate from ${_getPreviousBillingMonth(false)}',
                                style: const TextStyle(
                                  color: AppColors.appYellow,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _tariffController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(color: textColor, fontSize: 16),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle:
                              TextStyle(color: hintColor.withOpacity(0.5)),
                          prefixText: '₱ ',
                          suffixText: '/ kWh',
                          suffixStyle: TextStyle(color: hintColor),
                          filled: true,
                          fillColor: surfaceColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),

                // 4. Household Classification (Updated kVA Ranges + Sample Appliance Setups)
                Text(
                  isPh ? 'URI NG BAHAYAN' : 'HOUSEHOLD CLASSIFICATION',
                  style: TextStyle(
                    color: hintColor,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: surfaceColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: textColor.withOpacity(0.05)),
                  ),
                  child: Column(
                    children: [
                      _buildRadioOption(
                        'Small (3 - 9 kVA)',
                        'Small',
                        isPh
                            ? 'Basic na gamit sa bahay: LED lights, electric fans, 1 refrigerator, TV, Wi-Fi router, rice cooker, at hanggang 1 window/inverter AC (0.5–1.0 HP).'
                            : 'Basic residential load: LED lighting, electric fans, 1 refrigerator, TV, Wi-Fi router, rice cooker, and up to 1 window/inverter AC (0.5–1.0 HP).',
                        textColor,
                        hintColor,
                      ),
                      _buildRadioOption(
                        'Medium (10 - 24 kVA)',
                        'Medium',
                        isPh
                            ? 'Multi-room na bahay: 2–3 inverter/split AC (1.0–1.5 HP), refrigerator, washing machine, microwave, induction cooker, TV/gaming setup, at 1 single-point water heater.'
                            : 'Standard multi-room home: 2–3 inverter/split ACs (1.0–1.5 HP), refrigerator, washing machine, microwave, induction cooker, entertainment setup, and 1 single-point water heater.',
                        textColor,
                        hintColor,
                      ),
                      _buildRadioOption(
                        'Large (25 - 75 kVA)',
                        'Large',
                        isPh
                            ? 'Malaking konsumo: Maraming split-type AC (1.5–2.0 HP), multipoint/pump water heater, built-in oven at induction cooktop, clothes dryer, water pump, at home EV charger.'
                            : 'High-demand residence: Multiple split-type ACs (1.5–2.0 HP), multipoint/pump water heaters, built-in electric oven & induction cooktop, clothes dryer, water pump, and home EV charger.',
                        textColor,
                        hintColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // PEC 2017 List of Appliance Ratings Reference Note
                _buildPecReferenceCard(surfaceColor, textColor, hintColor, isPh),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveConfiguration,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.orange.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isPh ? 'I-save' : 'Save Configuration',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),

                // 5. Billing History
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isPh ? 'KASAYSAYAN NG BILL' : 'BILLING HISTORY',
                      style: TextStyle(
                        color: hintColor,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showAddPeriodModal(isPh),
                      icon: const Icon(
                        Icons.add,
                        color: AppColors.appYellow,
                        size: 16,
                      ),
                      label: Text(
                        isPh ? 'Magdagdag ng Buwan' : 'Add Month',
                        style: const TextStyle(
                          color: AppColors.appYellow,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_periods.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: surfaceColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      isPh
                          ? 'Wala pang naitalang nakaraang bill.'
                          : 'No past billing periods recorded.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: hintColor, fontSize: 14),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _periods.length,
                    itemBuilder: (context, index) {
                      final period = _periods[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceColor.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: textColor.withOpacity(0.05)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  period['period_name'],
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isPh ? 'Naitalang halaga' : 'Rate recorded',
                                  style:
                                      TextStyle(color: hintColor, fontSize: 11),
                                ),
                              ],
                            ),
                            Text(
                              '₱${(period['billing_rate'] as num).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: successColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 40),

                // 6. Language & Theme Toggles
                Text(
                  isPh ? 'WIKA' : 'LANGUAGE',
                  style: TextStyle(
                    color: hintColor,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: surfaceColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: textColor.withOpacity(0.05)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: ref.watch(settingsProvider).language,
                      isExpanded: true,
                      dropdownColor: surfaceColor,
                      icon: Icon(Icons.language, color: hintColor),
                      items: [
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(
                            'English',
                            style: TextStyle(color: textColor),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'ph',
                          child: Text(
                            'Filipino (Tagalog)',
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(settingsProvider.notifier).setLanguage(val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                Text(
                  isPh ? 'HITSURA' : 'APPEARANCE',
                  style: TextStyle(
                    color: hintColor,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: surfaceColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: textColor.withOpacity(0.05)),
                  ),
                  child: _buildSwitchOption(
                    title: isPh ? 'Madilim na Mode' : 'Dark Mode',
                    icon: ref.watch(settingsProvider).themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    value:
                        ref.watch(settingsProvider).themeMode == ThemeMode.dark,
                    textColor: textColor,
                    onChanged: (isDarkMode) => ref
                        .read(settingsProvider.notifier)
                        .toggleTheme(isDarkMode),
                  ),
                ),
                const SizedBox(height: 40),

                // 7. Administration (Conditional)
                if (_roleId == 2) ...[
                  Text(
                    isPh ? 'ADMINISTRASYON' : 'ADMINISTRATION',
                    style: TextStyle(
                      color: hintColor,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardShell(),
                        ),
                      ),
                      icon: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                      ),
                      label: Text(
                        isPh
                            ? 'Pumunta sa Admin Panel'
                            : 'Switch to Admin Panel',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.adminRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],

                // 8. Account Actions
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _email == 'Offline Mode' ||
                            _email == 'Local Offline Mode'
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignInScreen(),
                              ),
                            )
                        : _signOut,
                    icon: Icon(
                      _email == 'Offline Mode' || _email == 'Local Offline Mode'
                          ? Icons.cloud_upload_outlined
                          : Icons.logout,
                      color: hintColor,
                    ),
                    label: Text(
                      _email == 'Offline Mode' || _email == 'Local Offline Mode'
                          ? (isPh
                              ? 'Mag-sign in upang I-sync'
                              : 'Sign in to Sync')
                          : (isPh ? 'Mag-log out' : 'Sign out'),
                      style: TextStyle(color: hintColor, fontSize: 15),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: hintColor.withOpacity(0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPecReferenceCard(
    Color surfaceColor,
    Color textColor,
    Color hintColor,
    bool isPh,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor.withOpacity(0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.appYellow.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_outlined,
            color: AppColors.appYellow,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPh
                      ? 'Batayan ng Datos: PEC 2017'
                      : 'Standard Reference: PEC 2017',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isPh
                      ? 'Ang mga preset wattage, range slider, at kVA classification ng mga gamit sa app na ito ay nakabatay sa Philippine Electrical Code (PEC) 2017 List of Appliance Ratings.'
                      : 'Appliance wattage presets, operating ranges, and household kVA classifications provided in this app are based on the Philippine Electrical Code (PEC) 2017 List of Appliance Ratings.',
                  style: TextStyle(
                    color: hintColor,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(
    String title,
    String value,
    String description,
    Color textColor,
    Color hintColor,
  ) {
    bool isSelected = _householdSize == value;
    return GestureDetector(
      onTap: () => setState(() => _householdSize = value),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? textColor.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.appYellow.withOpacity(0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.appYellow : hintColor,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? textColor : hintColor,
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.subdirectory_arrow_right_rounded,
                          size: 15,
                          color: isSelected ? AppColors.appYellow : hintColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          description,
                          style: TextStyle(
                            color: hintColor,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchOption({
    required String title,
    IconData? icon,
    required bool value,
    required Color textColor,
    required Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.appYellow, size: 20),
                const SizedBox(width: 12),
              ],
              Text(title, style: TextStyle(color: textColor, fontSize: 14)),
            ],
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.appYellow,
            inactiveThumbColor: textColor.withOpacity(0.5),
            inactiveTrackColor: textColor.withOpacity(0.1),
          ),
        ],
      ),
    );
  }
}
