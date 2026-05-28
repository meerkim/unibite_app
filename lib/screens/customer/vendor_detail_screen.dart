import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/models/user_model.dart';
import 'package:unibite3/models/menu_item_model.dart';
import 'package:unibite3/services/api_service.dart';
import 'package:unibite3/widgets/common/loading_widget.dart';
import 'package:unibite3/widgets/common/empty_state.dart';
import 'package:unibite3/widgets/customer/menu_item_card.dart';
import 'package:provider/provider.dart';
import 'package:unibite3/providers/cart_provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class VendorDetailScreen extends StatefulWidget {
  final int vendorId;

  const VendorDetailScreen({Key? key, required this.vendorId})
      : super(key: key);

  @override
  State<VendorDetailScreen> createState() => _VendorDetailScreenState();
}

class _VendorDetailScreenState extends State<VendorDetailScreen>
    with SingleTickerProviderStateMixin {
  User? _vendor;
  List<MenuItem> _menuItems = [];
  bool _isLoading = true;
  String? _errorMessage;
  TabController? _tabController;

  final List<String> _categories = [
    'All',
    'Appetizer',
    'Main',
    'Dessert',
    'Beverage',
    'Side'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _fetchVendorDetails();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchVendorDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Fetch vendor details
      final vendorEndpoint =
          ApiConfig.vendorDetail.replaceAll('{id}', widget.vendorId.toString());
      final vendorResponse = await ApiService.get(vendorEndpoint);

      // Fetch vendor menu
      final menuEndpoint =
          ApiConfig.vendorMenu.replaceAll('{id}', widget.vendorId.toString());
      final menuResponse = await ApiService.get(menuEndpoint);

      if (vendorResponse['success'] && menuResponse['success']) {
        setState(() {
          _vendor = User.fromJson(vendorResponse['data']);
          _menuItems = (menuResponse['data'] as List)
              .map((json) => MenuItem.fromJson(json))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<MenuItem> _getFilteredItems(String category) {
    if (category == 'All') return _menuItems;
    return _menuItems
        .where((item) => item.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  void _addToCart(MenuItem menuItem) {
    try {
      Provider.of<CartProvider>(context, listen: false).addItem(menuItem);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${menuItem.name} added to cart'),
          backgroundColor: AppTheme.successColor,
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'VIEW CART',
            textColor: Colors.white,
            onPressed: () {
              // Navigate to cart
            },
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const LoadingWidget(message: 'Loading vendor details...')
          : _errorMessage != null
              ? EmptyState(
                  icon: Icons.error_outline,
                  title: 'Error',
                  message: _errorMessage!,
                  buttonText: 'Retry',
                  onButtonPressed: _fetchVendorDetails,
                )
              : CustomScrollView(
                  slivers: [
                    // App Bar with Image
                    SliverAppBar(
                      expandedHeight: 250,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        background: _vendor?.vendorDetails?.logo != null
                            ? CachedNetworkImage(
                                imageUrl: _vendor!.vendorDetails!.logo!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: AppTheme.backgroundColor,
                                ),
                              )
                            : Container(
                                color: AppTheme.backgroundColor,
                                child: const Icon(
                                  Icons.restaurant,
                                  size: 80,
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                      ),
                    ),

                    // Vendor Info
                    SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name & Rating
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _vendor?.vendorDetails?.businessName ??
                                        _vendor?.name ??
                                        '',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimaryColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.accentColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: AppTheme.accentColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _vendor?.vendorDetails?.rating
                                                .toStringAsFixed(1) ??
                                            '0.0',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textPrimaryColor,
                                        ),
                                      ),
                                      Text(
                                        ' (${_vendor?.vendorDetails?.totalRatings ?? 0})',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Cuisine Types
                            if (_vendor
                                    ?.vendorDetails?.cuisineTypes.isNotEmpty ??
                                false)
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _vendor!.vendorDetails!.cuisineTypes
                                    .map((cuisine) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      cuisine,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),

                            const SizedBox(height: 16),

                            // Address
                            if (_vendor?.vendorDetails?.address != null)
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _vendor!.vendorDetails!.address,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppTheme.textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                            const SizedBox(height: 16),

                            // Description
                            if (_vendor?.vendorDetails?.description != null)
                              Text(
                                _vendor!.vendorDetails!.description!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondaryColor,
                                  height: 1.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Category Tabs
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _SliverAppBarDelegate(
                        TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          indicatorColor: AppTheme.primaryColor,
                          labelColor: AppTheme.primaryColor,
                          unselectedLabelColor: AppTheme.textSecondaryColor,
                          tabs: _categories.map((category) {
                            return Tab(text: category);
                          }).toList(),
                        ),
                      ),
                    ),

                    // Menu Items
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height,
                        child: TabBarView(
                          controller: _tabController,
                          children: _categories.map((category) {
                            final items = _getFilteredItems(category);

                            if (items.isEmpty) {
                              return const EmptyState(
                                icon: Icons.fastfood_outlined,
                                title: 'No Items',
                                message: 'No items in this category',
                              );
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                return MenuItemCard(
                                  menuItem: items[index],
                                  onTap: () {
                                    // TODO: Show menu item details
                                  },
                                  onAddToCart: () {
                                    _addToCart(items[index]);
                                  },
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

// Custom SliverAppBarDelegate for TabBar
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppTheme.surfaceColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
