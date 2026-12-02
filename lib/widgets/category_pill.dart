import 'package:flutter/material.dart';
import '../models/category_item.dart';
import '../theme/app_theme.dart';
import 'app_network_image.dart';

class CategoryPill extends StatelessWidget {
  final CategoryItem category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryPill({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  Widget _buildFallbackIcon(String iconKey, bool isSelected) {
    IconData iconData;
    switch (iconKey) {
      case 'sparkles':
        iconData = Icons.auto_awesome_rounded;
        break;
      case 'saree':
        iconData = Icons.checkroom_rounded;
        break;
      case 'brush':
        iconData = Icons.brush_rounded;
        break;
      case 'hair':
        iconData = Icons.face_retouching_natural_rounded;
        break;
      case 'gift':
        iconData = Icons.card_giftcard_rounded;
        break;
      case 'facial':
        iconData = Icons.spa_rounded;
        break;
      case 'waxing':
        iconData = Icons.clean_hands_rounded;
        break;
      case 'hands':
        iconData = Icons.back_hand_rounded;
        break;
      default:
        iconData = Icons.spa_outlined;
    }

    return Container(
      color: isSelected ? AppTheme.primaryLight : const Color(0xFFF9FAFB),
      child: Center(
        child: Icon(
          iconData,
          size: 24,
          color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 2),
            // Circular Avatar with Border Ring & Floating Badge
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : AppTheme.border,
                      width: isSelected ? 2.2 : 1.2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                  ),
                  child: ClipOval(
                    child:
                        (category.imageUrl != null &&
                            category.imageUrl!.trim().isNotEmpty)
                        ? AppNetworkImage(
                            imageUrl: category.imageUrl!,
                            width: 53,
                            height: 53,
                            memCacheWidth: 150,
                            fit: BoxFit.cover,
                            errorWidget: _buildFallbackIcon(
                              category.iconKey,
                              isSelected,
                            ),
                          )
                        : _buildFallbackIcon(category.iconKey, isSelected),
                  ),
                ),
                // Micro Badge overlay (e.g. Specialist, Trending, Save 30%)
                if (category.badge != null && category.badge!.trim().isNotEmpty)
                  Positioned(
                    bottom: -3,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : const Color(0xFF9F1239),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Text(
                          category.badge!,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            // Category Name Text Below Circle
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                height: 1.15,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
