import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/labeled_dropdown.dart';
import '../widgets/price_row.dart';

class OtherPropertiesSection extends StatelessWidget {
  final SellPalette palette;

  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final String? categoryChoice; // Garaje, Locuri de veci, Altele
  final ValueChanged<String?> onCategoryChoiceChanged;

  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  final String? rooms; // 1,2,3,4+ (optional use-case)
  final ValueChanged<String?> onRoomsChanged;

  final String? preference; // Barbati, Femei, Studenti, Fara preferinte
  final ValueChanged<String?> onPreferenceChanged;

  const OtherPropertiesSection({
    Key? key,
    required this.palette,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.categoryChoice,
    required this.onCategoryChoiceChanged,
    required this.priceController,
    required this.currency,
    required this.onCurrencyChanged,
    required this.negotiable,
    required this.onNegotiableChanged,
    required this.rooms,
    required this.onRoomsChanged,
    required this.preference,
    required this.onPreferenceChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final categories = const ['Garaje','Locuri de veci','Altele'];
    final roomsOptions = const ['1 cameră','2 camere','3 camere','4 sau mai multe'];
    final preferences = const ['Bărbați','Femei','Studenți','Fără preferințe'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Alte proprietăți', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SegmentedSelector(
          label: 'Tip vânzător*',
          value: sellerType,
          items: const {'PRIVAT':'Privat','FIRMA':'Firmă'},
          onSelect: onSellerTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Alege categoria',
          value: categoryChoice,
          items: categories,
          onChanged: onCategoryChoiceChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        PriceRow(
          controller: priceController,
          currency: currency,
          onCurrencyChanged: onCurrencyChanged,
          negotiable: negotiable,
          onNegotiableChanged: onNegotiableChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Camere',
          value: rooms,
          items: roomsOptions,
          onChanged: onRoomsChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Preferințe',
          value: preference,
          items: preferences,
          onChanged: onPreferenceChanged,
          palette: palette,
        ),
      ],
    );
  }
}


