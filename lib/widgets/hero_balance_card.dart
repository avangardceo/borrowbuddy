import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../theme/colors.dart';

class HeroBalanceCard extends StatelessWidget {
  final double totalDebitori;
  final double totalDebiti;

  const HeroBalanceCard({
    super.key,
    required this.totalDebitori,
    required this.totalDebiti,
  });

  double get balance => totalDebitori - totalDebiti;

  String _fmt(double v) =>
      NumberFormat.currency(locale: 'it_IT', symbol: '€').format(v);

  @override
  Widget build(BuildContext context) {
    final isPositive = balance >= 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.s2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border2, width: 1),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SALDO NETTO',
            style: GoogleFonts.dmMono(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.text3,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${isPositive ? '+' : ''}${_fmt(balance)}',
            style: GoogleFonts.dmSans(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: isPositive ? AppColors.green : AppColors.red,
              letterSpacing: -1.5,
              height: 1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniChip(
                  label: 'MI DEVONO',
                  value: '+${_fmt(totalDebitori)}',
                  color: AppColors.green,
                  bg: AppColors.greenDim,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniChip(
                  label: 'DEVO',
                  value: '-${_fmt(totalDebiti)}',
                  color: AppColors.red,
                  bg: AppColors.redDim,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _MiniChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.dmMono(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: AppColors.text3,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: GoogleFonts.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
