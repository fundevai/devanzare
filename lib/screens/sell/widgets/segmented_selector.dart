import 'package:flutter/material.dart';
import 'palette.dart';

class SegmentedSelector extends StatelessWidget {
  final String label;
  final String? value;
  final Map<String, String> items;
  final void Function(String) onSelect;
  final SellPalette palette;

  const SegmentedSelector({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    required this.onSelect,
    required this.palette,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: items.entries.map((entry) {
            final bool selected = value == entry.key;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSelect(entry.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  margin: EdgeInsets.only(right: entry.key == items.keys.last ? 0 : 8),
                  decoration: BoxDecoration(
                    color: selected ? palette.primary.withOpacity(0.08) : palette.backgroundPrimary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: selected ? palette.primary : kBorderColor, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      entry.value,
                      style: TextStyle(color: selected ? palette.primaryDark : palette.textPrimary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}


