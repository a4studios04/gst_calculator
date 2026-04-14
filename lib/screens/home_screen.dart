import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/calc_button.dart';
import '../widgets/display_panel.dart';
import '../widgets/gst_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<CalculatorProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Expanded(
              flex: 4,
              child: DisplayPanel(),
            ),
            const GstPanel(),
            const SizedBox(height: 4),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          CalcButton(label: 'AC', textColor: AppColors.clearButton, bgColor: AppColors.buttonLight, onTap: () => provider.onButtonPress('AC')),
                          CalcButton(label: '⌫', textColor: AppColors.textPrimary, bgColor: AppColors.buttonLight, onTap: () => provider.onButtonPress('⌫')),
                          CalcButton(label: '%', textColor: AppColors.operator, bgColor: AppColors.buttonLight, onTap: () => provider.onButtonPress('%')),
                          CalcButton(label: '÷', textColor: AppColors.operatorText, bgColor: AppColors.operator, onTap: () => provider.onButtonPress('÷')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CalcButton(label: '7', onTap: () => provider.onButtonPress('7')),
                          CalcButton(label: '8', onTap: () => provider.onButtonPress('8')),
                          CalcButton(label: '9', onTap: () => provider.onButtonPress('9')),
                          CalcButton(label: '×', textColor: AppColors.operatorText, bgColor: AppColors.operator, onTap: () => provider.onButtonPress('×')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CalcButton(label: '4', onTap: () => provider.onButtonPress('4')),
                          CalcButton(label: '5', onTap: () => provider.onButtonPress('5')),
                          CalcButton(label: '6', onTap: () => provider.onButtonPress('6')),
                          CalcButton(label: '-', textColor: AppColors.operatorText, bgColor: AppColors.operator, onTap: () => provider.onButtonPress('-')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CalcButton(label: '1', onTap: () => provider.onButtonPress('1')),
                          CalcButton(label: '2', onTap: () => provider.onButtonPress('2')),
                          CalcButton(label: '3', onTap: () => provider.onButtonPress('3')),
                          CalcButton(label: '+', textColor: AppColors.operatorText, bgColor: AppColors.operator, onTap: () => provider.onButtonPress('+')),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          CalcButton(label: '00', onTap: () => provider.onButtonPress('00')),
                          CalcButton(label: '0', onTap: () => provider.onButtonPress('0')),
                          CalcButton(label: '.', onTap: () => provider.onButtonPress('.')),
                          // Equals button updated with distinct styling
                          CalcButton(label: '=', textColor: Colors.white, bgColor: AppColors.equalsButton, onTap: () => provider.onButtonPress('=')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}