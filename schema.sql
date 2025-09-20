-- =====================================
-- ÔN THI BẰNG LÁI XE - SCHEMA
-- Sinh viên: Phạm Ngọc Hải - MSSV 2124802010690
-- =====================================

-- Bảng Topics (chương)
CREATE TABLE topics (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(128),
  description TEXT,
  featureimg TEXT,
  parent INT,
  pos INT,
  status VARCHAR(16)
);

-- Bảng Questions (câu hỏi)
CREATE TABLE questions (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(64),          -- tiêu đề ngắn gọn
  content VARCHAR(512),       -- nội dung câu hỏi
  audio VARCHAR(128),         -- file âm thanh (nếu có)
  ansa VARCHAR(512),          -- đáp án A
  ansb VARCHAR(512),          -- đáp án B
  ansc VARCHAR(512),          -- đáp án C
  ansd VARCHAR(512),          -- đáp án D
  ansright VARCHAR(1),        -- đáp án đúng ('A','B','C','D')
  anshint TEXT,               -- gợi ý
  topic_id INT,               -- FK -> topics
  mandatory BIT DEFAULT 0,    -- 1 = câu điểm liệt, 0 = câu thường
  pos INT,
  status VARCHAR(16),
  FOREIGN KEY(topic_id) REFERENCES topics(id)
);

-- Bảng Users (học viên)
CREATE TABLE users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fullname VARCHAR(128),
  username VARCHAR(64),
  password VARCHAR(128),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(16)
);

-- Bảng Results (kết quả thi)
CREATE TABLE results (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  score INT,
  total_questions INT,
  time_used_seconds INT,
  passed BIT,
  failed_mandatory BIT DEFAULT 0, -- 1 nếu sai câu điểm liệt
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(user_id) REFERENCES users(id)
);

-- =====================================
-- DEMO DATA
-- =====================================

-- Thêm 6 chủ đề chính (chuẩn theo bộ 600 câu)
INSERT INTO topics (id, title, description, status) VALUES
(1, 'Quy định chung và quy tắc giao thông đường bộ', '180 câu (1–180)', 'active'),
(2, 'Văn hóa giao thông, đạo đức người lái xe, kỹ năng PCCC và cứu hộ, cứu nạn', '25 câu (181–205)', 'active'),
(3, 'Kỹ thuật lái xe', '58 câu (206–263)', 'active'),
(4, 'Cấu tạo và sửa chữa', '37 câu (264–300)', 'active'),
(5, 'Báo hiệu đường bộ', '185 câu (301–485)', 'active'),
(6, 'Giải thế sa hình và kỹ năng xử lý tình huống giao thông', '115 câu (486–600)', 'active');


-- Thêm một vài câu hỏi demo (có câu thường + câu điểm liệt)
INSERT INTO questions (title, content, ansa, ansb, ansc, ansd, ansright, topic_id, mandatory, status)
VALUES
('Câu 1', 'Khi gặp đèn đỏ bạn phải làm gì?', 'Dừng lại', 'Đi tiếp', 'Rẽ trái', 'Rẽ phải', 'A', 1, 0, 'active'),
('Câu 2', 'Biển báo nền xanh chữ P có nghĩa là?', 'Cấm đỗ', 'Được phép đỗ xe', 'Bãi xe tải', 'Đường ưu tiên', 'B', 2, 0, 'active'),
('Câu 3', 'Sơ cứu người ngất cần?', 'Đặt nằm nghiêng', 'Cho uống nước', 'Xoa bóp', 'Kê cao chân', 'A', 4, 1, 'active'); -- câu điểm liệt (mandatory=1)
