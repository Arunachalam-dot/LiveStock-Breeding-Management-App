import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product_model.dart';
import '../../widgets/app_form_widgets.dart';
import '../../services/inventory_service.dart';
import '../../services/admin_service.dart';
import '../../services/profile_service.dart';
import '../../models/inventory_model.dart';
import 'inventory_logs_screen.dart';

/// Inventory management screen
class InventoryScreen extends StatefulWidget {
  final bool openAddForm;
  const InventoryScreen({super.key, this.openAddForm = false});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();
  final _inventoryService = InventoryService();
  List<Product> _products = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _selectedFilter = 'All';
  String _searchQuery = '';

  final List<String> _filterOptions = ['All', 'STRAW', 'SEMEN', 'MEDICINE', 'OTHER'];

  @override
  void initState() {
    super.initState();
    _loadProducts();
    if (widget.openAddForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _addProduct();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      // 1. Fetch user's inventory items
      final inventoryItems = await _inventoryService.getInventory();
      
      // 2. Fetch Master Data Straw Types
      final masterStraws = await AdminService().getStrawTypes();
      
      // 3. Build master straw names set for lookup
      final masterStrawNames = <String>{};
      for (var s in masterStraws) {
        final name = (s['straw_code'] ?? '').toString().toLowerCase();
        if (name.isNotEmpty) masterStrawNames.add(name);
      }
      
      // 4. Build user inventory lookup (by product name for straws)
      final userStrawInventory = <String, InventoryItem>{};
      final otherInventory = <Product>[];
      final unmatchedUserStraws = <Product>[];
      
      for (var item in inventoryItems) {
        if (item.productType.toLowerCase() == 'straw') {
          final itemName = item.productName.toLowerCase();
          userStrawInventory[itemName] = item;
          
          // Check if this user straw matches any master data
          if (!masterStrawNames.contains(itemName)) {
            // User-added straw not in master data - add separately
            unmatchedUserStraws.add(Product.fromInventoryItem(item));
          }
        } else {
          otherInventory.add(Product.fromInventoryItem(item));
        }
      }
      
      // 5. Create merged Master Data Straws with user's stock
      final masterProducts = masterStraws.map((s) {
        final strawCode = s['straw_code'] ?? 'N/A';
        final existingInventory = userStrawInventory[strawCode.toLowerCase()];
        
        return Product(
          id: existingInventory?.id?.toString() ?? 'master_${s['id']}',
          name: strawCode,
          stock: existingInventory?.quantity ?? 0,
          category: 'straw',
          isMasterData: true,
        );
      }).toList();
      
      // 6. Merge: Master Data Straws first, then unmatched user straws, then other items
      setState(() {
        _products = [...masterProducts, ...unmatchedUserStraws, ...otherInventory];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading inventory: $e')));
      }
    }
  }

  List<Product> get _filteredProducts {
    return _products.where((p) {
      final matchesFilter =
          _selectedFilter == 'All' || p.category.toUpperCase() == _selectedFilter;
      final matchesSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }

  void _onSearch(String query) {
    setState(() => _searchQuery = query);
  }

  void _onFilterChanged(String? filter) {
    if (filter != null) {
      setState(() => _selectedFilter = filter);
    }
  }

  void _editProduct(Product product) {
    _showProductForm(product);
  }

  void _addProduct() {
    _showProductForm(null);
  }

  void _addQuantityToProduct(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddQuantityBottomSheet(
        product: product,
        onQuantityAdded: () {
          _loadProducts();
        },
      ),
    );
  }

  void _viewChangeLogs() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InventoryLogsScreen(),
      ),
    );
  }

  void _showProductForm(Product? product) {
    final isNew = product == null;
    final isMasterData = product?.isMasterData ?? false;
    final nameController = TextEditingController(text: product?.name ?? '');
    final quantityController = TextEditingController(
      text: isNew ? '' : product!.stock.toString(),
    );
    String? selectedType = isNew ? null : product?.category;
    // Ensure selectedType is valid for existing products
    const validTypes = ['straw', 'semen', 'medicine', 'other'];
    if (selectedType != null && !validTypes.contains(selectedType)) {
      selectedType = 'other';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: BottomSheetForm(
              title: isNew ? 'Add Product' : (isMasterData ? 'Update Stock' : 'Available'),
              count: isNew ? null : product!.stock,
              onSave: () async {
                final name = nameController.text.trim();
                final quantity = int.tryParse(quantityController.text) ?? 0;

                if (name.isNotEmpty) {
                  try {
                    // Fetch current user's profile ID
                    final profile = await ProfileService().getProfile();
                    final profileId = profile.id;
                    
                    if (isNew) {
                       final newItem = InventoryItem(
                        productName: name,
                        productType: selectedType ?? 'other',
                        quantity: quantity,
                        profileId: profileId,
                      );
                      await _inventoryService.addInventory(newItem);
                    } else if (isMasterData) {
                      // Master Data: Check if inventory record exists
                      final existingId = int.tryParse(product!.id);
                      if (existingId != null) {
                        // Update existing inventory record
                        final updatedItem = InventoryItem(
                          id: existingId,
                          productName: name,
                          productType: 'straw',
                          quantity: quantity,
                          profileId: profileId,
                        );
                        await _inventoryService.updateInventory(existingId, updatedItem);
                      } else {
                        // Create new inventory record for master data straw
                        final newItem = InventoryItem(
                          productName: name,
                          productType: 'straw',
                          quantity: quantity,
                          profileId: profileId,
                        );
                        await _inventoryService.addInventory(newItem);
                      }
                    } else {
                      // Regular user item update
                      final updatedItem = InventoryItem(
                        id: int.tryParse(product!.id),
                        productName: name,
                        productType: selectedType ?? 'other',
                        quantity: quantity,
                        profileId: profileId,
                      );
                       if (int.tryParse(product.id) != null) {
                          await _inventoryService.updateInventory(int.parse(product.id), updatedItem);
                       }
                    }
                    if (mounted) {
                       Navigator.pop(context);
                       _loadProducts(); // Refresh list
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
                    }
                  }
                }
              },
              children: [
                // Product Name (disabled for Master Data)
                AppTextField(
                  controller: nameController,
                  label: 'Product Name',
                  hintText: 'Enter product name',
                  enabled: !isMasterData,
                ),

                const SizedBox(height: 20),

                // Product Type Dropdown (hidden for Master Data)
                if (!isMasterData)
                  AppDropdownField<String>(
                    value: selectedType,
                    items: const ['straw', 'semen', 'medicine', 'other'],
                    itemLabel: (item) => item[0].toUpperCase() + item.substring(1),
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => selectedType = value);
                      }
                    },
                    label: 'Product Type',
                    hint: 'Select',
                  ),

                if (!isMasterData) const SizedBox(height: 20),

                // Add Quantity
                AppTextField(
                  controller: quantityController,
                  label: isMasterData ? 'Stock Quantity' : 'Add Quantity',
                  hintText: 'Enter Quantity',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          _buildTableHeader(),
          Expanded(child: _isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : _errorMessage.isNotEmpty 
                  ? Center(child: Text(_errorMessage)) 
                  : _buildProductList()),
          _buildAddButton(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'My Inventory',
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      backgroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      leading: const BackButton(color: Colors.black),
      actions: [
        IconButton(
          icon: const Icon(Icons.history, color: Colors.black),
          onPressed: _viewChangeLogs,
          tooltip: 'View Change Logs',
        ),
      ],
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          FilterDropdown<String>(
            value: _selectedFilter,
            items: _filterOptions,
            itemLabel: (item) => item == 'All' ? 'All...' : item,
            onChanged: _onFilterChanged,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SearchField(
              controller: _searchController,
              hintText: 'Search product',
              onChanged: _onSearch,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'PRODUCT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'STOCK',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          SizedBox(width: 50),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    if (_filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey.shade300),
            const SizedBox(height: 10),
            Text(
              'No products found',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _filteredProducts.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
      itemBuilder: (context, index) {
        final product = _filteredProducts[index];
        return _ProductRow(
          product: product,
          onEdit: () => _editProduct(product),
          onDelete: product.isMasterData ? null : () => _deleteProduct(product),
          onAddQuantity: int.tryParse(product.id) != null ? () => _addQuantityToProduct(product) : null,
        );
      },
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Delete Confirmation',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to permanently delete "${product.name}"?',
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF455A64), fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: const Color(0xFFD32F2F),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    
    if (confirm == true) {
      try {
        final id = int.tryParse(product.id);
        if (id != null) {
          await _inventoryService.deleteInventory(id);
          if (mounted) {
            _loadProducts();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Product deleted successfully'),
                backgroundColor: Color(0xFF66BB6A),
              ),
            );
          }
        } else {
          throw Exception('Invalid product ID');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: ${e.toString().replaceAll('Exception: ', '')}'),
              backgroundColor: const Color(0xFFEF5350),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    }
  }

  Widget _buildAddButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        child: PrimaryButton(
          label: 'Add List',
          onPressed: _addProduct,
        ),
      ),
    );
  }
}

// ADD QUANTITY BOTTOM SHEET
class _AddQuantityBottomSheet extends StatefulWidget {
  final Product product;
  final VoidCallback onQuantityAdded;

  const _AddQuantityBottomSheet({
    required this.product,
    required this.onQuantityAdded,
  });

  @override
  State<_AddQuantityBottomSheet> createState() => _AddQuantityBottomSheetState();
}

class _AddQuantityBottomSheetState extends State<_AddQuantityBottomSheet> {
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();
  final _inventoryService = InventoryService();

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final quantityToAdd = int.tryParse(_quantityController.text) ?? 0;
    final notes = _notesController.text.trim();

    if (quantityToAdd > 0) {
      try {
        final id = int.tryParse(widget.product.id);
        if (id != null) {
          await _inventoryService.addQuantityToInventory(
            id,
            quantityToAdd,
            notes: notes.isNotEmpty ? notes : null,
          );
          if (mounted) {
            Navigator.pop(context);
            widget.onQuantityAdded();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Added $quantityToAdd items to ${widget.product.name}'),
                backgroundColor: const Color(0xFF66BB6A),
              ),
            );
          }
        } else {
          throw Exception('Invalid product ID');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add quantity: $e')),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: BottomSheetForm(
        title: 'Add Quantity - ${widget.product.name}',
        onSave: _handleSave,
        children: [
          AppTextField(
            controller: _quantityController,
            label: 'Quantity to Add',
            hintText: 'Enter quantity',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _notesController,
            label: 'Notes (Optional)',
            hintText: 'e.g., Received from supplier',
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

// PRODUCT ROW WIDGET
class _ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAddQuantity;

  const _ProductRow({
    required this.product,
    required this.onEdit,
    this.onDelete,
    this.onAddQuantity,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              product.name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              product.stock.toString().padLeft(2, '0'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
          // Three-dot menu
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            color: Colors.white,
            icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
            onSelected: (value) {
              if (value == 'add_quantity' && onAddQuantity != null) onAddQuantity!();
              if (value == 'edit') onEdit();
              if (value == 'delete' && onDelete != null) onDelete!();
            },
            itemBuilder: (context) => [
              if (onAddQuantity != null)
                const PopupMenuItem(
                  value: 'add_quantity',
                  child: Row(children: [Icon(Icons.add_box_outlined, size: 18, color: Color(0xFF66BB6A)), SizedBox(width: 8), Text('Add Quantity', style: TextStyle(color: Color(0xFF66BB6A)))]),
                ),
              const PopupMenuItem(
                value: 'edit',
                child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')]),
              ),
              if (onDelete != null)
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
