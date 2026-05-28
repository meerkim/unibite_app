import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unibite3/config/theme.dart';
import 'package:unibite3/models/menu_item_model.dart';
import 'package:unibite3/widgets/common/custom_button.dart';
import 'package:unibite3/widgets/common/custom_text_field.dart';

class MenuItemForm extends StatefulWidget {
  final MenuItem? menuItem; // For editing
  final Function(Map<String, dynamic> data, File? imageFile) onSubmit;

  const MenuItemForm({
    Key? key,
    this.menuItem,
    required this.onSubmit,
  }) : super(key: key);

  @override
  State<MenuItemForm> createState() => _MenuItemFormState();
}

class _MenuItemFormState extends State<MenuItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _prepTimeController = TextEditingController();

  String _selectedCategory = 'main';
  bool _isVegetarian = false;
  bool _isVegan = false;
  bool _isGlutenFree = false;
  bool _isSpicy = false;
  bool _isAvailable = true;

  File? _imageFile;
  String? _existingImageUrl;

  final List<String> _categories = [
    'appetizer',
    'main',
    'dessert',
    'beverage',
    'side',
  ];

  @override
  void initState() {
    super.initState();

    if (widget.menuItem != null) {
      _nameController.text = widget.menuItem!.name;
      _descriptionController.text = widget.menuItem!.description;
      _priceController.text = widget.menuItem!.price.toString();
      _prepTimeController.text = widget.menuItem!.preparationTime.toString();
      _selectedCategory = widget.menuItem!.category;
      _isVegetarian = widget.menuItem!.dietary.vegetarian;
      _isVegan = widget.menuItem!.dietary.vegan;
      _isGlutenFree = widget.menuItem!.dietary.glutenFree;
      _isSpicy = widget.menuItem!.dietary.spicy;
      _isAvailable = widget.menuItem!.isAvailable;
      _existingImageUrl = widget.menuItem!.image;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _prepTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await picker.pickImage(
                  source: ImageSource.camera,
                  maxWidth: 1200,
                  imageQuality: 85,
                );
                if (image != null) {
                  setState(() {
                    _imageFile = File(image.path);
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 1200,
                  imageQuality: 85,
                );
                if (image != null) {
                  setState(() {
                    _imageFile = File(image.path);
                  });
                }
              },
            ),
            if (_imageFile != null || _existingImageUrl != null)
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.errorColor),
                title: const Text('Remove Image'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _imageFile = null;
                    _existingImageUrl = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': double.parse(_priceController.text),
      'category': _selectedCategory,
      'preparation_time': int.parse(_prepTimeController.text),
      'is_vegetarian': _isVegetarian,
      'is_vegan': _isVegan,
      'is_gluten_free': _isGlutenFree,
      'is_spicy': _isSpicy,
      'is_available': _isAvailable,
    };

    widget.onSubmit(data, _imageFile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.menuItem == null ? 'Add Menu Item' : 'Edit Menu Item'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.textSecondaryColor.withOpacity(0.3),
                  ),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      )
                    : _existingImageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(_existingImageUrl!,
                                fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 64,
                                color: AppTheme.textSecondaryColor
                                    .withOpacity(0.5),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tap to add image',
                                style: TextStyle(
                                    color: AppTheme.textSecondaryColor),
                              ),
                            ],
                          ),
              ),
            ),

            const SizedBox(height: 24),

            // Name
            CustomTextField(
              label: 'Item Name',
              hint: 'e.g., Chicken Adobo',
              controller: _nameController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter item name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Description
            CustomTextField(
              label: 'Description',
              hint: 'Describe your dish...',
              controller: _descriptionController,
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter description';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Price & Prep Time
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Price (₱)',
                    hint: '0.00',
                    controller: _priceController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Prep Time (min)',
                    hint: '15',
                    controller: _prepTimeController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Category
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((category) {
                final isSelected = _selectedCategory == category;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryColor
                            : AppTheme.textSecondaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      category[0].toUpperCase() + category.substring(1),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppTheme.textPrimaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Dietary Options
            const Text(
              'Dietary Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 12),

            _buildCheckboxTile('🌱 Vegetarian', _isVegetarian, (value) {
              setState(() => _isVegetarian = value);
            }),

            _buildCheckboxTile('🥬 Vegan', _isVegan, (value) {
              setState(() => _isVegan = value);
            }),

            _buildCheckboxTile('🌾 Gluten-Free', _isGlutenFree, (value) {
              setState(() => _isGlutenFree = value);
            }),

            _buildCheckboxTile('🌶️ Spicy', _isSpicy, (value) {
              setState(() => _isSpicy = value);
            }),

            const SizedBox(height: 16),

            // Availability
            _buildCheckboxTile('✅ Available for Order', _isAvailable, (value) {
              setState(() => _isAvailable = value);
            }),

            const SizedBox(height: 32),

            // Submit Button
            CustomButton(
              text: widget.menuItem == null ? 'Add Item' : 'Update Item',
              onPressed: _handleSubmit,
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxTile(
      String title, bool value, Function(bool) onChanged) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      onChanged: (newValue) => onChanged(newValue ?? false),
      activeColor: AppTheme.primaryColor,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}
