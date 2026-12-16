import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sqflite/sqflite.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../services/database_helper.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/settings_provider.dart';

typedef PresetRecord = Map<String, dynamic>;

enum ApplianceInputMode { preset, slider, free }

class AddDeviceScreen extends ConsumerStatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  ConsumerState<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends ConsumerState<AddDeviceScreen> {
  final TextEditingController _customNameController = TextEditingController();
  final TextEditingController _customWattageController = TextEditingController();

  ApplianceInputMode _currentMode = ApplianceInputMode.preset;
  PresetRecord? _selectedPreset;

  List<PresetRecord> _presets = [];
  List<String> _categories = [];
  String? _selectedCategory;

  bool _isLoading = true;
  bool _isSaving = false;
  int _quantity = 1;
  double _sliderWattage = 0.0;
  double _minSliderWattage = 0.0;
  double _maxSliderWattage = 2000.0;

  int _selectedHours = 1;
  int _selectedMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadPresets();
  }

  @override
  void dispose() {
    _customNameController.dispose();
    _customWattageController.dispose();
    super.dispose();
  }

  Future<void> _loadPresets() async {
    List<PresetRecord> finalData = [];

    try {
      final supabaseData = await Supabase.instance.client
          .from('appliance_presets')
          .select('*')
          .order('category', ascending: true)
          .order('appliance_name', ascending: true);

      if (supabaseData.isNotEmpty) {
        finalData = List<PresetRecord>.from(supabaseData);
        final db = await DatabaseHelper.instance.database;
        Batch batch = db.batch();
        batch.delete('appliance_presets');

        for (var preset in finalData) {
          batch.insert('appliance_presets', {
            'id': preset['id'],
            'category': preset['category'],
            'appliance_name': preset['appliance_name'],
            'preset_wattage': (preset['preset_wattage'] as num).toDouble(),
            'min_wattage': preset.containsKey('min_wattage') && preset['min_wattage'] != null
                ? (preset['min_wattage'] as num).toDouble()
                : (preset['preset_wattage'] as num).toDouble(),
            'max_wattage': preset.containsKey('max_wattage') && preset['max_wattage'] != null
                ? (preset['max_wattage'] as num).toDouble()
                : (preset['preset_wattage'] as num).toDouble(),
          });
        }
        await batch.commit(noResult: true);
      } else {
        throw 'Supabase catalog is empty.';
      }
    } catch (e) {
      try {
        final db = await DatabaseHelper.instance.database;
        final localData = await db.query('appliance_presets', orderBy: 'category, appliance_name');
        if (localData.isNotEmpty) finalData = List<PresetRecord>.from(localData);
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _presets = finalData;
        _categories = finalData.map((p) => p['category'] as String).toSet().toList();
        if (_categories.isNotEmpty && _selectedCategory == null) {
          _selectedCategory = _categories.first;
        }
        _isLoading = false;
      });
    }
  }

  void _onPresetSelected(PresetRecord? preset) {
    setState(() {
      _selectedPreset = preset;
      if (preset != null) {
        if (_customNameController.text.isEmpty) {
          _customNameController.text = preset['appliance_name'];
        }
        final double baseWattage = (preset['preset_wattage'] as num).toDouble();
        final double rawMin = preset.containsKey('min_wattage') && preset['min_wattage'] != null
            ? (preset['min_wattage'] as num).toDouble()
            : 0.0;
        final double rawMax = preset.containsKey('max_wattage') && preset['max_wattage'] != null
            ? (preset['max_wattage'] as num).toDouble()
            : baseWattage * 2.0;

        _minSliderWattage = rawMin <= rawMax ? rawMin : 0.0;
        _maxSliderWattage = rawMax >= _minSliderWattage ? rawMax : _minSliderWattage;
        _sliderWattage = baseWattage.clamp(_minSliderWattage, _maxSliderWattage);
      }
    });
  }

  void _showTimePicker() {
    final isPh = ref.read(settingsProvider).language == 'ph';
    final textColor = Theme.of(context).colorScheme.onSurface;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext builder) {
        return SizedBox(
          height: 280,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  isPh ? 'Piliin ang Oras' : 'Select Usage Duration',
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Expanded(
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      pickerTextStyle: TextStyle(color: textColor, fontSize: 20),
                    ),
                  ),
                  child: CupertinoTimerPicker(
                    mode: CupertinoTimerPickerMode.hm,
                    initialTimerDuration: Duration(hours: _selectedHours, minutes: _selectedMinutes),
                    onTimerDurationChanged: (Duration newDuration) {
                      setState(() {
                        _selectedHours = newDuration.inHours;
                        _selectedMinutes = newDuration.inMinutes % 60;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveDevice() async {
    final isPh = ref.read(settingsProvider).language == 'ph';

    if (_currentMode != ApplianceInputMode.free && _selectedPreset == null) {
      _showError(isPh ? 'Pumili ng gamit mula sa listahan.' : 'Please select an appliance from the catalog.');
      return;
    }
    if (_currentMode == ApplianceInputMode.free && _customWattageController.text.trim().isEmpty) {
      _showError(isPh ? 'Ilagay ang iyong custom na wattage.' : 'Please enter a custom wattage.');
      return;
    }
    if (_customNameController.text.trim().isEmpty) {
      _showError(isPh ? 'Magbigay ng pangalan ng gamit.' : 'Please provide an identifier name.');
      return;
    }

    final double finalHours = _selectedHours + (_selectedMinutes / 60.0);

    if (finalHours <= 0 || finalHours > 24) {
      _showError(isPh ? 'Ang oras ay dapat higit sa 0 at hindi lalampas ng 24.' : 'Duration must be greater than 0 and max 24 hours.');
      return;
    }

    double finalWattage = 0.0;
    int? presetId;

    switch (_currentMode) {
      case ApplianceInputMode.preset:
        finalWattage = (_selectedPreset!['preset_wattage'] as num).toDouble();
        presetId = _selectedPreset!['id'];
        break;
      case ApplianceInputMode.slider:
        finalWattage = _sliderWattage;
        presetId = _selectedPreset!['id'];
        break;
      case ApplianceInputMode.free:
        finalWattage = double.tryParse(_customWattageController.text) ?? 0.0;
        presetId = null;
        break;
    }

    if (finalWattage <= 0) {
      _showError(isPh ? 'Ang wattage ay dapat higit sa 0.' : 'Wattage must be greater than 0.');
      return;
    }

    final String baseName = _customNameController.text.trim();

    // INTERCEPT: If Quantity > 1, prompt the user on how they want it saved
    if (_quantity > 1) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text(isPh ? 'Paano I-record?' : 'How to Record?', style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(
            isPh
                ? 'Mayroon kang $_quantity na $baseName. Gusto mo ba itong i-record bilang isang grupo o hiwa-hiwalay?'
                : 'You are adding $_quantity units of $baseName. Do you want to group them together or track them separately?',
            style: TextStyle(height: 1.4, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _performSave(separated: true, presetId: presetId, baseName: baseName, finalHours: finalHours, finalWattage: finalWattage);
              },
              child: Text(isPh ? 'Hiwa-hiwalay' : 'Separately', style: const TextStyle(color: Colors.grey)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _performSave(separated: false, presetId: presetId, baseName: baseName, finalHours: finalHours, finalWattage: finalWattage);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.appYellow, foregroundColor: Colors.black87),
              child: Text(isPh ? 'Isang Grupo' : 'Grouped', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else {
      _performSave(separated: false, presetId: presetId, baseName: baseName, finalHours: finalHours, finalWattage: finalWattage);
    }
  }

  Future<void> _performSave({
    required bool separated,
    required int? presetId,
    required String baseName,
    required double finalHours,
    required double finalWattage,
  }) async {
    setState(() => _isSaving = true);
    final isPh = ref.read(settingsProvider).language == 'ph';

    try {
      final inventoryNotifier = ref.read(inventoryProvider.notifier);

      if (separated) {
        // Option 1: Multiple rows, 1 quantity each
        for (int i = 0; i < _quantity; i++) {
          String displayName = '$baseName (#${i + 1})';
          await inventoryNotifier.addAppliance(
            presetId: presetId ?? 9999,
            customName: displayName,
            category: _selectedCategory ?? 'Custom',
            defaultHours: finalHours,
            wattage: finalWattage,
            quantity: 1,
          );
        }
      } else {
        // Option 2: Single row, combined quantity
        await inventoryNotifier.addAppliance(
          presetId: presetId ?? 9999,
          customName: baseName,
          category: _selectedCategory ?? 'Custom',
          defaultHours: finalHours,
          wattage: finalWattage,
          quantity: _quantity,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isPh
                  ? 'Matagumpay na naidagdag ang $_quantity na gamit!'
                  : '$_quantity device(s) added successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) _showError(isPh ? 'May error sa pagdagdag ng gamit: $e' : 'Error adding device: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: AppColors.adminRed));
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final hintColor = textColor.withOpacity(0.6);
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final isPh = ref.watch(settingsProvider).language == 'ph';

    if (_isLoading) {
      return const Scaffold(backgroundColor: Colors.transparent, body: Center(child: CircularProgressIndicator(color: AppColors.appYellow)));
    }

    final filteredPresets = _presets.where((p) => p['category'] == _selectedCategory).toList();

    double currentPreviewWattage = 0.0;
    if (_currentMode == ApplianceInputMode.preset && _selectedPreset != null) {
      currentPreviewWattage = (_selectedPreset!['preset_wattage'] as num).toDouble();
    } else if (_currentMode == ApplianceInputMode.slider) {
      currentPreviewWattage = _sliderWattage;
    } else if (_currentMode == ApplianceInputMode.free) {
      currentPreviewWattage = double.tryParse(_customWattageController.text) ?? 0.0;
    }

    double h = _selectedHours + (_selectedMinutes / 60.0);
    double dailyKwh = (currentPreviewWattage * _quantity * h) / 1000;
    final bool isFixedRange = _minSliderWattage >= _maxSliderWattage;

    return Container(
      decoration: AppTheme.globalBackground(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(icon: Icon(Icons.close, color: textColor), onPressed: () => Navigator.pop(context)),
          title: Text(
            isPh ? 'Magdagdag ng Gamit' : 'Add Appliance',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18, height: 1.2),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: surfaceColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.appYellow.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    _buildModeTab(isPh ? 'Nakatakda' : 'Preset', ApplianceInputMode.preset, textColor),
                    _buildModeTab(isPh ? 'I-slide' : 'Range Slider', ApplianceInputMode.slider, textColor),
                    _buildModeTab(isPh ? 'Sarili' : 'Custom', ApplianceInputMode.free, textColor),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // PEC 2017 List of Appliance Ratings Disclaimer Banner
              _buildPecDisclaimerBanner(surfaceColor, textColor, hintColor, isPh),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: surfaceColor.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.appYellow.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_currentMode != ApplianceInputMode.free) ...[
                      _buildSectionTitle(isPh ? '1. KATEGORYA' : '1. CATEGORY'),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        decoration: _inputDecoration(surfaceColor, hintColor, Icons.grid_view),
                        dropdownColor: surfaceColor,
                        hint: Text(isPh ? 'Pumili ng kategorya...' : 'Select a category...', style: TextStyle(color: hintColor, fontSize: 13)),
                        value: _selectedCategory,
                        isExpanded: true,
                        items: _categories
                            .map((cat) => DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(cat, style: TextStyle(color: textColor, fontSize: 14), overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategory = val;
                            _selectedPreset = null;
                            _customNameController.clear();
                          });
                        },
                      ),
                      const SizedBox(height: 25),

                      _buildSectionTitle(isPh ? '2. URI NG GAMIT (PEC 2017)' : '2. APPLIANCE TYPE (PEC 2017)'),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<PresetRecord>(
                        decoration: _inputDecoration(surfaceColor, hintColor, Icons.category_outlined),
                        dropdownColor: surfaceColor,
                        hint: Text(isPh ? 'Pumili sa listahan...' : 'Select from catalog...', style: TextStyle(color: hintColor, fontSize: 13)),
                        value: _selectedPreset,
                        isExpanded: true,
                        items: filteredPresets
                            .map((preset) => DropdownMenuItem<PresetRecord>(
                                  value: preset,
                                  child: Text(
                                    '${preset['appliance_name']} (${preset['preset_wattage']}W)',
                                    style: TextStyle(color: textColor, fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: _onPresetSelected,
                      ),
                      const SizedBox(height: 25),
                    ],

                    if (_currentMode == ApplianceInputMode.preset && _selectedPreset != null) ...[
                      _buildSectionTitle(isPh ? 'NAKATAKDANG WATTAGE' : 'FIXED PRESET WATTAGE'),
                      const SizedBox(height: 10),
                      Text('${_selectedPreset!['preset_wattage']} Watts', style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 25),
                    ],

                    if (_currentMode == ApplianceInputMode.slider && _selectedPreset != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSectionTitle(isPh ? 'AYUSIN ANG WATTAGE' : 'ADJUST WATTAGE'),
                          Text('${_sliderWattage.toStringAsFixed(0)} W', style: const TextStyle(color: AppColors.appYellow, fontWeight: FontWeight.bold, fontSize: 18)),
                        ],
                      ),
                      Slider(
                        value: _sliderWattage,
                        min: _minSliderWattage,
                        max: isFixedRange ? _minSliderWattage + 1.0 : _maxSliderWattage,
                        activeColor: AppColors.appYellow,
                        inactiveColor: hintColor.withOpacity(0.2),
                        onChanged: isFixedRange ? null : (val) => setState(() => _sliderWattage = val),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Min: ${_minSliderWattage.toStringAsFixed(0)}W', style: TextStyle(color: hintColor, fontSize: 12)),
                          Text('Max: ${_maxSliderWattage.toStringAsFixed(0)}W', style: TextStyle(color: hintColor, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 25),
                    ],

                    if (_currentMode == ApplianceInputMode.free) ...[
                      _buildSectionTitle(isPh ? 'SARILING WATTAGE' : 'CUSTOM WATTAGE'),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _customWattageController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                        decoration: _inputDecoration(surfaceColor, hintColor, Icons.bolt).copyWith(
                          hintText: isPh ? 'Halimbawa, 450' : 'e.g., 450',
                          suffixText: 'Watts',
                          suffixStyle: TextStyle(color: hintColor),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 25),
                    ],

                    _buildSectionTitle(isPh ? 'PANGALAN NG GAMIT' : 'IDENTIFIER (NAME)'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _customNameController,
                      style: TextStyle(color: textColor, fontSize: 16),
                      decoration: _inputDecoration(surfaceColor, hintColor, Icons.label_outline).copyWith(
                        hintText: isPh ? 'Halimbawa, AC sa Kwarto' : 'e.g., Master Bedroom AC',
                      ),
                    ),
                    const SizedBox(height: 25),

                    _buildSectionTitle(isPh ? 'BILANG' : 'QUANTITY'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildQtyButton(Icons.remove, () => setState(() { if (_quantity > 1) _quantity--; })),
                        Expanded(
                          child: Text(
                            '$_quantity',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
                        _buildQtyButton(Icons.add, () => setState(() => _quantity++)),
                      ],
                    ),
                    const SizedBox(height: 25),

                    _buildSectionTitle(isPh ? 'ORAS KADA ARAW' : 'BASELINE USAGE (HOURS/DAY)'),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _showTimePicker,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(color: surfaceColor.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            const Icon(Icons.schedule, color: Colors.greenAccent),
                            const SizedBox(width: 12),
                            Text(
                              isPh ? '$_selectedHours oras $_selectedMinutes min' : '$_selectedHours hrs $_selectedMinutes mins',
                              style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const Spacer(),
                            Icon(Icons.unfold_more, color: hintColor),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isPh ? 'Tinatayang Konsumo' : 'Estimated Consumption', style: TextStyle(color: hintColor, fontSize: 12)),
                        Text(
                          isPh
                              ? '(${currentPreviewWattage.toStringAsFixed(0)}W × $_quantity piraso × ${h.toStringAsFixed(1)}h)'
                              : '(${currentPreviewWattage.toStringAsFixed(0)}W × $_quantity units × ${h.toStringAsFixed(1)}h)',
                          style: TextStyle(color: hintColor, fontSize: 10),
                        ),
                      ],
                    ),
                    Text('${dailyKwh.toStringAsFixed(2)} kWh/day', style: const TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _saveDevice,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 5,
                  ),
                  child: _isSaving
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(
                          isPh ? 'Idagdag sa Imbentaryo' : 'Add to Inventory',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPecDisclaimerBanner(
    Color surfaceColor,
    Color textColor,
    Color hintColor,
    bool isPh,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surfaceColor.withOpacity(0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.appYellow.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.appYellow,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isPh
                  ? 'Paalala: Ang mga preset wattage at range slider sa app na ito ay nakabatay sa Philippine Electrical Code (PEC) 2017 List of Appliance Ratings.'
                  : 'Note: Preset wattages and operating ranges provided in this app are based on the Philippine Electrical Code (PEC) 2017 List of Appliance Ratings.',
              style: TextStyle(
                color: hintColor,
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab(String label, ApplianceInputMode mode, Color textColor) {
    bool isSelected = _currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentMode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: isSelected ? AppColors.appYellow : Colors.transparent, borderRadius: BorderRadius.circular(10)),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.black87 : textColor,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(color: AppColors.appYellow, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2));
  }

  Widget _buildQtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.appYellow.withOpacity(0.3)),
        ),
        child: Icon(icon, color: AppColors.appYellow),
      ),
    );
  }

  InputDecoration _inputDecoration(Color surfaceColor, Color hintColor, IconData icon, {Color? iconColor}) {
    return InputDecoration(
      filled: true,
      fillColor: surfaceColor.withOpacity(0.8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      prefixIcon: Icon(icon, color: iconColor ?? hintColor),
      hintStyle: TextStyle(color: hintColor, fontSize: 14),
    );
  }
}
