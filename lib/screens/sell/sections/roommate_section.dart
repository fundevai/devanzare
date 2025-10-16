import 'package:flutter/material.dart';
import '../widgets/palette.dart';
import '../widgets/segmented_selector.dart';
import '../widgets/labeled_dropdown.dart';
import '../widgets/multi_select_field.dart';
import '../widgets/price_row.dart';

class RoommateSection extends StatelessWidget {
  final SellPalette palette;
  final String? sellerType; // PRIVAT | FIRMA
  final ValueChanged<String> onSellerTypeChanged;

  final String? roomType; // Single, Dubla, Tripla, Mai mult
  final ValueChanged<String?> onRoomTypeChanged;

  final String? furnished; // Mobilata, Partial, Nemobilata
  final ValueChanged<String?> onFurnishedChanged;

  final List<String> mandatoryContrib; // Intretinere, Gaze, etc (multi)
  final ValueChanged<List<String>> onMandatoryContribChanged;

  final List<String> apartmentFacilities; // multi
  final ValueChanged<List<String>> onApartmentFacilitiesChanged;

  final List<String> areaFacilities; // multi
  final ValueChanged<List<String>> onAreaFacilitiesChanged;

  final List<String> petsAccepted; // multi
  final ValueChanged<List<String>> onPetsAcceptedChanged;

  final String? transactionType; // VINDE | SCHIMBA
  final ValueChanged<String> onTransactionChanged;

  final TextEditingController priceController;
  final String currency;
  final ValueChanged<String?> onCurrencyChanged;
  final bool negotiable;
  final ValueChanged<bool> onNegotiableChanged;

  const RoommateSection({
    Key? key,
    required this.palette,
    required this.sellerType,
    required this.onSellerTypeChanged,
    required this.roomType,
    required this.onRoomTypeChanged,
    required this.furnished,
    required this.onFurnishedChanged,
    required this.mandatoryContrib,
    required this.onMandatoryContribChanged,
    required this.apartmentFacilities,
    required this.onApartmentFacilitiesChanged,
    required this.areaFacilities,
    required this.onAreaFacilitiesChanged,
    required this.petsAccepted,
    required this.onPetsAcceptedChanged,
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
    final roomTypes = const ['Single','Dubla','Tripla','Mai mult'];
    final furnishedOpts = const ['Mobilata','Partial','Nemobilata'];
    final contribOpts = const ['Intretinere','Gaze','Cablu TV','Electricitate','Internet','Apa','Altele'];
    final aptFacilities = const ['Centrala termica','Frigider','Televizor','Masina spalat rufe','Masina spalat vase','Apometre','Repartitoare caldura'];
    final areaFacilities = const ['Metrou','Autobuz/Tramvai','Supermarket','Parc'];
    final petsOpts = const ['Pisici','Caini','Altele'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Caut coleg', style: TextStyle(color: palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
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
          label: 'Tip cameră',
          value: roomType,
          items: roomTypes,
          onChanged: onRoomTypeChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        LabeledDropdown(
          label: 'Mobilată',
          value: furnished,
          items: furnishedOpts,
          onChanged: onFurnishedChanged,
          palette: palette,
        ),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Contribuții obligatorii', options: contribOpts, selected: mandatoryContrib, onChanged: onMandatoryContribChanged, palette: palette),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Facilități în apartament', options: aptFacilities, selected: apartmentFacilities, onChanged: onApartmentFacilitiesChanged, palette: palette),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Facilități în zonă', options: areaFacilities, selected: areaFacilities, onChanged: onAreaFacilitiesChanged, palette: palette),
        const SizedBox(height: 12),
        MultiSelectField(label: 'Acceptăm animale', options: petsOpts, selected: petsAccepted, onChanged: onPetsAcceptedChanged, palette: palette),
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


