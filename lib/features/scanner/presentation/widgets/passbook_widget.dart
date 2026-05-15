import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/entities/bank_details.dart';
import 'confidence_badge.dart';

class PassbookWidget extends StatelessWidget {
  final BankDetails details;

  const PassbookWidget({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppColors.surfaceHighlight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceHighlight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.account_balance, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Bank Details', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                  ],
                ),
                ConfidenceBadge(
                  confidence: ((details.accountNumber.confidence) + (details.ifscCode.confidence) + (details.accountHolderName.confidence)) / 3,
                ),
              ],
            ),
          ),
          
          // Body
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildRow('Account Name', details.accountHolderName.value, details.accountHolderName.confidence),
                const Divider(height: 32, color: AppColors.surfaceHighlight),
                _buildRow('Account Number', details.accountNumber.value, details.accountNumber.confidence, isMonospace: true),
                const Divider(height: 32, color: AppColors.surfaceHighlight),
                _buildRow('IFSC Code', details.ifscCode.value, details.ifscCode.confidence, isMonospace: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String? value, double confidence, {bool isMonospace = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: AppTextStyles.bodyMedium),
        ),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value ?? 'Not Found',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontFamily: isMonospace ? 'Courier' : null,
                  color: value == null ? AppColors.error : AppColors.textPrimary,
                  fontWeight: value != null ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 4),
              if (value != null) ConfidenceBadge(confidence: confidence),
            ],
          ),
        ),
      ],
    );
  }
}
