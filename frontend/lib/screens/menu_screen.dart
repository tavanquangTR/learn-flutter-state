import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/menu_item.dart';
import '../services/menu_service.dart';
import '../services/table_service.dart';
import '../providers/cart_provider.dart';
import 'my_orders_screen.dart';

class MenuScreen extends StatefulWidget {
  final String? qrToken;
  final int? tableId;

  const MenuScreen({super.key, this.qrToken, this.tableId});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final MenuService _menuService = MenuService();
  final TableService _tableService = TableService();

  List<MenuItem> _menuItems = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeSession();
  }

  Future<void> _initializeSession() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    // まず保存されたセッション情報を確認
    final hasStoredSession = await cartProvider.loadSessionInfo();

    // Check if tableId is provided (direct URL access for development)
    if (widget.tableId != null) {
      // セッション情報が既に存在し、同じテーブルIDの場合は再利用
      if (hasStoredSession && cartProvider.tableId == widget.tableId) {
        await _loadMenuItems();
        return;
      }
      // 異なるテーブルIDの場合は新しいセッションを作成
      await _initSessionByTableId(widget.tableId!);
      return;
    }

    // セッション情報が存在する場合は再利用
    if (hasStoredSession) {
      await _loadMenuItems();
      return;
    }

    // Otherwise, use QR token
    if (widget.qrToken == null) {
      setState(() {
        _error = 'テーブルIDまたはQRトークンが必要です\n例: /order?tableId=1';
        _isLoading = false;
      });
      return;
    }

    try {
      // Validate QR code and get session token
      final result = await _tableService.validateQrCode(widget.qrToken!);

      if (result['valid'] == true) {
        await cartProvider.setSessionInfo(
          result['sessionToken'],
          result['tableId'],
          result['tableNumber'],
        );

        await _loadMenuItems();
      } else {
        throw Exception('Invalid QR code');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _initSessionByTableId(int tableId) async {
    try {
      final result = await _tableService.initSessionByTableId(tableId);

      if (result['valid'] == true) {
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        await cartProvider.setSessionInfo(
          result['sessionToken'],
          result['tableId'],
          result['tableNumber'],
        );

        await _loadMenuItems();
      } else {
        throw Exception('テーブルの初期化に失敗しました');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMenuItems() async {
    try {
      final items = await _menuService.getAvailableMenuItems();
      setState(() {
        _menuItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Table ${cartProvider.tableNumber ?? ""}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              if (cartProvider.sessionToken != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyOrdersScreen(
                      sessionToken: cartProvider.sessionToken!,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('セッション情報が見つかりません'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            tooltip: '注文履歴',
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => context.push('/cart'),
              ),
              if (cartProvider.itemCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cartProvider.itemCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _menuItems.isEmpty
          ? const Center(child: Text('No menu items available'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemCount: _menuItems.length,
              itemBuilder: (context, index) {
                final item = _menuItems[index];
                return _MenuItemCard(
                  menuItem: item,
                  onAddToCart: () => cartProvider.addItem(item),
                );
              },
            ),
      floatingActionButton: cartProvider.itemCount > 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/cart'),
              icon: const Icon(Icons.shopping_cart),
              label: Text('Cart (${cartProvider.itemCount})'),
            )
          : null,
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItem menuItem;
  final VoidCallback onAddToCart;

  const _MenuItemCard({
    required this.menuItem,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
              child: menuItem.imageUrl != null
                  ? Image.network(
                      menuItem.imageUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.restaurant, size: 64);
                      },
                    )
                  : const Center(
                      child: Icon(Icons.restaurant, size: 64),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  menuItem.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  menuItem.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '¥${menuItem.price.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: onAddToCart,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
