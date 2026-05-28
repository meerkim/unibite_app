import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/models/order_model.dart';
import 'package:unibite3/services/order_service.dart';
import 'package:unibite3/providers/order_provider.dart';
import 'package:unibite3/widgets/common/loading_widget.dart';
import 'package:unibite3/widgets/common/custom_button.dart';
import 'package:unibite3/screens/shared/chat_screen.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  final bool isVendorView;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    required this.isVendorView,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  Order? _order;
  bool _isLoading = true;
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  Future<void> _fetchOrderDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final order = await OrderService.getOrderDetails(
        widget.orderId,
        isVendor: widget.isVendorView,
      );

      if (!mounted) return;

      setState(() {
        _order = order;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAcceptOrder() async {
    setState(() => _isProcessing = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final success = await orderProvider.acceptOrder(widget.orderId);

    if (!mounted) return;

    setState(() => _isProcessing = false);

    if (success) {
      _fetchOrderDetails();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order accepted successfully'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderProvider.errorMessage ?? 'Failed to accept order'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _handleRejectOrder() async {
    final reason = await _showRejectDialog();
    if (reason == null || reason.isEmpty) return;
    if (!mounted) return;

    setState(() => _isProcessing = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final success = await orderProvider.rejectOrder(widget.orderId, reason);

    if (!mounted) return;

    setState(() => _isProcessing = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order rejected'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<void> _handleUpdateStatus(String status) async {
    DateTime? pickupTime;

    if (status == 'ready') {
      pickupTime = await _showPickupTimeDialog();
      if (pickupTime == null) return;
      if (!mounted) return;
    }

    setState(() => _isProcessing = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final success = await orderProvider.updateOrderStatus(
      widget.orderId,
      status,
      estimatedPickupTime: pickupTime,
    );

    if (!mounted) return;

    setState(() => _isProcessing = false);

    if (success) {
      _fetchOrderDetails();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order marked as ${_order?.getStatusDisplay()}'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Future<void> _handleCancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    setState(() => _isProcessing = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final success = await orderProvider.cancelOrder(
      widget.orderId,
      reason: 'Cancelled by customer',
    );

    if (!mounted) return;

    setState(() => _isProcessing = false);

    if (success) {
      Navigator.pop(context);
    }
  }

  Future<void> _handleRateOrder() async {
    double rating = 5.0;
    final reviewController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rate Your Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('How was your experience?'),
            const SizedBox(height: 16),
            RatingBar.builder(
              initialRating: 5,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
              itemBuilder: (context, _) => const Icon(
                Icons.star,
                color: AppTheme.accentColor,
              ),
              onRatingUpdate: (value) {
                rating = value;
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reviewController,
              decoration: const InputDecoration(
                hintText: 'Write a review (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (result != true) {
      reviewController.dispose();
      return;
    }
    if (!mounted) {
      reviewController.dispose();
      return;
    }

    setState(() => _isProcessing = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final success = await orderProvider.rateOrder(
      widget.orderId,
      rating.toInt(),
      review: reviewController.text.trim(),
    );

    if (!mounted) {
      reviewController.dispose();
      return;
    }

    setState(() => _isProcessing = false);
    reviewController.dispose();

    if (success) {
      _fetchOrderDetails();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you for your rating!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Future<String?> _showRejectDialog() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Order'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Reason for rejection',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<DateTime?> _showPickupTimeDialog() async {
    final now = DateTime.now();
    final initialDateTime = now.add(const Duration(minutes: 15));
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDateTime),
    );

    if (selectedTime == null) return null;

    return DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_order?.orderNumber ?? 'Order Details'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(orderId: widget.orderId),
                ),
              );
            },
            icon: const Icon(Icons.chat_outlined),
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading order details...')
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : _buildOrderDetails(),
      bottomNavigationBar: _buildActionButtons(),
    );
  }

  Widget _buildOrderDetails() {
    if (_order == null) return const SizedBox.shrink();

    return RefreshIndicator(
      onRefresh: _fetchOrderDetails,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status Card
          _buildStatusCard(),

          const SizedBox(height: 16),

          // Customer/Vendor Info
          _buildPartyInfo(),

          const SizedBox(height: 16),

          // Order Items
          _buildOrderItems(),

          const SizedBox(height: 16),

          // Special Instructions
          if (_order!.specialInstructions != null &&
              _order!.specialInstructions!.isNotEmpty)
            _buildSpecialInstructions(),

          const SizedBox(height: 16),

          // Order Summary
          _buildOrderSummary(),

          const SizedBox(height: 16),

          // Order Timeline
          _buildOrderTimeline(),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    Color statusColor = _getStatusColor(_order!.status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(
            _getStatusIcon(_order!.status),
            size: 48,
            color: statusColor,
          ),
          const SizedBox(height: 12),
          Text(
            _order!.getStatusDisplay(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            timeago.format(_order!.updatedAt),
            style: TextStyle(
              fontSize: 14,
              color: statusColor.withValues(alpha: 0.7),
            ),
          ),
          if (_order!.estimatedPickupTime != null) ...[
            const SizedBox(height: 8),
            Text(
              'Estimated Pickup: ${_formatTime(_order!.estimatedPickupTime!)}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPartyInfo() {
    final name = widget.isVendorView
        ? _order!.customer.name
        : (_order!.vendor.businessName ?? _order!.vendor.name);
    final phone =
        widget.isVendorView ? _order!.customer.phone : _order!.vendor.phone;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Icon(
                widget.isVendorView ? Icons.person : Icons.store,
                color: AppTheme.primaryColor,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone,
                          size: 16, color: AppTheme.textSecondaryColor),
                      const SizedBox(width: 4),
                      Text(
                        phone,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                  if (!widget.isVendorView &&
                      _order!.vendor.address != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 16, color: AppTheme.textSecondaryColor),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _order!.vendor.address!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItems() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Items',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ..._order!.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '₱${item.price.toStringAsFixed(2)} x ${item.quantity}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₱${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialInstructions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.notes, color: AppTheme.primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  'Special Instructions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _order!.specialInstructions!,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(fontSize: 16),
                ),
                Text(
                  '₱${_order!.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '₱${_order!.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderTimeline() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Timeline',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTimelineItem(
              'Order Placed',
              _formatDateTime(_order!.createdAt),
              true,
            ),
            if (_order!.status != 'pending')
              _buildTimelineItem(
                'Order Accepted',
                'By vendor',
                true,
              ),
            if (['preparing', 'ready', 'completed'].contains(_order!.status))
              _buildTimelineItem(
                'Preparing',
                'Food is being prepared',
                true,
              ),
            if (['ready', 'completed'].contains(_order!.status))
              _buildTimelineItem(
                'Ready for Pickup',
                _order!.estimatedPickupTime != null
                    ? _formatDateTime(_order!.estimatedPickupTime!)
                    : 'Ready',
                true,
              ),
            if (_order!.status == 'completed')
              _buildTimelineItem(
                'Completed',
                _order!.actualPickupTime != null
                    ? _formatDateTime(_order!.actualPickupTime!)
                    : 'Picked up',
                true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String title, String subtitle, bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            isCompleted ? Icons.check_circle : Icons.circle_outlined,
            color: isCompleted
                ? AppTheme.successColor
                : AppTheme.textSecondaryColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isCompleted
                        ? AppTheme.textPrimaryColor
                        : AppTheme.textSecondaryColor,
                  ),
                ),
                Text(
                  subtitle,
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
    );
  }

  Widget? _buildActionButtons() {
    if (_order == null || _isProcessing) return null;

    if (widget.isVendorView) {
      // Vendor Actions
      if (_order!.status == 'pending') {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Reject',
                    onPressed: _handleRejectOrder,
                    isOutlined: true,
                    color: AppTheme.errorColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Accept',
                    onPressed: _handleAcceptOrder,
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (_order!.status == 'accepted') {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              text: 'Start Preparing',
              onPressed: () => _handleUpdateStatus('preparing'),
            ),
          ),
        );
      } else if (_order!.status == 'preparing') {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              text: 'Mark as Ready',
              onPressed: () => _handleUpdateStatus('ready'),
            ),
          ),
        );
      } else if (_order!.status == 'ready') {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              text: 'Complete Order',
              onPressed: () => _handleUpdateStatus('completed'),
              icon: Icons.check_circle,
            ),
          ),
        );
      }
    } else {
      // Customer Actions
      if (_order!.status == 'pending' || _order!.status == 'accepted') {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              text: 'Cancel Order',
              onPressed: _handleCancelOrder,
              color: AppTheme.errorColor,
            ),
          ),
        );
      } else if (_order!.status == 'completed' && _order!.rating == null) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: CustomButton(
              text: 'Rate Order',
              onPressed: _handleRateOrder,
              icon: Icons.star,
            ),
          ),
        );
      }
    }

    return null;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.accentColor;
      case 'accepted':
      case 'preparing':
        return AppTheme.secondaryColor;
      case 'ready':
      case 'completed':
        return AppTheme.successColor;
      case 'cancelled':
      case 'rejected':
      case 'noshow':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondaryColor;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'accepted':
        return Icons.check_circle;
      case 'preparing':
        return Icons.restaurant;
      case 'ready':
        return Icons.shopping_bag;
      case 'completed':
        return Icons.check_circle_outline;
      case 'cancelled':
      case 'rejected':
        return Icons.cancel;
      case 'noshow':
        return Icons.error_outline;
      default:
        return Icons.info;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${_formatTime(dateTime)}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}
