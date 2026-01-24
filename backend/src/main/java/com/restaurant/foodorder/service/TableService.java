package com.restaurant.foodorder.service;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.WriterException;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import com.restaurant.foodorder.config.JwtTokenProvider;
import com.restaurant.foodorder.entity.TableEntity;
import com.restaurant.foodorder.repository.TableRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class TableService {

    private final TableRepository tableRepository;
    private final JwtTokenProvider jwtTokenProvider;

    @Value("${app.qr-code-base-url}")
    private String qrCodeBaseUrl;

    @Transactional
    public TableEntity createTable(String tableNumber, Integer capacity) {
        TableEntity table = new TableEntity();
        table.setTableNumber(tableNumber);
        table.setCapacity(capacity);
        table.setIsAvailable(true);
        return tableRepository.save(table);
    }

    @Transactional
    public String generateQrToken(Long tableId) {
        TableEntity table = tableRepository.findById(tableId)
                .orElseThrow(() -> new RuntimeException("Table not found"));

        String qrToken = jwtTokenProvider.generateQrToken(table.getId(), table.getTableNumber());

        table.setQrToken(qrToken);
        table.setQrTokenExpiry(LocalDateTime.now().plusHours(1));
        tableRepository.save(table);

        return qrToken;
    }

    public byte[] generateQrCodeImage(Long tableId) throws WriterException, IOException {
        TableEntity table = tableRepository.findById(tableId)
                .orElseThrow(() -> new RuntimeException("Table not found"));

        String qrToken = table.getQrToken();
        if (qrToken == null || table.getQrTokenExpiry().isBefore(LocalDateTime.now())) {
            qrToken = generateQrToken(tableId);
        }

        String qrContent = qrCodeBaseUrl + "?token=" + qrToken;

        QRCodeWriter qrCodeWriter = new QRCodeWriter();
        BitMatrix bitMatrix = qrCodeWriter.encode(qrContent, BarcodeFormat.QR_CODE, 300, 300);

        ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
        MatrixToImageWriter.writeToStream(bitMatrix, "PNG", outputStream);

        return outputStream.toByteArray();
    }

    public TableEntity validateQrToken(String token) {
        if (!jwtTokenProvider.validateToken(token)) {
            throw new RuntimeException("Invalid token");
        }

        if (jwtTokenProvider.isTokenExpired(token)) {
            throw new RuntimeException("Token expired");
        }

        TableEntity table = tableRepository.findByQrToken(token)
                .orElseThrow(() -> new RuntimeException("Table not found for token"));

        if (table.getQrTokenExpiry().isBefore(LocalDateTime.now())) {
            throw new RuntimeException("QR code expired");
        }

        return table;
    }

    public String createSessionToken(String qrToken) {
        TableEntity table = validateQrToken(qrToken);
        return jwtTokenProvider.generateSessionToken(table.getId(), qrToken);
    }

    public List<TableEntity> getAllTables() {
        return tableRepository.findAll();
    }

    public TableEntity getTableById(Long id) {
        return tableRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Table not found"));
    }
}
