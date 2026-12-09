-- db/cafe_final.sql — 데이터베이스 최종 과제: 오즈 카페 주문 DB (oz_cafe_final)
-- Day43~47에서 만든 모델을 바탕으로 주문 당시 단가(unit_price)와 주문 상태(status)를 기록하고,
-- PK·FK 제약, JOIN·GROUP BY 집계, 트랜잭션 취소·ROLLBACK을 검증합니다.

-- ============================================================
-- 1. 시작 전 준비 단계
-- ============================================================
CREATE DATABASE IF NOT EXISTS oz_cafe_final;
USE oz_cafe_final;
SELECT DATABASE() AS current_database;

-- ============================================================
-- 2. 핵심 구현 — 2단계: 테이블 생성 (과제 1)
-- ============================================================
CREATE TABLE IF NOT EXISTS categories (
    id INT PRIMARY KEY,                        -- 기본키: 분류 고유 번호
    name VARCHAR(30) NOT NULL UNIQUE           -- 분류명 필수 · 중복 금지
);

CREATE TABLE IF NOT EXISTS menus (
    id INT PRIMARY KEY,                        -- 기본키: 메뉴 고유 번호
    name VARCHAR(50) NOT NULL UNIQUE,          -- 메뉴명 필수 · 중복 금지
    price INT NOT NULL,                        -- 현재 판매 가격
    category_id INT NOT NULL,                  -- 외래키: categories.id 참조
    FOREIGN KEY (category_id) REFERENCES categories (id)
);

CREATE TABLE IF NOT EXISTS orders (
    id INT PRIMARY KEY,                        -- 기본키: 주문 고유 번호
    status VARCHAR(10) NOT NULL DEFAULT 'PAID',-- 주문 상태 (PAID / CANCELLED)
    created_at DATETIME NOT NULL               -- 주문 일시
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id INT NOT NULL,                     -- 복합 PK · FK (orders.id)
    menu_id INT NOT NULL,                      -- 복합 PK · FK (menus.id)
    quantity INT NOT NULL,                     -- 수량
    unit_price INT NOT NULL,                   -- 주문 당시 단가 (가격 인상 후에도 과거 매출 보존)
    PRIMARY KEY (order_id, menu_id),
    FOREIGN KEY (order_id) REFERENCES orders (id),
    FOREIGN KEY (menu_id) REFERENCES menus (id)
);

SHOW TABLES;

-- ============================================================
-- 3단계: 샘플 데이터 입력 & 외래키 오류 검증 (과제 2)
-- ============================================================
START TRANSACTION;

INSERT INTO categories (id, name) VALUES
    (1, '커피'), (2, '디저트');

INSERT INTO menus (id, name, price, category_id) VALUES
    (1, '아메리카노', 4500, 1),
    (2, '카페 라테', 4500, 1),
    (3, '소금빵', 3500, 2),
    (4, '치즈 케이크', 6000, 2);

INSERT INTO orders (id, status, created_at) VALUES
    (1, 'PAID', '2026-12-07 10:30:00'),
    (2, 'PAID', '2026-12-07 12:10:00'),
    (3, 'CANCELLED', '2026-12-07 14:00:00');

-- 1번 주문의 아메리카노는 주문 당시 단가 4000원(현재가 4500원과 다름)
INSERT INTO order_items (order_id, menu_id, quantity, unit_price) VALUES
    (1, 1, 1, 4000), (1, 3, 1, 3500),
    (2, 2, 2, 4500), (2, 4, 1, 6000),
    (3, 1, 2, 4500);

COMMIT;

SELECT * FROM orders ORDER BY id;

-- 과제 2: 존재하지 않는 menu_id = 999 입력 → 외래키 제약 오류 발생(정상)
-- (단독 실행용)
-- INSERT INTO order_items (order_id, menu_id, quantity, unit_price) VALUES (1, 999, 1, 1000);
SELECT COUNT(*) AS matching_rows FROM order_items WHERE menu_id = 999;

-- ============================================================
-- 4단계: 주문 조회와 매출 집계 (과제 3)
-- ============================================================
-- ① 1번 주문 상세 (아메리카노 4000원, 소금빵 3500원)
SELECT m.name, i.quantity, i.unit_price, i.quantity * i.unit_price AS line_total
FROM order_items i
JOIN menus m ON i.menu_id = m.id
WHERE i.order_id = 1
ORDER BY i.menu_id;

-- ② 결제 완료 주문별 합계 (1번 7500원, 2번 15000원 — 3번 CANCELLED 제외)
SELECT o.id AS order_id, SUM(i.quantity * i.unit_price) AS order_total
FROM orders o
JOIN order_items i ON o.id = i.order_id
WHERE o.status = 'PAID'
GROUP BY o.id
ORDER BY o.id;

-- ③ 주문일별 매출 (2026-12-07: 22500원)
SELECT DATE(o.created_at) AS order_date,
       SUM(i.quantity * i.unit_price) AS daily_sales
FROM orders o
JOIN order_items i ON o.id = i.order_id
WHERE o.status = 'PAID'
GROUP BY DATE(o.created_at)
ORDER BY DATE(o.created_at);

-- ============================================================
-- 5단계: 취소와 롤백 확인 (과제 4)
-- ============================================================
SELECT 'before_cancel' AS step, DATE(o.created_at) AS order_date,
       SUM(i.quantity * i.unit_price) AS daily_sales
FROM orders o
JOIN order_items i ON o.id = i.order_id
WHERE o.status = 'PAID'
GROUP BY DATE(o.created_at)
ORDER BY DATE(o.created_at);

START TRANSACTION;
UPDATE orders SET status = 'CANCELLED' WHERE id = 2;

SELECT 'during_cancel' AS step, DATE(o.created_at) AS order_date,
       SUM(i.quantity * i.unit_price) AS daily_sales
FROM orders o
JOIN order_items i ON o.id = i.order_id
WHERE o.status = 'PAID'
GROUP BY DATE(o.created_at)
ORDER BY DATE(o.created_at);

ROLLBACK;

SELECT 'after_rollback' AS step, DATE(o.created_at) AS order_date,
       SUM(i.quantity * i.unit_price) AS daily_sales
FROM orders o
JOIN order_items i ON o.id = i.order_id
WHERE o.status = 'PAID'
GROUP BY DATE(o.created_at)
ORDER BY DATE(o.created_at);
