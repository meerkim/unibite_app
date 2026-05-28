import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/providers/order_provider.dart';
import 'package:unibite3/widgets/common/loading_widget.dart';
import 'package:unibite3/widgets/common/empty_state.dart';
import 'package:unibite3/widgets/customer/order_card.dart';
import 'package:unibite3/screens/shared/order_detail_screen.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({Key? key}) : super(key: key);

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    await Provider.of<OrderProvider>(context, listen: false)
        .fetchCustomerOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondaryColor,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading) {
            return const LoadingWidget(message: 'Loading orders...');
          }

          if (orderProvider.errorMessage != null) {
            return EmptyState(
              icon: Icons.error_outline,
              title: 'Error',
              message: orderProvider.errorMessage!,
              buttonText: 'Retry',
              onButtonPressed: _fetchOrders,
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // Active Orders
              _buildOrdersList(orderProvider.activeOrders, isActive: true),

              // Completed Orders
              _buildOrdersList(orderProvider.completedOrders, isActive: false),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrdersList(List orders, {required bool isActive}) {
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_outlined,
        title: isActive ? 'No Active Orders' : 'No Completed Orders',
        message: isActive
            ? 'You don\'t have any active orders at the moment.'
            : 'Your completed orders will appear here.',
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchOrders,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return OrderCard(
            order: order,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderDetailScreen(
                    orderId: order.id,
                    isVendorView: false,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
