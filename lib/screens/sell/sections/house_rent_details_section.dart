import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/labeled_dropdown.dart';
import '../widgets/price_row.dart';

class HouseRentDetailsSection extends StatelessWidget {
  final SellPalette palette;
  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final String? rooms;
  final ValueChanged<String?> onRoomsChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;

  final TextEditingController usableAreaController;

  final String? additionalInfo; // pivnita, mansarda, etc.
  final ValueChanged<String?> onAdditionalInfoChanged;

  final TextEditingController landAreaController;

  final String? heatingType;
  final ValueChanged<String?> onHeatingTypeChanged;

  const HouseRentDetailsSection({
    Key? key,
    required this.palette,
    required this.priceController,
    required this.currency,
    required this.onCurrencyChanged,
    required this.negotiable,
    required this.onNegotiableChanged,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.rooms,
    required this.onRoomsChanged,
    required this.transactionType,
    required this.onTransactionChanged,
    required this.usableAreaController,
    required this.additionalInfo,
    required this.onAdditionalInfoChanged,
    required this.landAreaController,
    required this.heatingType,
    required this.onHeatingTypeChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final roomsOptions = const ['1 cameră','2 camere','3 camere','4 sau mai multe'];
    final additional = const ['pivnita','mansarda','garaj','piscina','aer conditionat'];
    final heating = const ['centrala de gaz','centrala pe carbune','biomasa','pompa de caldura','panouri de caldura','panouri solare','sistem geotermal'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalii casă (închiriere)', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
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
          label: 'Camere',
          value: rooms,
          items: roomsOptions,
          onChanged: onRoomsChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        SegmentedSelector(
          label: 'Tip tranzacție*',
          value: transactionType,
          items: const {'VINDE':'Vinde','SCHIMBA':'Schimb'},
          onSelect: onTransactionChanged,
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
        Text('Suprafață utilă (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: palette.backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorderColor),
          ),
          child: TextField(
            controller: usableAreaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: palette.textPrimary),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 120',
            ),
          ),
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Informații suplimentare',
          value: additionalInfo,
          items: additional,
          onChanged: onAdditionalInfoChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Suprafață teren (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: palette.backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorderColor),
          ),
          child: TextField(
            controller: landAreaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: palette.textPrimary),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 300',
            ),
          ),
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Tip încălzire',
          value: heatingType,
          items: heating,
          onChanged: onHeatingTypeChanged,
          palette: palette,
        ),
      ],
    );
  }
}


