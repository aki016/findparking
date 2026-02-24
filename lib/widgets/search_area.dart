import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../screens/home_screen.dart';
import '../theme/app_theme.dart';

class SearchArea extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onSearch;
  final FilterType filter;
  final ValueChanged<FilterType> onFilterChanged;
  final SortType sort;
  final ValueChanged<SortType> onSortChanged;
  final double radiusKm;
  final ValueChanged<double> onRadiusChanged;

  const SearchArea({
    super.key,
    required this.searchController,
    required this.onSearch,
    required this.filter,
    required this.onFilterChanged,
    required this.sort,
    required this.onSortChanged,
    required this.radiusKm,
    required this.onRadiusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSearchBar(context),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: _buildSortDropdown(context)),
                  const SizedBox(width: 6),
                  Expanded(child: _buildRadiusDropdown(context)),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: w > 0 ? w : double.infinity,
                child: ClipRect(
                  child: _buildFilterChips(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: PhosphorIcon(PhosphorIconsRegular.magnifyingGlass, color: AppTheme.textMuted, size: 22),
          ),
          Expanded(
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: '目的地（新宿、東京タワーなど）',
                hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              style: const TextStyle(color: AppTheme.textMain),
              onSubmitted: (_) => onSearch(),
            ),
          ),
          IconButton(
            onPressed: onSearch,
            icon: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [AppTheme.primary, Color(0xFF7C3AED)]),
                shape: BoxShape.circle,
              ),
              child: const PhosphorIcon(PhosphorIconsRegular.arrowRight, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortDropdown(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SortType>(
          value: sort,
          isExpanded: true,
          dropdownColor: AppTheme.surface,
          style: const TextStyle(color: AppTheme.textMain, fontSize: 14),
          items: const [
            DropdownMenuItem(value: SortType.price, child: Text('料金が安い順')),
            DropdownMenuItem(value: SortType.distance, child: Text('距離が近い順')),
          ],
          onChanged: (v) => v != null ? onSortChanged(v) : null,
        ),
      ),
    );
  }

  Widget _buildRadiusDropdown(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<double>(
          value: radiusKm,
          isExpanded: true,
          dropdownColor: AppTheme.surface,
          style: const TextStyle(color: AppTheme.textMain, fontSize: 14),
          items: const [
            DropdownMenuItem(value: 1.0, child: Text('3分圏内 (約1km)')),
            DropdownMenuItem(value: 2.0, child: Text('5分圏内 (約2km)')),
            DropdownMenuItem(value: 4.0, child: Text('10分圏内 (約4km)')),
          ],
          onChanged: (v) => v != null ? onRadiusChanged(v) : null,
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final chips = [
      (FilterType.all, PhosphorIconsRegular.squaresFour, 'すべて'),
      (FilterType.highroof, PhosphorIconsRegular.truck, 'ハイルーフ'),
      (FilterType.cheap, PhosphorIconsRegular.coins, '最大料金'),
      (FilterType.vacant, PhosphorIconsRegular.checkCircle, '空車のみ'),
      (FilterType.meter, PhosphorIconsRegular.clock, 'メーター'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.hardEdge,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: chips.map((e) {
          final active = filter == e.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              selected: active,
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 100),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PhosphorIcon(e.$2, size: 14, color: active ? Colors.white : AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        e.$3,
                        style: TextStyle(color: active ? Colors.white : AppTheme.textMuted, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
                backgroundColor: AppTheme.surface.withValues(alpha: 0.8),
                selectedColor: AppTheme.primary,
                side: BorderSide(color: active ? AppTheme.primary : Colors.white.withValues(alpha: 0.05)),
                onSelected: (_) => onFilterChanged(e.$1),
              ),
          );
        }).toList(),
      ),
    );
  }
}
