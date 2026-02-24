import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/parking.dart';
import '../theme/app_theme.dart';

class ParkingCardItem extends StatelessWidget {
  final Parking parking;
  final List<Parking> filteredList;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onNavigate;
  final VoidCallback onDetail;

  const ParkingCardItem({
    super.key,
    required this.parking,
    required this.filteredList,
    required this.isSelected,
    required this.onTap,
    required this.onNavigate,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    final minPrice = filteredList.where((p) => !p.isMeter).map((p) => p.maxPrice).fold<int>(99999, (a, b) => a < b ? a : b);
    final minDist = filteredList.map((p) => p.distanceVal).reduce((a, b) => a < b ? a : b);

    final badges = <Widget>[];
    if (parking.isBestValue) badges.add(_badge('高コスパ', AppTheme.success));
    if (parking.maxPrice == minPrice && !parking.isMeter) badges.add(_badge('最安', AppTheme.secondary));
    if (parking.distanceVal == minDist) badges.add(_badge('近い', AppTheme.primary));

    BoxDecoration? cardDecoration;
    if (parking.isBestValue) {
      cardDecoration = BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppTheme.success.withValues(alpha: 0.25), AppTheme.surface]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.success.withValues(alpha: 0.5), width: 1.5),
      );
    } else if (parking.maxPrice == minPrice && !parking.isMeter) {
      cardDecoration = BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppTheme.secondary.withValues(alpha: 0.25), AppTheme.surface]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.4)),
      );
    } else if (parking.distanceVal == minDist) {
      cardDecoration = BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppTheme.primary.withValues(alpha: 0.25), AppTheme.surface]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.4)),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 260,
          height: 156,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: cardDecoration ??
            BoxDecoration(
              color: AppTheme.surface.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? AppTheme.primary : Colors.white.withValues(alpha: 0.05), width: isSelected ? 2 : 1),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1行目: バッジ + 名前 + ステータス
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      ...badges,
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          parking.name,
                          style: const TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.w700, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(parking),
              ],
            ),
            const SizedBox(height: 2),
            // 2行目: 住所・距離を横並び
            Row(
              children: [
                const PhosphorIcon(PhosphorIconsRegular.mapPin, size: 11, color: AppTheme.textMuted),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(parking.address, style: const TextStyle(color: AppTheme.textMuted, fontSize: 9), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const PhosphorIcon(PhosphorIconsFill.car, size: 11, color: AppTheme.textMuted),
                const SizedBox(width: 2),
                Text('約${(parking.distanceVal / 400).ceil()}分・${parking.distance}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 9)),
              ],
            ),
            const SizedBox(height: 4),
            // 3行目: 料金（メーターは「¥300/60分」のみ、重複なし）
            Row(
              children: [
                const PhosphorIcon(PhosphorIconsRegular.currencyJpy, size: 12, color: AppTheme.secondary),
                const SizedBox(width: 3),
                if (parking.isMeter)
                  const Text('¥300/60分', style: TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.w700, fontSize: 12))
                else ...[
                  Text('最大¥${parking.maxPrice}', style: const TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.w700, fontSize: 12)),
                  const SizedBox(width: 6),
                  Text('30分¥${parking.hourlyPrice ~/ 2}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                ],
              ],
            ),
            const SizedBox(height: 6),
            // 4行目: ボタン
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNavigate,
                    icon: const PhosphorIcon(PhosphorIconsFill.navigationArrow, size: 14),
                    label: const Text('案内', style: TextStyle(fontSize: 11)),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  onPressed: onDetail,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textMain,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: const Text('詳細', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
    );
  }

  Widget _statusBadge(Parking p) {
    if (p.isMeter) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(color: AppTheme.textMuted.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(5)),
        child: const Text('現地確認', style: TextStyle(color: AppTheme.textMuted, fontSize: 8, fontWeight: FontWeight.w700)),
      );
    }
    final isVacant = p.vacant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: isVacant ? AppTheme.success.withValues(alpha: 0.2) : AppTheme.danger.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        isVacant ? '空' : '満',
        style: TextStyle(color: isVacant ? AppTheme.success : AppTheme.danger, fontSize: 9, fontWeight: FontWeight.w700),
      ),
    );
  }
}
