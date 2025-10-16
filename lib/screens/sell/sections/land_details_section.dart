import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/price_row.dart';

class LandDetailsSection extends StatelessWidget {
  final SellPalette palette;
  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final TextEditingController landAreaController;

  final String? zoning; // EXTRAVILAN | INTRAVILAN
  final ValueChanged<String> onZoningChanged;

  final String? transactionType; // VINDE | SCHIMBA (La schimb text)
  final ValueChanged<String> onTransactionChanged;

  const LandDetailsSection({
    Key? key,
    required this.palette,
    required this.priceController,
    required this.currency,
    required this.onCurrencyChanged,
    required this.negotiable,
    required this.onNegotiableChanged,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.landAreaController,
    required this.zoning,
    required this.onZoningChanged,
    required this.transactionType,
    required this.onTransactionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detalii teren', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SegmentedSelector(
          label: 'Tip vânzător*',
          value: sellerType,
          items: const {'PRIVAT':'Privat','FIRMA':'Firmă'},
          onSelect: onSellerTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Suprafață (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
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
              hintText: 'Ex.: 500',
            ),
          ),
        ),
        const SizedBox(height: 12),
        SegmentedSelector(
          label: 'Zonare',
          value: zoning,
          items: const {'EXTRAVILAN':'Extravilan','INTRAVILAN':'Intravilan'},
          onSelect: onZoningChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        SegmentedSelector(
          label: 'Tip tranzacție*',
          value: transactionType,
          items: const {'VINDE':'Vinde','SCHIMBA':'La schimb'},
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
      ],
    );
  }
}


