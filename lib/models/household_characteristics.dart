import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class HouseholdTier {
  final String id; // 'small', 'medium', 'large'
  final String labelEn;
  final String labelPh;
  final String kvaRange;
  final double minKva;
  final double maxKva;
  final String sampleSetupEn;
  final String sampleSetupPh;

  const HouseholdTier({
    required this.id,
    required this.labelEn,
    required this.labelPh,
    required this.kvaRange,
    required this.minKva,
    required this.maxKva,
    required this.sampleSetupEn,
    required this.sampleSetupPh,
  });
}

const List<HouseholdTier> householdTiers = [
  HouseholdTier(
    id: 'small',
    labelEn: 'Small Household',
    labelPh: 'Maliit na Tahanan',
    kvaRange: '3 – 9 kVA',
    minKva: 3.0,
    maxKva: 9.0,
    sampleSetupEn:
        'Basic residential load: LED lighting, electric fans, 1 refrigerator, TV, Wi-Fi router, rice cooker, and up to 1 window/inverter AC (0.5–1.0 HP).',
    sampleSetupPh:
        'Karaniwang gamit: LED lights, electric fans, 1 refrigerator, TV, Wi-Fi router, rice cooker, at hanggang 1 window/inverter AC (0.5–1.0 HP).',
  ),
  HouseholdTier(
    id: 'medium',
    labelEn: 'Medium Household',
    labelPh: 'Katamtamang Tahanan',
    kvaRange: '10 – 24 kVA',
    minKva: 10.0,
    maxKva: 24.0,
    sampleSetupEn:
        'Standard multi-room home: 2–3 inverter/split ACs (1.0–1.5 HP), refrigerator, washing machine, microwave, induction cooker, entertainment setup, and 1 single-point water heater.',
    sampleSetupPh:
        'Multi-room na bahay: 2–3 inverter/split AC (1.0–1.5 HP), refrigerator, washing machine, microwave, induction cooker, TV/gaming setup, at 1 single-point water heater.',
  ),
  HouseholdTier(
    id: 'large',
    labelEn: 'Large Household',
    labelPh: 'Malaking Tahanan',
    kvaRange: '25 – 75 kVA',
    minKva: 25.0,
    maxKva: 75.0,
    sampleSetupEn:
        'High-demand residence: Multiple split-type ACs (1.5–2.0 HP), multipoint/pump water heaters, built-in electric oven & induction cooktop, clothes dryer, water pump, and home EV charger.',
    sampleSetupPh:
        'Malaking konsumo: Maraming split-type AC (1.5–2.0 HP), multipoint/pump water heater, built-in oven at induction cooktop, clothes dryer, water pump, at home EV charger.',
  ),
];

/// Classifies a user into 'small', 'medium', or 'large' based on saved category or kVA rating.
String classifyHouseholdSize({String? savedCategory, double? kvaRating}) {
  if (savedCategory != null && savedCategory.trim().isNotEmpty) {
    final normalized = savedCategory.trim().toLowerCase();
    if (normalized.contains('small')) return 'small';
    if (normalized.contains('med')) return 'medium';
    if (normalized.contains('large')) return 'large';
  }
  final kva = kvaRating ?? 3.0;
  if (kva <= 9.0) return 'small';
  if (kva <= 24.0) return 'medium';
  return 'large';
}

/// Reusable Household Characteristics Selector (for Onboarding & Settings)
class HouseholdCharacteristicsSelector extends StatelessWidget {
  final String selectedTierId; // 'small', 'medium', or 'large'
  final bool isPh;
  final ValueChanged<HouseholdTier> onSelected;

  const HouseholdCharacteristicsSelector({
    super.key,
    required this.selectedTierId,
    required this.isPh,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: householdTiers.map((tier) {
        final isSelected = tier.id == selectedTierId.toLowerCase();
        return GestureDetector(
          onTap: () => onSelected(tier),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.appYellow.withOpacity(0.14)
                  : surfaceColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppColors.appYellow
                    : textColor.withOpacity(0.1),
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: isSelected
                          ? AppColors.appYellow
                          : textColor.withOpacity(0.5),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isPh ? tier.labelPh : tier.labelEn,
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
                        color: isSelected
                            ? AppColors.appYellow
                            : textColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tier.kvaRange,
                        style: TextStyle(
                          color: isSelected ? Colors.black87 : textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.subdirectory_arrow_right_rounded,
                        size: 16,
                        color: isSelected
                            ? AppColors.appYellow
                            : textColor.withOpacity(0.55),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isPh ? tier.sampleSetupPh : tier.sampleSetupEn,
                        style: TextStyle(
                          color: textColor.withOpacity(0.75),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// PEC 2017 Reference Note Card (Place in Settings Tab & optionally Devices Tab)
class PecReferenceNoteCard extends StatelessWidget {
  final bool isPh;

  const PecReferenceNoteCard({super.key, required this.isPh});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final surfaceColor = Theme.of(context).colorScheme.surface;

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
                      ? 'Ang mga preset wattage, range slider, at kVA classification ng mga gamit ay nakabatay sa Philippine Electrical Code (PEC) 2017 List of Appliance Ratings.'
                      : 'Appliance wattage presets, operating ranges, and household kVA classifications are based on the Philippine Electrical Code (PEC) 2017 List of Appliance Ratings.',
                  style: TextStyle(
                    color: textColor.withOpacity(0.75),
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
}
