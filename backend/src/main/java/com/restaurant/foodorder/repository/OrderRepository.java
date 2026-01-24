package com.restaurant.foodorder.repository;

import com.restaurant.foodorder.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface OrderRepository extends JpaRepository<Order, Long> {
    List<Order> findByTableId(Long tableId);

    List<Order> findByStatus(Order.OrderStatus status);

    Long countBySessionToken(String sessionToken);

    List<Order> findBySessionToken(String sessionToken);
}
