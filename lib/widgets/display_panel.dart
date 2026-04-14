import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../utils/app_colors.dart';
import '../utils/format_utils.dart';
import 'history_sheet.dart';

class DisplayPanel extends StatelessWidget {
  const DisplayPanel({super.key});

  void _showHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const HistorySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();
    bool hasGst = provider.activeGstRate != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.displayBg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // History Button at Top Left
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(Icons.history, color: AppColors.textSecondary, size: 28),
              onPressed: () => _showHistory(context),
              tooltip: 'View History',
            ),
          ),
          
          // Scrollable Display Text
          Expanded(
            child: SingleChildScrollView(
              reverse: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      provider.input,
                      style: const TextStyle(
                        fontSize: 28,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  if (hasGst) ...[
                    Text(
                      FormatUtils.formatNumber(
                        provider.isAddGst ? provider.baseAmount : provider.totalInclusiveAmount
                      ),
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 28),
                    ),
                    const SizedBox(height: 4),
                    
                    Text(
                      '${provider.isAddGst ? '+' : '-'}${provider.absGstPercentage}% IGST = ${FormatUtils.formatNumber(provider.gstAmount)}',
                      style: const TextStyle(
                        color: AppColors.textPrimary, 
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    Text(
                      'CGST/SGST = ${FormatUtils.formatNumber(provider.gstAmount / 2)}',
                      style: const TextStyle(
                        color: AppColors.textPrimary, 
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    Container(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          FormatUtils.formatNumber(provider.finalAmount),
                          style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          FormatUtils.formatNumber(provider.finalAmount),
                          style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}