import 'package:flutter/material.dart';
import 'palette.dart';

class MultiSelectField extends StatelessWidget {
  final String label;
  final List<String> options;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final SellPalette palette;
  final String hint;

  const MultiSelectField({
    Key? key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.palette,
    this.hint = 'Selectează',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: palette.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final result = await showDialog<List<String>>(
              context: context,
              builder: (context) => _MultiSelectDialog(
                options: options,
                initiallySelected: selected,
                palette: palette,
                title: label,
              ),
            );
            if (result != null) onChanged(result);
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected.isEmpty ? hint : selected.join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: selected.isEmpty ? palette.textTertiary : palette.textPrimary),
                  ),
                ),
                Icon(Icons.chevron_right, color: palette.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MultiSelectDialog extends StatefulWidget {
  final List<String> options;
  final List<String> initiallySelected;
  final SellPalette palette;
  final String title;

  const _MultiSelectDialog({
    Key? key,
    required this.options,
    required this.initiallySelected,
    required this.palette,
    required this.title,
  }) : super(key: key);

  @override
  State<_MultiSelectDialog> createState() => _MultiSelectDialogState();
}

class _MultiSelectDialogState extends State<_MultiSelectDialog> {
  late final Set<String> _tempSelected;

  @override
  void initState() {
    super.initState();
    _tempSelected = widget.initiallySelected.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: widget.palette.backgroundPrimary,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 480),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(color: widget.palette.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: widget.palette.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: widget.options.length,
                itemBuilder: (_, i) {
                  final opt = widget.options[i];
                  final checked = _tempSelected.contains(opt);
                  return CheckboxListTile(
                    value: checked,
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _tempSelected.add(opt);
                        } else {
                          _tempSelected.remove(opt);
                        }
                      });
                    },
                    title: Text(opt, style: TextStyle(color: widget.palette.textPrimary)),
                    controlAffinity: ListTileControlAffinity.leading,
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Anulează'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(_tempSelected.toList()),
                      child: const Text('Confirmă'),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}


