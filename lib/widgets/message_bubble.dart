import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';

class MessageBubble extends StatelessWidget {
  final String message;
  final bool isMe;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: AppConstants.paddingSmall,
          horizontal: AppConstants.paddingMedium,
        ),
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.secondary,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppConstants.radiusLarge),
            topRight: const Radius.circular(AppConstants.radiusLarge),
            bottomLeft: Radius.circular(isMe ? AppConstants.radiusLarge : 0),
            bottomRight: Radius.circular(isMe ? 0 : AppConstants.radiusLarge),
          ),
        ),
        child: Text(
          message,
          style: AppStyles.body.copyWith(color: AppColors.textOnPrimary),
        ),
      ),
    );
  }
}
