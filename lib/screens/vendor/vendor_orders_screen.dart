import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/providers/order_provider.dart';
import 'package:unibite3/widgets/common/loading_widget.dart';
import 'package:unibite3/widgets/common/empty_state.dart';
import 'package:unibite3/widgets/customer/order_card.dart';
import 'package:unibite3/screens/shared/order_detail_screen.dart';

class VendorOrdersScreen extends StatefulWidget {
  const VendorOrdersScreen({Key? key}) : super(key: key);

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    await Provider.of<OrderProvider>(context, listen: false)
        .fetchVendorOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondaryColor,
          tabs: const [
            Tab(text: 'Pending'),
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

          final pendingOrders =
              orderProvider.orders.where((o) => o.status == 'pending').toList();
          final activeOrders = orderProvider.orders
              .where(
                  (o) => ['accepted', 'preparing', 'ready'].contains(o.status))
              .toList();
          final completedOrders = orderProvider.completedOrders;

          return TabBarView(
            controller: _tabController,
            children: [
              _buildOrdersList(pendingOrders, 'No pending orders'),
              _buildOrdersList(activeOrders, 'No active orders'),
              _buildOrdersList(completedOrders, 'No completed orders'),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrdersList(List orders, String emptyMessage) {
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_outlined,
        title: 'No Orders',
        message: emptyMessage,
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
            isVendorView: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderDetailScreen(
                    orderId: order.id,
                    isVendorView: true,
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
