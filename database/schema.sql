-- Create database
CREATE DATABASE food_order_db;

-- Connect to database
\c food_order_db;

-- Create tables table
CREATE TABLE tables (
    id BIGSERIAL PRIMARY KEY,
    table_number VARCHAR(255) NOT NULL UNIQUE,
    capacity INTEGER NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT true,
    qr_token VARCHAR(500) UNIQUE,
    qr_token_expiry TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create menu_items table
CREATE TABLE menu_items (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(100),
    image_url VARCHAR(500),
    available BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create orders table
CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    table_id BIGINT NOT NULL REFERENCES tables(id),
    order_number VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING',
    total_amount DECIMAL(10, 2) NOT NULL,
    customer_note TEXT,
    session_token VARCHAR(500) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create order_items table
CREATE TABLE order_items (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id BIGINT NOT NULL REFERENCES menu_items(id),
    quantity INTEGER NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    special_request TEXT
);

-- Create indexes
CREATE INDEX idx_orders_table_id ON orders(table_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_session_token ON orders(session_token);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_menu_items_available ON menu_items(available);
CREATE INDEX idx_menu_items_category ON menu_items(category);

-- Insert sample tables
INSERT INTO tables (table_number, capacity, is_available) VALUES
('T01', 4, true),
('T02', 4, true),
('T03', 2, true),
('T04', 6, true),
('T05', 2, true);

-- Insert sample menu items
INSERT INTO menu_items (name, description, price, category, available) VALUES
('ハンバーガー', 'ジューシーなビーフパティとフレッシュな野菜', 1200, 'メインディッシュ', true),
('チーズバーガー', 'チェダーチーズ入りハンバーガー', 1400, 'メインディッシュ', true),
('フライドチキン', 'カリカリの唐揚げ', 900, 'メインディッシュ', true),
('サーモンステーキ', 'グリルしたサーモンとレモンバターソース', 1800, 'メインディッシュ', true),
('シーザーサラダ', 'クリスピーなロメインレタスとパルメザンチーズ', 800, 'サイドメニュー', true),
('フライドポテト', 'ゴールデンフライドポテト', 500, 'サイドメニュー', true),
('オニオンリング', 'カリカリのオニオンリング', 600, 'サイドメニュー', true),
('コーラ', '冷たいコーラ', 300, 'ドリンク', true),
('オレンジジュース', 'フレッシュなオレンジジュース', 350, 'ドリンク', true),
('アイスコーヒー', '冷たいブレンドコーヒー', 400, 'ドリンク', true),
('チョコレートケーキ', '濃厚なチョコレートケーキ', 700, 'デザート', true),
('アイスクリーム', 'バニラアイスクリーム', 500, 'デザート', true);
