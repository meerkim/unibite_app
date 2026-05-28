import 'package:flutter/material.dart';
import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/models/vendor_model.dart';
import 'package:unibite3/models/menu_item_model.dart';
import 'package:unibite3/services/api_service.dart';
import 'package:unibite3/services/location_service.dart';

class VendorProvider with ChangeNotifier {
  List<Vendor> _vendors = [];
  Vendor? _selectedVendor;
  List<MenuItem> _vendorMenu = [];

  bool _isLoading = false;
  bool _isLoadingMenu = false;
  String? _errorMessage;

  // User location for distance calculation
  double? _userLatitude;
  double? _userLongitude;

  // Filters
  String? _searchQuery;
  String? _selectedCuisine;
  double? _minRating;
  double? _maxDistance; // in km

  // Getters
  List<Vendor> get vendors => _vendors;
  Vendor? get selectedVendor => _selectedVendor;
  List<MenuItem> get vendorMenu => _vendorMenu;
  bool get isLoading => _isLoading;
  bool get isLoadingMenu => _isLoadingMenu;
  String? get errorMessage => _errorMessage;

  // Filtered vendors
  List<Vendor> get filteredVendors {
    var filtered = _vendors;

    // Search filter
    if (_searchQuery != null && _searchQuery!.isNotEmpty) {
      filtered = filtered.where((vendor) {
        return vendor.details.businessName
                .toLowerCase()
                .contains(_searchQuery!.toLowerCase()) ||
            vendor.name.toLowerCase().contains(_searchQuery!.toLowerCase());
      }).toList();
    }

    // Cuisine filter
    if (_selectedCuisine != null) {
      filtered = filtered.where((vendor) {
        return vendor.details.cuisineTypes.contains(_selectedCuisine);
      }).toList();
    }

    // Rating filter
    if (_minRating != null) {
      filtered = filtered.where((vendor) {
        return vendor.details.rating >= _minRating!;
      }).toList();
    }

    // Distance filter
    if (_maxDistance != null &&
        _userLatitude != null &&
        _userLongitude != null) {
      filtered = filtered.where((vendor) {
        if (vendor.details.latitude != null &&
            vendor.details.longitude != null) {
          final distance = LocationService.calculateDistance(
            _userLatitude!,
            _userLongitude!,
            vendor.details.latitude!,
            vendor.details.longitude!,
          );
          return distance <= _maxDistance!;
        }
        return false;
      }).toList();
    }

    return filtered;
  }

  // Fetch all vendors
  Future<void> fetchVendors({String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String endpoint = ApiConfig.vendors;

      List<String> queryParams = [];
      if (search != null && search.isNotEmpty) {
        queryParams.add('search=$search');
      }
      if (_selectedCuisine != null) {
        queryParams.add('cuisine=$_selectedCuisine');
      }
      if (_minRating != null) {
        queryParams.add('min_rating=$_minRating');
      }
      if (_userLatitude != null && _userLongitude != null) {
        queryParams.add('latitude=$_userLatitude');
        queryParams.add('longitude=$_userLongitude');
      }

      if (queryParams.isNotEmpty) {
        endpoint += '?${queryParams.join('&')}';
      }

      final response = await ApiService.get(endpoint, needsAuth: false);

      if (response['success']) {
        _vendors = (response['data'] as List)
            .map((json) => Vendor.fromJson(json))
            .toList();

        // Calculate distances if user location is available
        if (_userLatitude != null && _userLongitude != null) {
          _calculateDistances();
        }

        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch vendor details
  Future<void> fetchVendorDetails(int vendorId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final endpoint =
          ApiConfig.vendorDetail.replaceAll('{id}', vendorId.toString());
      final response = await ApiService.get(endpoint, needsAuth: false);

      if (response['success']) {
        _selectedVendor = Vendor.fromJson(response['data']);
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch vendor menu
  Future<void> fetchVendorMenu(int vendorId, {String? category}) async {
    _isLoadingMenu = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String endpoint =
          ApiConfig.vendorMenu.replaceAll('{id}', vendorId.toString());

      if (category != null && category != 'All') {
        endpoint += '?category=${category.toLowerCase()}';
      }

      final response = await ApiService.get(endpoint, needsAuth: false);

      if (response['success']) {
        _vendorMenu = (response['data'] as List)
            .map((json) => MenuItem.fromJson(json))
            .toList();
        _isLoadingMenu = false;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingMenu = false;
      notifyListeners();
    }
  }

  // Get featured vendors
  Future<void> fetchFeaturedVendors() async {
    try {
      final response = await ApiService.get('${ApiConfig.vendors}/featured',
          needsAuth: false);

      if (response['success']) {
        _vendors = (response['data'] as List)
            .map((json) => Vendor.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching featured vendors: $e');
    }
  }

  // Set user location
  Future<void> setUserLocation() async {
    try {
      final position = await LocationService.getCurrentLocation();
      if (position != null) {
        _userLatitude = position.latitude;
        _userLongitude = position.longitude;
        _calculateDistances();
        notifyListeners();
      }
    } catch (e) {
      print('Error setting user location: $e');
    }
  }

  // Calculate distances for all vendors
  void _calculateDistances() {
    if (_userLatitude == null || _userLongitude == null) return;

    for (var vendor in _vendors) {
      if (vendor.details.latitude != null && vendor.details.longitude != null) {
        // This would ideally update the vendor object
        // For now, distance is calculated on-the-fly
      }
    }
  }

  // Set filters
  void setSearchQuery(String? query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCuisineFilter(String? cuisine) {
    _selectedCuisine = cuisine;
    notifyListeners();
  }

  void setRatingFilter(double? rating) {
    _minRating = rating;
    notifyListeners();
  }

  void setDistanceFilter(double? distance) {
    _maxDistance = distance;
    notifyListeners();
  }

  // Clear filters
  void clearFilters() {
    _searchQuery = null;
    _selectedCuisine = null;
    _minRating = null;
    _maxDistance = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Sort vendors
  void sortVendors(String sortBy) {
    switch (sortBy) {
      case 'rating':
        _vendors.sort((a, b) => b.details.rating.compareTo(a.details.rating));
        break;
      case 'distance':
        if (_userLatitude != null && _userLongitude != null) {
          _vendors.sort((a, b) {
            if (a.details.latitude == null || a.details.longitude == null)
              return 1;
            if (b.details.latitude == null || b.details.longitude == null)
              return -1;

            final distanceA = LocationService.calculateDistance(
              _userLatitude!,
              _userLongitude!,
              a.details.latitude!,
              a.details.longitude!,
            );
            final distanceB = LocationService.calculateDistance(
              _userLatitude!,
              _userLongitude!,
              b.details.latitude!,
              b.details.longitude!,
            );
            return distanceA.compareTo(distanceB);
          });
        }
        break;
      case 'name':
        _vendors.sort(
            (a, b) => a.details.businessName.compareTo(b.details.businessName));
        break;
    }
    notifyListeners();
  }
}
