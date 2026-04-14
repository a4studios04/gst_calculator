import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../utils/app_colors.dart';

class HistorySheet extends StatelessWidget {
  const HistorySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();
    final history = provider.history;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      padding: const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 24),
      decoration: const BoxDecoration(
        color: AppColors.buttonDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'History',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (history.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    provider.clearHistory();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.delete_outline, color: AppColors.clearButton, size: 20),
                  label: const Text('Clear', style: TextStyle(color: AppColors.clearButton)),
                ),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          
          // History List
          Expanded(
            child: history.isEmpty
                ? const Center(
                    child: Text(
                      'No calculations yet',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      // History strings are saved as "Expression = Result"
                      List<String> parts = history[index].split(' = ');
                      String expression = parts[0];
                      String result = parts.length > 1 ? '= ${parts[1]}' : '';

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              expression,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              result,
                              style: const TextStyle(
                                color: AppColors.gstAdd,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}