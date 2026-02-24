import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/parking.dart';
import '../theme/app_theme.dart';

class ParkingDetailSheet extends StatelessWidget {
  final Parking parking;
  final VoidCallback onClose;
  final VoidCallback onNavigate;

  const ParkingDetailSheet({
    super.key,
    required this.parking,
    required this.onClose,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parking.name,
                      style: const TextStyle(
                        color: AppTheme.textMain,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      parking.address,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const PhosphorIcon(PhosphorIconsRegular.x),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  foregroundColor: AppTheme.textMain,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.background.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    PhosphorIcon(PhosphorIconsRegular.currencyJpy, color: AppTheme.primary, size: 20),
                    SizedBox(width: 8),
                    Text('料金シミュレーション', style: TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.w600, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 12),
                _detailRow('最大料金', parking.isMeter ? '一律 300円' : '当日最大 ¥${parking.maxPrice}', highlight: true),
                _detailRow('通常料金', parking.isMeter ? '300円 / 60分単位' : '${parking.hourlyPrice}円 / 60分'),
                _detailRow('夜間料金', parking.nightRate ?? '最大 ¥${parking.nightMax} (${parking.nightHours})'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('基本情報', style: TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 8),
          _detailRow('収容台数', parking.isMeter ? '${parking.capacity}台 (路上)' : '${parking.capacity}台'),
          _detailRow('車両制限', parking.isMeter ? 'なし (路上)' : (parking.highRoof ? 'ハイルーフ可' : '高さ 2.1m まで')),
          _detailRow('支払方法', '現金、クレジットカード、PayPay'),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onNavigate,
            icon: const PhosphorIcon(PhosphorIconsFill.navigationArrow, size: 24),
            label: const Text('ここへ行く (案内開始)'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 14))),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: highlight ? AppTheme.secondary : AppTheme.textMain,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
