package com.restaurant.foodorder;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@SpringBootApplication
@EnableJpaAuditing
public class FoodOrderApplication {
    public static void main(String[] args) {
        SpringApplication.run(FoodOrderApplication.class, args);
    }
}
