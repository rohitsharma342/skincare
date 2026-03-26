import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme.dart';
import '../models/step_item.dart';

class StepCard extends StatelessWidget {
  final StepItem step;
  final bool isActive;
  final VoidCallback? onToggleComplete;

  const StepCard({
    super.key,
    required this.step,
    this.isActive = false,
    this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: step.isCompleted
            ? Border.all(color: AppTheme.primaryColor, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppTheme.cardShadow,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isActive ? onToggleComplete : null,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStepNumber(context),
                const SizedBox(width: 16),
                _buildProductImage(),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStepContent(context),
                ),
                if (isActive) _buildCheckbox(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepNumber(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: step.isCompleted
            ? AppTheme.primaryColor
            : AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: step.isCompleted
            ? const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 18,
              )
            : Text(
                '${step.order}',
                style: TextStyle(
                  color: step.isCompleted ? Colors.white : AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildProductImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CachedNetworkImage(
        imageUrl: step.product.imageUrl,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 60,
          height: 60,
          color: AppTheme.accentColor,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: 60,
          height: 60,
          color: AppTheme.accentColor,
          child: const Icon(
            Icons.image_rounded,
            color: AppTheme.textLight,
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step.title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            decoration: step.isCompleted ? TextDecoration.lineThrough : null,
            color: step.isCompleted ? AppTheme.textLight : AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          step.product.name,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          step.instruction,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: step.isCompleted ? AppTheme.textLight : AppTheme.textSecondary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildCheckbox() {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: step.isCompleted ? AppTheme.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: step.isCompleted ? AppTheme.primaryColor : AppTheme.dividerColor,
          width: 2,
        ),
      ),
      child: step.isCompleted
          ? const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 18,
            )
          : null,
    );
  }
}