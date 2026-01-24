package com.restaurant.foodorder.controller;

import com.restaurant.foodorder.entity.Order;
import com.restaurant.foodorder.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/admin")
@RequiredArgsConstructor
public class AdminController {

    private final OrderService orderService;

    // 簡易認証（本番環境ではSpring Securityを使用すること）
    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@RequestBody Map<String, String> credentials) {
        String username = credentials.get("username");
        String password = credentials.get("password");

        // デモ用の認証情報（本番環境では暗号化とDBで管理すること）
        if ("admin".equals(username) && "admin123".equals(password)) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("token", "admin-token-" + System.currentTimeMillis());
            response.put("message", "Login successful");
            return ResponseEntity.ok(response);
        }

        Map<String, Object> response = new HashMap<>();
        response.put("success", false);
        response.put("message", "Invalid credentials");
        return ResponseEntity.status(401).body(response);
    }

    // すべての注文を取得
    @GetMapping("/orders")
    public ResponseEntity<List<Order>> getAllOrders() {
        return ResponseEntity.ok(orderService.getAllOrders());
    }

    // ステータス別の注文を取得
    @GetMapping("/orders/status/{status}")
    public ResponseEntity<List<Order>> getOrdersByStatus(@PathVariable Order.OrderStatus status) {
        return ResponseEntity.ok(orderService.getOrdersByStatus(status));
    }

    // テーブル別の注文を取得
    @GetMapping("/orders/table/{tableId}")
    public ResponseEntity<List<Order>> getOrdersByTable(@PathVariable Long tableId) {
        return ResponseEntity.ok(orderService.getOrdersByTable(tableId));
    }

    // 注文のステータスを更新
    @PatchMapping("/orders/{id}/status")
    public ResponseEntity<Order> updateOrderStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> request) {
        Order.OrderStatus status = Order.OrderStatus.valueOf(request.get("status"));
        return ResponseEntity.ok(orderService.updateOrderStatus(id, status));
    }

    // 注文の統計情報を取得
    @GetMapping("/statistics")
    public ResponseEntity<Map<String, Object>> getStatistics() {
        List<Order> allOrders = orderService.getAllOrders();
        
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalOrders", allOrders.size());
        stats.put("pendingOrders", allOrders.stream()
                .filter(o -> o.getStatus() == Order.OrderStatus.PENDING).count());
        stats.put("confirmedOrders", allOrders.stream()
                .filter(o -> o.getStatus() == Order.OrderStatus.CONFIRMED).count());
        stats.put("preparingOrders", allOrders.stream()
                .filter(o -> o.getStatus() == Order.OrderStatus.PREPARING).count());
        stats.put("readyOrders", allOrders.stream()
                .filter(o -> o.getStatus() == Order.OrderStatus.READY).count());
        stats.put("deliveredOrders", allOrders.stream()
                .filter(o -> o.getStatus() == Order.OrderStatus.DELIVERED).count());
        
        return ResponseEntity.ok(stats);
    }
}
