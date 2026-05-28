import 'package:flutter/material.dart';
import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/models/user_model.dart';
import 'package:unibite3/services/api_service.dart';
import 'package:unibite3/widgets/common/loading_widget.dart';
import 'package:unibite3/widgets/common/empty_state.dart';
import 'package:unibite3/widgets/customer/vendor_card.dart';
import 'package:unibite3/screens/customer/vendor_detail_screen.dart';

class VendorsScreen extends StatefulWidget {
  const VendorsScreen({Key? key}) : super(key: key);

  @override
  State<VendorsScreen> createState() => _VendorsScreenState();
}

class _VendorsScreenState extends State<VendorsScreen> {
  List<User> _vendors = [];
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchVendors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchVendors({String? search}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      String endpoint = ApiConfig.vendors;
      if (search != null && search.isNotEmpty) {
        endpoint += '?search=$search';
      }

      final response = await ApiService.get(endpoint);

      if (response['success']) {
        final List<dynamic> data = response['data'];
        setState(() {
          _vendors = data.map((json) => User.fromJson(json)).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Vendors'),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Filter/Sort
            },
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search vendors...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _fetchVendors();
                        },
                      )
                    : null,
              ),
              onSubmitted: (value) {
                _fetchVendors(search: value);
              },
            ),
          ),

          // Vendors List
          Expanded(
            child: _isLoading
                ? const LoadingWidget(message: 'Loading vendors...')
                : _errorMessage != null
                    ? EmptyState(
                        icon: Icons.error_outline,
                        title: 'Error',
                        message: _errorMessage!,
                        buttonText: 'Retry',
                        onButtonPressed: _fetchVendors,
                      )
                    : _vendors.isEmpty
                        ? const EmptyState(
                            icon: Icons.store_outlined,
                            title: 'No Vendors Found',
                            message:
                                'There are no vendors available at the moment.',
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchVendors,
                            child: ListView.builder(
                              itemCount: _vendors.length,
                              itemBuilder: (context, index) {
                                final vendor = _vendors[index];
                                return VendorCard(
                                  vendor: vendor,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            VendorDetailScreen(
                                          vendorId: vendor.id,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
