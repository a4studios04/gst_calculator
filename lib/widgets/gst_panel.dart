import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../utils/app_colors.dart';

class GstPanel extends StatelessWidget {
  const GstPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();
    final gstPercentages = [3, 5, 12, 18, 28];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          // Row 1: Remove GST Buttons
          Row(
            children: gstPercentages.map((percent) {
              return _buildGstButton(context, provider, -percent);
            }).toList(),
          ),
          const SizedBox(height: 8),
          // Row 2: Add GST Buttons
          Row(
            children: gstPercentages.map((percent) {
              return _buildGstButton(context, provider, percent);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGstButton(BuildContext context, CalculatorProvider provider, int rate) {
    bool isActive = provider.activeGstRate == rate;
    bool isAdd = rate > 0;
    Color baseColor = isAdd ? AppColors.gstAdd : AppColors.gstRemove;
    String sign = isAdd ? '+' : '-';
    int absRate = rate.abs();

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: GestureDetector(
          onTap: () => provider.setGst(rate),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isActive ? baseColor.withOpacity(0.15) : AppColors.buttonDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive ? baseColor : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                '$sign$absRate%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                  color: isActive ? baseColor : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}