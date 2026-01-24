import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../config/api_config.dart';
import '../models/order.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String adminToken;

  const AdminDashboardScreen({super.key, required this.adminToken});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<Order> _orders = [];
  Map<String, dynamic>? _statistics;
  bool _isLoading = true;
  String? _error;
  Timer? _refreshTimer;
  String _filterStatus = 'ALL';

  @override
  void initState() {
    super.initState();
    _loadData();
    // 5秒ごとに自動更新
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      // 統計情報を取得
      final statsResponse = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/admin/statistics'),
      );

      // 注文を取得（フィルター適用）
      Uri ordersUri;
      if (_filterStatus == 'ALL') {
        ordersUri = Uri.parse('${ApiConfig.baseUrl}/admin/orders');
      } else {
        ordersUri = Uri.parse(
            '${ApiConfig.baseUrl}/admin/orders/status/$_filterStatus');
      }

      final ordersResponse = await http.get(ordersUri);

      if (statsResponse.statusCode == 200 && ordersResponse.statusCode == 200) {
        final stats = json.decode(statsResponse.body);
        final List<dynamic> ordersData =
            json.decode(utf8.decode(ordersResponse.bodyBytes));

        setState(() {
          _statistics = stats;
          _orders = ordersData.map((json) => Order.fromJson(json)).toList();
          _orders.sort((a, b) => b.id.compareTo(a.id));
          _isLoading = false;
          _error = null;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'エラー: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateOrderStatus(int orderId, String newStatus) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/admin/orders/$orderId/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': newStatus}),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ステータスを更新しました'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
      } else {
        throw Exception('Failed to update status');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('エラー: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return Colors.blue;
      case 'PREPARING':
        return Colors.purple;
      case 'READY':
        return Colors.green;
      case 'DELIVERED':
        return Colors.grey;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'PENDING':
        return '受付中';
      case 'CONFIRMED':
        return '確認済';
      case 'PREPARING':
        return '調理中';
      case 'READY':
        return '完了';
      case 'DELIVERED':
        return '配達済';
      case 'CANCELLED':
        return 'キャンセル';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('管理画面 - 注文管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: '更新',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.go('/admin/login');
            },
            tooltip: 'ログアウト',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: const Text('再試行'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // 統計情報
                    if (_statistics != null) _buildStatistics(),

                    // フィルターバー
                    _buildFilterBar(),

                    // 注文一覧
                    Expanded(
                      child: _orders.isEmpty
                          ? const Center(
                              child: Text('注文がありません'),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadData,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _orders.length,
                                itemBuilder: (context, index) {
                                  return _buildOrderCard(_orders[index]);
                                },
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildStatistics() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '統計情報',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatCard('合計', _statistics!['totalOrders'], Colors.blue),
                _buildStatCard(
                    '受付中', _statistics!['pendingOrders'], Colors.orange),
                _buildStatCard(
                    '確認済', _statistics!['confirmedOrders'], Colors.blue),
                _buildStatCard(
                    '調理中', _statistics!['preparingOrders'], Colors.purple),
                _buildStatCard('完了', _statistics!['readyOrders'], Colors.green),
                _buildStatCard(
                    '配達済', _statistics!['deliveredOrders'], Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('全て', 'ALL'),
            _buildFilterChip('受付中', 'PENDING'),
            _buildFilterChip('確認済', 'CONFIRMED'),
            _buildFilterChip('調理中', 'PREPARING'),
            _buildFilterChip('完了', 'READY'),
            _buildFilterChip('配達済', 'DELIVERED'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String status) {
    final isSelected = _filterStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _filterStatus = status;
            _isLoading = true;
          });
          _loadData();
        },
        selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(order.status),
          child: Text(
            'T${order.tableNumber}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                order.orderNumber,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(order.status).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getStatusText(order.status),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(order.status),
                ),
              ),
            ),
          ],
        ),
        subtitle: Text('¥${order.totalAmount.toStringAsFixed(0)}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 注文アイテム
                const Text(
                  '注文内容',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child:
                                Text('${item.quantity}x ${item.menuItemName}'),
                          ),
                          Text(
                              '¥${(item.price * item.quantity).toStringAsFixed(0)}'),
                        ],
                      ),
                    )),

                if (order.customerNote != null) ...[
                  const Divider(height: 20),
                  const Text(
                    'メモ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(order.customerNote!),
                ],

                const Divider(height: 20),

                // ステータス変更ボタン
                const Text(
                  'ステータス変更',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (order.status == 'PENDING')
                      _buildStatusButton(
                          order.id, 'CONFIRMED', '確認', Colors.blue),
                    if (order.status == 'CONFIRMED')
                      _buildStatusButton(
                          order.id, 'PREPARING', '調理開始', Colors.purple),
                    if (order.status == 'PREPARING')
                      _buildStatusButton(order.id, 'READY', '完了', Colors.green),
                    if (order.status == 'READY')
                      _buildStatusButton(
                          order.id, 'DELIVERED', '配達済', Colors.grey),
                    if (order.status != 'CANCELLED' &&
                        order.status != 'DELIVERED')
                      _buildStatusButton(
                          order.id, 'CANCELLED', 'キャンセル', Colors.red),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(
      int orderId, String newStatus, String label, Color color) {
    return ElevatedButton(
      onPressed: () => _updateOrderStatus(orderId, newStatus),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      child: Text(label),
    );
  }
}
