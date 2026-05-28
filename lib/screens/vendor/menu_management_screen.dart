import 'package:flutter/material.dart';
import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/models/menu_item_model.dart';
import 'package:unibite3/services/api_service.dart';
import 'package:unibite3/widgets/common/loading_widget.dart';
import 'package:unibite3/widgets/common/empty_state.dart';
import 'package:unibite3/widgets/customer/menu_item_card.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({Key? key}) : super(key: key);

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  List<MenuItem> _menuItems = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMenuItems();
  }

  Future<void> _fetchMenuItems() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.get(ApiConfig.menuItems);

      if (response['success']) {
        setState(() {
          _menuItems = (response['data'] as List)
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

  Future<void> _toggleAvailability(MenuItem item) async {
    try {
      final endpoint = '${ApiConfig.menuItems}/${item.id}/toggle-availability';
      final response = await ApiService.post(endpoint, {});

      if (response['success']) {
        _fetchMenuItems();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              item.isAvailable
                  ? 'Item marked as unavailable'
                  : 'Item marked as available',
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _deleteMenuItem(MenuItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final endpoint = '${ApiConfig.menuItems}/${item.id}';
      final response = await ApiService.delete(endpoint);

      if (response['success']) {
        _fetchMenuItems();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item deleted successfully'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Management'),
        actions: [
          IconButton(
            onPressed: _fetchMenuItems,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Navigate to add menu item screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Add menu item feature coming soon!'),
            ),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading menu items...')
          : _errorMessage != null
              ? EmptyState(
                  icon: Icons.error_outline,
                  title: 'Error',
                  message: _errorMessage!,
                  buttonText: 'Retry',
                  onButtonPressed: _fetchMenuItems,
                )
              : _menuItems.isEmpty
                  ? EmptyState(
                      icon: Icons.restaurant_menu_outlined,
                      title: 'No Menu Items',
                      message: 'Start by adding items to your menu',
                      buttonText: 'Add Item',
                      onButtonPressed: () {
                        // TODO: Navigate to add menu item
                      },
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchMenuItems,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: _menuItems.length,
                        itemBuilder: (context, index) {
                          final item = _menuItems[index];

                          return MenuItemCard(
                            menuItem: item,
                            onTap: () {
                              _showMenuItemOptions(item);
                            },
                          );
                        },
                      ),
                    ),
    );
  }

  void _showMenuItemOptions(MenuItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                item.isAvailable ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.primaryColor,
              ),
              title: Text(
                item.isAvailable ? 'Mark as Unavailable' : 'Mark as Available',
              ),
              onTap: () {
                Navigator.pop(context);
                _toggleAvailability(item);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: AppTheme.secondaryColor),
              title: const Text('Edit Item'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to edit screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Edit feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppTheme.errorColor),
              title: const Text('Delete Item'),
              onTap: () {
                Navigator.pop(context);
                _deleteMenuItem(item);
              },
            ),
          ],
        ),
      ),
    );
  }
}
