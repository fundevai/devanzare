import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/labeled_dropdown.dart';
import '../widgets/price_row.dart';

class ApartmentDetailsSection extends StatelessWidget {
  final SellPalette palette;
  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;

  final String? sellerType; // PERSOANA_FIZICA | PRIVAT
  final ValueChanged<String> onSellerTypeChanged;

  final String? compartmentation; // Decomandat, Semidecomandat, Nedecomandat, Circular
  final ValueChanged<String?> onCompartmentationChanged;

  final TextEditingController usableAreaController;

  final String? yearBuilt; // după 2000, 1990-2000, 1977-1990, înainte de 1977
  final ValueChanged<String?> onYearBuiltChanged;

  final String? floor; // Demisol, Parter, 1..10, 10 și peste, Mansardă
  final ValueChanged<String?> onFloorChanged;

  const ApartmentDetailsSection({
    Key? key,
    required this.palette,
    required this.priceController,
    required this.currency,
    required this.onCurrencyChanged,
    required this.negotiable,
    required this.onNegotiableChanged,
    required this.transactionType,
    required this.onTransactionChanged,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.compartmentation,
    required this.onCompartmentationChanged,
    required this.usableAreaController,
    required this.yearBuilt,
    required this.onYearBuiltChanged,
    required this.floor,
    required this.onFloorChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<String> compartmentationOptions = ['Decomandat','Semidecomandat','Nedecomandat','Circular'];
    final List<String> yearBuiltOptions = ['după 2000','1990-2000','1977-1990','înainte de 1977'];
    final List<String> floorOptions = [
      'Demisol','Parter','1','2','3','4','5','6','7','8','9','10','10 și peste','Mansardă'
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalii apartament', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SegmentedSelector(
          label: 'Tip tranzacție*',
          value: transactionType,
          items: const {'VINDE':'Vinde','SCHIMBA':'Schimb'},
          onSelect: onTransactionChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        SegmentedSelector(
          label: 'Tip vânzător*',
          value: sellerType,
          items: const {'PERSOANA_FIZICA':'Persoană fizică','PRIVAT':'Privat'},
          onSelect: onSellerTypeChanged,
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
          label: 'Compartimentare',
          value: compartmentation,
          items: compartmentationOptions,
          onChanged: onCompartmentationChanged,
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
              hintText: 'Ex.: 65',
            ),
          ),
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'An construcție',
          value: yearBuilt,
          items: yearBuiltOptions,
          onChanged: onYearBuiltChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Etaj',
          value: floor,
          items: floorOptions,
          onChanged: onFloorChanged,
          palette: palette,
        ),
      ],
    );
  }
}


