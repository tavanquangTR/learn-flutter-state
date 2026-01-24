package com.restaurant.foodorder.controller;

import com.restaurant.foodorder.entity.TableEntity;
import com.restaurant.foodorder.service.TableService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/tables")
@RequiredArgsConstructor
public class TableController {

    private final TableService tableService;

    @PostMapping
    public ResponseEntity<TableEntity> createTable(@RequestBody Map<String, Object> request) {
        String tableNumber = (String) request.get("tableNumber");
        Integer capacity = (Integer) request.get("capacity");

        TableEntity table = tableService.createTable(tableNumber, capacity);
        return ResponseEntity.status(HttpStatus.CREATED).body(table);
    }

    @GetMapping
    public ResponseEntity<List<TableEntity>> getAllTables() {
        return ResponseEntity.ok(tableService.getAllTables());
    }

    @GetMapping("/{id}")
    public ResponseEntity<TableEntity> getTable(@PathVariable Long id) {
        return ResponseEntity.ok(tableService.getTableById(id));
    }

    @GetMapping("/{id}/qr")
    public ResponseEntity<byte[]> getQrCode(@PathVariable Long id) {
        try {
            byte[] qrCode = tableService.generateQrCodeImage(id);
            return ResponseEntity.ok()
                    .contentType(MediaType.IMAGE_PNG)
                    .body(qrCode);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    @PostMapping("/validate-qr")
    public ResponseEntity<Map<String, Object>> validateQrCode(@RequestBody Map<String, String> request) {
        try {
            String qrToken = request.get("token");
            TableEntity table = tableService.validateQrToken(qrToken);
            String sessionToken = tableService.createSessionToken(qrToken);

            Map<String, Object> response = new HashMap<>();
            response.put("valid", true);
            response.put("tableId", table.getId());
            response.put("tableNumber", table.getTableNumber());
            response.put("sessionToken", sessionToken);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("valid", false);
            response.put("error", e.getMessage());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(response);
        }
    }

    @PostMapping("/init-session")
    public ResponseEntity<Map<String, Object>> initSessionByTableId(@RequestBody Map<String, Object> request) {
        try {
            Long tableId = Long.valueOf(request.get("tableId").toString());

            // Generate QR token for this table
            String qrToken = tableService.generateQrToken(tableId);

            // Get table info
            TableEntity table = tableService.getTableById(tableId);

            // Create session token
            String sessionToken = tableService.createSessionToken(qrToken);

            Map<String, Object> response = new HashMap<>();
            response.put("valid", true);
            response.put("tableId", table.getId());
            response.put("tableNumber", table.getTableNumber());
            response.put("sessionToken", sessionToken);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("valid", false);
            response.put("error", e.getMessage());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(response);
        }
    }
}