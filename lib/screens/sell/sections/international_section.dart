import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/labeled_dropdown.dart';
import '../widgets/multi_select_field.dart';
import '../widgets/price_row.dart';

class InternationalSection extends StatelessWidget {
  final SellPalette palette;
  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final String? location; // country/region option
  final ValueChanged<String?> onLocationChanged;
  final TextEditingController locationDetailsController;

  final String? propertyType; // Casa, Apartament, Teren, Spatiu comercial, Industrial
  final ValueChanged<String?> onPropertyTypeChanged;

  final String? rooms; // 1,2,3,4,4<
  final ValueChanged<String?> onRoomsChanged;

  final TextEditingController buildAreaController;
  final TextEditingController landAreaController;

  final List<String> suitableFor; // multi
  final ValueChanged<List<String>> onSuitableForChanged;
  final List<String> locationType; // multi
  final ValueChanged<List<String>> onLocationTypeChanged;
  final List<String> facilities; // multi
  final ValueChanged<List<String>> onFacilitiesChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;
  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  const InternationalSection({
    Key? key,
    required this.palette,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.location,
    required this.onLocationChanged,
    required this.locationDetailsController,
    required this.propertyType,
    required this.onPropertyTypeChanged,
    required this.rooms,
    required this.onRoomsChanged,
    required this.buildAreaController,
    required this.landAreaController,
    required this.suitableFor,
    required this.onSuitableForChanged,
    required this.locationType,
    required this.onLocationTypeChanged,
    required this.facilities,
    required this.onFacilitiesChanged,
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
    final locations = const ['Dubai','Grecia','Bulgaria','Spania','Italia','Franta','Croatia','Germania','Cipru','Moldova','Ungaria','Europa (altele)','America','Asia','Africa','Australia'];
    final propertyTypes = const ['Casa','Apartament','Teren','Spatiu comercial','Industrial'];
    final roomsOptions = const ['1','2','3','4','4<'];
    final suitable = const ['Vacanta','Locuinta','Turism','Inchiriere','Activitati comerciale'];
    final locTypes = const ['La mare','La munte','Urban','Rural'];
    final facilityOpts = const ['Plaja in apropiere','Acces schi','Vedere la mare','Vedere la munte','Piscina','Sauna','Sala de fitness','Complex rezidential'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Proprietăți internaționale', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SegmentedSelector(
          label: 'Tip vânzător*',
          value: sellerType,
          items: const {'PRIVAT':'Privat','FIRMA':'Firmă'},
          onSelect: onSellerTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        LabeledDropdown(label: 'Localizare', value: location, items: locations, onChanged: onLocationChanged, palette: palette),
        const SizedBox(height: 12),
        Text('Detalii locație', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedTextField(palette, locationDetailsController, 'Ex.: cartier, zonă'),
        const SizedBox(height: 12),
        LabeledDropdown(label: 'Tip proprietate', value: propertyType, items: propertyTypes, onChanged: onPropertyTypeChanged, palette: palette),
        const SizedBox(height: 12),
        LabeledDropdown(label: 'Nr camere', value: rooms, items: roomsOptions, onChanged: onRoomsChanged, palette: palette),
        const SizedBox(height: 12),
        Text('Suprafață construcție (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, buildAreaController, 'Ex.: 200'),
        const SizedBox(height: 12),
        Text('Suprafață teren (m²)', style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        _boxedNumberField(palette, landAreaController, 'Ex.: 400'),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Pretabil pentru', options: suitable, selected: suitableFor, onChanged: onSuitableForChanged, palette: palette),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Tip locație', options: locTypes, selected: locationType, onChanged: onLocationTypeChanged, palette: palette),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Facilități', options: facilityOpts, selected: facilities, onChanged: onFacilitiesChanged, palette: palette),
        const SizedBox(height: 12),
        SegmentedSelector(label: 'Tip tranzacție*', value: transactionType, items: const {'VINDE':'Vinde','SCHIMBA':'La schimb'}, onSelect: onTransactionChanged, palette: palette),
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

  Widget _boxedTextField(SellPalette palette, TextEditingController controller, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: palette.backgroundPrimary,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(color: palette.textPrimary),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(12),
          hintText: hint,
        ),
      ),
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


