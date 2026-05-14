import 'package:flutter/material.dart';

import '../utils/constants.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.selectedLocation,
    required this.selectedBoard,
    required this.minFeesController,
    required this.maxFeesController,
    required this.onLocationChanged,
    required this.onBoardChanged,
    required this.onFeesChanged,
    required this.onClear,
  });

  final String selectedLocation;
  final String selectedBoard;
  final TextEditingController minFeesController;
  final TextEditingController maxFeesController;
  final ValueChanged<String?> onLocationChanged;
  final ValueChanged<String?> onBoardChanged;
  final VoidCallback onFeesChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        final fields = [
          _FilterDropdown(
            label: 'Location',
            value: selectedLocation,
            items: AppConstants.locations,
            onChanged: onLocationChanged,
          ),
          _FilterDropdown(
            label: 'Board',
            value: selectedBoard,
            items: AppConstants.boards,
            onChanged: onBoardChanged,
          ),
          _FeeInput(
            label: 'Min fees',
            controller: minFeesController,
            onChanged: onFeesChanged,
          ),
          _FeeInput(
            label: 'Max fees',
            controller: maxFeesController,
            onChanged: onFeesChanged,
          ),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ),
        ];

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: fields
                .map(
                  (field) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: field,
                    ),
                  ),
                )
                .toList(),
          );
        }

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: fields
              .map(
                (field) => SizedBox(
                  width: constraints.maxWidth >= 520
                      ? 240
                      : constraints.maxWidth,
                  child: field,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map(
            (item) => DropdownMenuItem<String>(value: item, child: Text(item)),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _FeeInput extends StatelessWidget {
  const _FeeInput({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, prefixText: 'Rs. '),
      onChanged: (_) => onChanged(),
    );
  }
}
