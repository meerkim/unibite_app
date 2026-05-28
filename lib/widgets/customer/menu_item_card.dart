import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/models/menu_item_model.dart';

class MenuItemCard extends StatelessWidget {
  final MenuItem menuItem;
  final VoidCallback onTap;
  final VoidCallback? onAddToCart;

  const MenuItemCard({
    Key? key,
    required this.menuItem,
    required this.onTap,
    this.onAddToCart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: menuItem.image != null
                    ? CachedNetworkImage(
                        imageUrl: menuItem.image!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 100,
                          height: 100,
                          color: AppTheme.backgroundColor,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 100,
                          height: 100,
                          color: AppTheme.backgroundColor,
                          child: const Icon(Icons.fastfood, size: 40),
                        ),
                      )
                    : Container(
                        width: 100,
                        height: 100,
                        color: AppTheme.backgroundColor,
                        child: const Icon(
                          Icons.fastfood,
                          size: 40,
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
              ),

              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      menuItem.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Description
                    Text(
                      menuItem.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Dietary Info
                    Wrap(
                      spacing: 4,
                      children: [
                        if (menuItem.dietary.vegetarian)
                          _buildDietTag('🌱', 'Veg'),
                        if (menuItem.dietary.vegan)
                          _buildDietTag('🥬', 'Vegan'),
                        if (menuItem.dietary.spicy)
                          _buildDietTag('🌶️', 'Spicy'),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Price & Add Button
                    Row(
                      children: [
                        Text(
                          '₱${menuItem.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const Spacer(),
                        if (onAddToCart != null && menuItem.isAvailable)
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: onAddToCart,
                                borderRadius: BorderRadius.circular(8),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.add_shopping_cart,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDietTag(String emoji, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$emoji $label',
        style: const TextStyle(
          fontSize: 11,
          color: AppTheme.successColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
