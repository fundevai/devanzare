import 'package:flutter/material.dart';
import 'palette.dart';

class PriceRow extends StatelessWidget {
  final TextEditingController controller;
  final String currency;
  final void Function(String?) onCurrencyChanged;
  final bool negotiable;
  final void Function(bool) onNegotiableChanged;
  final SellPalette palette;
  final List<String> currencies;

  const PriceRow({
    Key? key,
    required this.controller,
    required this.currency,
    required this.onCurrencyChanged,
    required this.negotiable,
    required this.onNegotiableChanged,
    required this.palette,
    this.currencies = const ['RON','EUR','USD','GBP','EGLD'],
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: palette.backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorderColor),
            ),
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: TextStyle(color: palette.textPrimary),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(12),
                hintText: 'Preț',
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: palette.backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorderColor),
          ),
          child: DropdownButton<String>(
            value: currency,
            underline: const SizedBox.shrink(),
            items: currencies.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onCurrencyChanged,
          ),
        ),
        const SizedBox(width: 12),
        Row(children: [
          Switch(value: negotiable, onChanged: onNegotiableChanged),
          Text('Negociabil', style: TextStyle(color: palette.textPrimary)),
        ])
      ],
    );
  }
}


