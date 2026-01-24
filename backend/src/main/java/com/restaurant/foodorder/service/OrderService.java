package com.restaurant.foodorder.service;

import com.restaurant.foodorder.config.JwtTokenProvider;
import com.restaurant.foodorder.entity.MenuItem;
import com.restaurant.foodorder.entity.Order;
import com.restaurant.foodorder.entity.OrderItem;
import com.restaurant.foodorder.entity.TableEntity;
import com.restaurant.foodorder.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final TableService tableService;
    private final MenuService menuService;
    private final JwtTokenProvider jwtTokenProvider;

    @Value("${app.max-orders-per-token}")
    private int maxOrdersPerToken;

    @Transactional
    public Order createOrder(String sessionToken, List<Map<String, Object>> items, String customerNote) {
        // Validate session token
        if (!jwtTokenProvider.validateToken(sessionToken)) {
            throw new RuntimeException("Invalid session token");
        }

        if (jwtTokenProvider.isTokenExpired(sessionToken)) {
            throw new RuntimeException("Session token expired");
        }

        // Check order limit per token
        Long orderCount = orderRepository.countBySessionToken(sessionToken);
        if (orderCount >= maxOrdersPerToken) {
            throw new RuntimeException("Maximum orders per session exceeded");
        }

        Long tableId = jwtTokenProvider.getTableIdFromToken(sessionToken);
        TableEntity table = tableService.getTableById(tableId);

        // Create order
        Order order = new Order();
        order.setTable(table);
        order.setOrderNumber(generateOrderNumber());
        order.setStatus(Order.OrderStatus.PENDING);
        order.setCustomerNote(customerNote);
        order.setSessionToken(sessionToken);

        BigDecimal totalAmount = BigDecimal.ZERO;

        // Add order items
        for (Map<String, Object> itemData : items) {
            Long menuItemId = Long.valueOf(itemData.get("menuItemId").toString());
            Integer quantity = (Integer) itemData.get("quantity");
            String specialRequest = (String) itemData.get("specialRequest");

            MenuItem menuItem = menuService.getMenuItem(menuItemId);

            if (!menuItem.getAvailable()) {
                throw new RuntimeException("Menu item not available: " + menuItem.getName());
            }

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setMenuItem(menuItem);
            orderItem.setQuantity(quantity);
            orderItem.setPrice(menuItem.getPrice());
            orderItem.setSpecialRequest(specialRequest);

            order.getItems().add(orderItem);

            BigDecimal itemTotal = menuItem.getPrice().multiply(BigDecimal.valueOf(quantity));
            totalAmount = totalAmount.add(itemTotal);
        }

        order.setTotalAmount(totalAmount);

        return orderRepository.save(order);
    }

    public List<Order> getOrdersByTable(Long tableId) {
        return orderRepository.findByTableId(tableId);
    }

    public List<Order> getOrdersByStatus(Order.OrderStatus status) {
        return orderRepository.findByStatus(status);
    }

    public Order getOrder(Long id) {
        return orderRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Order not found"));
    }

    @Transactional
    public Order updateOrderStatus(Long id, Order.OrderStatus status) {
        Order order = getOrder(id);
        order.setStatus(status);
        return orderRepository.save(order);
    }

    public List<Order> getAllOrders() {
        return orderRepository.findAll();
    }

    public List<Order> getOrdersBySessionToken(String sessionToken) {
        return orderRepository.findBySessionToken(sessionToken);
    }

    private String generateOrderNumber() {
        String timestamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss"));
        return "ORD-" + timestamp;
    }
}
