import 'package:material_ui/material_ui.dart';

import '../../../../core/constants.dart';

/// Purple rounded-square checkmark emblem used on onboarding and auth screens.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size + 22,
      height: size + 22,
      decoration: BoxDecoration(
        color: AppConstants.primaryPurpleLight,
        borderRadius: BorderRadius.circular(size * 0.42),
      ),
      alignment: Alignment.center,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppConstants.primaryPurple,
          borderRadius: BorderRadius.circular(size * 0.34),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryPurple.withValues(alpha: 0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: size * 0.56,
        ),
      ),
    );
  }
}
