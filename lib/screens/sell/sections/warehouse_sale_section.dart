import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/price_row.dart';
import '../widgets/multi_select_field.dart';
import '../widgets/labeled_dropdown.dart';

class WarehouseSaleSection extends StatelessWidget {
  final SellPalette palette;
  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final TextEditingController heightController; // Înălțime utilă (m)
  final List<String> otherFacilities; // multi
  final ValueChanged<List<String>> onOtherFacilitiesChanged;

  final TextEditingController usableAreaController; // m²
  final TextEditingController landAreaController; // m²
  final TextEditingController adminAreaController; // m²

  final String? propertyType; // Depozit, Spațiu producție, Distribuție
  final ValueChanged<String?> onPropertyTypeChanged;

  final TextEditingController yearBuiltController; // Anul construcției

  final List<String> safety; // multi
  final ValueChanged<List<String>> onSafetyChanged;

  final TextEditingController builtAreaController; // Suprafață construită
  final TextEditingController parkingSpotsController; // Nr locuri de parcare

  final List<String> access; // multi
  final ValueChanged<List<String>> onAccessChanged;

  final List<String> infrastructure; // multi
  final ValueChanged<List<String>> onInfrastructureChanged;

  final String? condition; // Nou, Utilizat, In constructie, Demolabila, Renovat, Necesita renovare
  final ValueChanged<String?> onConditionChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;

  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  const WarehouseSaleSection({
    Key? key,
    required this.palette,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.heightController,
    required this.otherFacilities,
    required this.onOtherFacilitiesChanged,
    required this.usableAreaController,
    required this.landAreaController,
    required this.adminAreaController,
    required this.propertyType,
    required this.onPropertyTypeChanged,
    required this.yearBuiltController,
    required this.safety,
    required this.onSafetyChanged,
    required this.builtAreaController,
    required this.parkingSpotsController,
    required this.access,
    required this.onAccessChanged,
    required this.infrastructure,
    required this.onInfrastructureChanged,
    required this.condition,
    required this.onConditionChanged,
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
    final conditions = const ['Nou','Utilizat','In constructie','Demolabila','Renovat','Necesita renovare'];
    final safetyOpts = const ['Receptie','Supraveghere 24/7','Supraveghere video','Sistem de alarma','Detector de gaz','Gard'];
    final otherFacilitiesOpts = const ['Aer conditionat','Gaze naturale','Baie privata','Sala de sedinte','Zona administrativa'];
    final accessOpts = const ['Aeroport','Autostrada','Transport public','Zone comerciale'];
    final infraOpts = const ['Acces pentru vechicule grele','Canalizare','Apa curenta'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Depozite și hale de vânzare', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SegmentedSelector(
          label: 'Tip vânzător*',
          value: sellerType,
          items: const {'PRIVAT':'Privat','FIRMA':'Firmă'},
          onSelect: onSellerTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Înălțime utilă (m)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, heightController, 'Ex.: 6.5'),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Alte facilități',
          options: otherFacilitiesOpts,
          selected: otherFacilities,
          onChanged: onOtherFacilitiesChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Suprafață utilă (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, usableAreaController, 'Ex.: 800'),
        const SizedBox(height: 12),
        Text('Suprafață teren (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, landAreaController, 'Ex.: 2000'),
        const SizedBox(height: 12),
        Text('Suprafață zonă administrativă (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, adminAreaController, 'Ex.: 100'),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Tip proprietate',
          value: propertyType,
          items: propertyTypes,
          onChanged: onPropertyTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Anul construcției', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, yearBuiltController, 'Ex.: 2010'),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Siguranță',
          options: safetyOpts,
          selected: safety,
          onChanged: onSafetyChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text('Suprafață construită (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, builtAreaController, 'Ex.: 1000'),
        const SizedBox(height: 12),
        Text('Număr locuri de parcare', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, parkingSpotsController, 'Ex.: 20'),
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
        LabeledDropdown(
          label: 'Stare',
          value: condition,
          items: conditions,
          onChanged: onConditionChanged,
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


