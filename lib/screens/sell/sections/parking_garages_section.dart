import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/price_row.dart';
import '../widgets/multi_select_field.dart';

class ParkingGaragesSection extends StatelessWidget {
  final SellPalette palette;
  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final String? parkingType; // Parcare interioara, Parcare exterioara, Garaj
  final ValueChanged<String?> onParkingTypeChanged;

  final List<String> suitableFor; // Pretabil pentru (multi)
  final ValueChanged<List<String>> onSuitableForChanged;

  final String? capacity; // Un autovehicul, Mai multe autovehicule
  final ValueChanged<String> onCapacityChanged;

  final TextEditingController areaController; // Suprafata

  final List<String> security; // Securitate (multi)
  final ValueChanged<List<String>> onSecurityChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;

  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  const ParkingGaragesSection({
    Key? key,
    required this.palette,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.parkingType,
    required this.onParkingTypeChanged,
    required this.suitableFor,
    required this.onSuitableForChanged,
    required this.capacity,
    required this.onCapacityChanged,
    required this.areaController,
    required this.security,
    required this.onSecurityChanged,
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
    final types = const ['Parcare interioara','Parcare exterioara','Garaj'];
    final pretabil = const ['Autoturism','Autoturism cu remorca','Duba /Rulota','Camion mic','Autobuz','Tir','Altele'];
    final capacities = const {'UNU':'Un autovehicul','MAI_MULTE':'Mai multe autovehicule'};
    final securityOpts = const ['Acces controlat','Paza','Monitorizare video'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Parcare și Garaje', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SegmentedSelector(
          label: 'Tip vânzător*',
          value: sellerType,
          items: const {'PRIVAT':'Privat','FIRMA':'Firmă'},
          onSelect: onSellerTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        // Tip parcare/garaj
        DropdownButtonFormField<String>(
          value: parkingType,
          items: types.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onParkingTypeChanged,
          decoration: InputDecoration(
            labelText: 'Tip',
            labelStyle: TextStyle(color: palette.textPrimary),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: palette.primary)),
            fillColor: palette.backgroundPrimary,
            filled: true,
          ),
        ),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Pretabil pentru',
          options: pretabil,
          selected: suitableFor,
          onChanged: onSuitableForChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        SegmentedSelector(
          label: 'Capacitate',
          value: capacity,
          items: capacities,
          onSelect: onCapacityChanged,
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
            controller: areaController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: palette.textPrimary),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
              hintText: 'Ex.: 15',
            ),
          ),
        ),
        const SizedBox(height: 12),
        MultiSelectField(
          label: 'Securitate',
          options: securityOpts,
          selected: security,
          onChanged: onSecurityChanged,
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
}


