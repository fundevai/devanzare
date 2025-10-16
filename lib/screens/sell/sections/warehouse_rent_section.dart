import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/price_row.dart';
import '../widgets/multi_select_field.dart';
import '../widgets/labeled_dropdown.dart';

class WarehouseRentSection extends StatelessWidget {
  final SellPalette palette;
  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final String? propertyType; // Depozit, Spatiu productie, Distributie
  final ValueChanged<String?> onPropertyTypeChanged;

  final TextEditingController usableAreaController; // m²
  final TextEditingController landAreaController; // m²

  final List<String> security; // multi
  final ValueChanged<List<String>> onSecurityChanged;

  final List<String> access; // multi
  final ValueChanged<List<String>> onAccessChanged;

  final List<String> infrastructure; // multi
  final ValueChanged<List<String>> onInfrastructureChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;

  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  const WarehouseRentSection({
    Key? key,
    required this.palette,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.propertyType,
    required this.onPropertyTypeChanged,
    required this.usableAreaController,
    required this.landAreaController,
    required this.security,
    required this.onSecurityChanged,
    required this.access,
    required this.onAccessChanged,
    required this.infrastructure,
    required this.onInfrastructureChanged,
    required this.transactionType,
    required this.onTransactionChanged,
    required this.priceController,
    required this.currency,
    required this.onCurrencyChanged,
    required this.negotiable,
    required this.onNegotiableChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final propertyTypes = const ['Depozit','Spatiu productie','Distributie'];
    final securityOpts = const ['Acces controlat','Paza','Monitorizare video'];
    final accessOpts = const ['Aeroport','Autostrada','Transport public','Zone comerciale'];
    final infraOpts = const ['Acces pentru vechicule grele','Canalizare','Apa curenta'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Depozite și hale de închiriat', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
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
          label: 'Tip proprietate',
          value: propertyType,
          items: propertyTypes,
          onChanged: onPropertyTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Suprafață utilă (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, usableAreaController, 'Ex.: 900'),
        const SizedBox(height: 12),
        Text('Suprafață teren (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, landAreaController, 'Ex.: 3000'),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Securitate',
          options: securityOpts,
          selected: security,
          onChanged: onSecurityChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Acces',
          options: accessOpts,
          selected: access,
          onChanged: onAccessChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Infrastructură',
          options: infraOpts,
          selected: infrastructure,
          onChanged: onInfrastructureChanged,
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
        if (transactionType == 'VINDE')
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

  Widget _boxedNumberField(SellPalette palette, TextEditingController controller, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: palette.backgroundPrimary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: TextStyle(color: palette.textPrimary),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(12),
          hintText: hint,
        ),
      ),
    );
  }
}


