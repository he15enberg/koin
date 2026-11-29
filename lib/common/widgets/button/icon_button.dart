import 'package:flutter/material.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

class KIconButton extends StatelessWidget {
  const KIconButton({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 7.5),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha((0.1 * 255).toInt()),

            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primary.withAlpha((0.5 * 255).toInt()),
            ),
          ),
          child: Row(
            spacing: 5,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white
                      : AppColors.primary.withAlpha((0.25 * 255).toInt()),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 17.5),
              ),
              Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: HelperFunctions.getThemeModeColor(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
