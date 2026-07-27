import 'package:flutter/material.dart';

import '../providers/discover_provider.dart';

class ResultToolbar extends StatelessWidget {
  final DiscoverProvider provider;

  const ResultToolbar({super.key, required this.provider});

  String _sortLabel(SortMode mode) {
    switch (mode) {
      case SortMode.defaultOrder:
        return 'Default order';
      case SortMode.popularity:
        return 'Most popular';
      case SortMode.nameAZ:
        return 'Name A–Z';
      case SortMode.nameZA:
        return 'Name Z–A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortOptions = [
      SortMode.defaultOrder,
      if (provider.hasListenerData) SortMode.popularity,
      SortMode.nameAZ,
      SortMode.nameZA,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.filter_alt_outlined),
              hintText: 'Narrow these results by name or artist...',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: provider.setLocalFilterText,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<SortMode>(
                    isExpanded: true,
                    value: sortOptions.contains(provider.sortMode) ? provider.sortMode : SortMode.defaultOrder,
                    items: sortOptions
                        .map((m) => DropdownMenuItem(value: m, child: Text(_sortLabel(m))))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) provider.setSortMode(value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text('Favorites only'),
              Switch(
                value: provider.favoritesOnly,
                onChanged: provider.setFavoritesOnly,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
