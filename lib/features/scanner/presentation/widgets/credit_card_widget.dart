import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/entities/card_details.dart';
import 'confidence_badge.dart';

class CreditCardWidget extends StatelessWidget {
  final CardDetails details;

  const CreditCardWidget({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row (Chip and Network)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.memory, color: Colors.amber, size: 40),
              ConfidenceBadge(
                confidence: ((details.cardNumber.confidence) + (details.expiryDate.confidence) + (details.cardHolderName.confidence)) / 3,
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Card Number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                details.maskedCardNumber,
                style: AppTextStyles.cardNumber.copyWith(color: Colors.white),
              ),
              if (details.cardNumber.isValid) const Icon(Icons.check_circle, color: AppColors.success, size: 20),
            ],
          ),
          const SizedBox(height: 24),
          
          // Bottom row (Name and Expiry)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CARD HOLDER', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.5)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        details.cardHolderName.value ?? 'UNKNOWN',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                      ),
                      const SizedBox(width: 8),
                      if (details.cardHolderName.isValid) ConfidenceBadge(confidence: details.cardHolderName.confidence),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EXPIRES', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.5)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        details.expiryDate.value ?? 'MM/YY',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
