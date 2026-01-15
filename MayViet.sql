-- =============================================
-- DATABASE: Bamboo Shop - Hệ thống bán hàng mây tre đan
-- SQL Server (Không có Categories)
-- =============================================

-- Tạo database
drop DATABASE BambooShop;
go
    CREATE DATABASE BambooShop;

GO

USE BambooShop;
GO

-- =============================================
-- 1. Bảng Users (Người dùng)
-- =============================================
IF OBJECT_ID('Users', 'U') IS NOT NULL DROP TABLE Users;
GO

CREATE TABLE Users (
    user_id INT PRIMARY KEY IDENTITY(1,1),
    username NVARCHAR(50) UNIQUE NOT NULL,
    password NVARCHAR(255) NOT NULL,
    full_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) UNIQUE NOT NULL,
    phone NVARCHAR(15),
    address NVARCHAR(255),
    role NVARCHAR(20) DEFAULT 'customer' CHECK (role IN ('customer', 'admin')),
    status BIT DEFAULT 1, -- 1: active, 0: inactive
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE()
);
GO

-- =============================================
-- 2. Bảng Products (Sản phẩm)
-- =============================================
IF OBJECT_ID('Products', 'U') IS NOT NULL DROP TABLE Products;
GO

CREATE TABLE Products (
    product_id INT PRIMARY KEY IDENTITY(1,1),
    product_name NVARCHAR(200) NOT NULL,
    description NVARCHAR(MAX),
    price DECIMAL(18,2) NOT NULL,
    discount_price DECIMAL(18,2),
    quantity INT DEFAULT 0,
    material NVARCHAR(100), -- Chất liệu: tre, mây, cói...
    size NVARCHAR(50), -- Kích thước sản phẩm
    color NVARCHAR(50), -- Màu sắc
    weight DECIMAL(10,2), -- Trọng lượng (kg)
    main_image NVARCHAR(255),
    views INT DEFAULT 0,
    sold INT DEFAULT 0,
    status BIT DEFAULT 1, -- 1: còn hàng, 0: hết hàng
    is_featured BIT DEFAULT 0, -- Sản phẩm nổi bật
    is_new BIT DEFAULT 0, -- Sản phẩm mới
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE()
);
GO

-- =============================================
-- 3. Bảng Product_Images (Hình ảnh sản phẩm)
-- =============================================
IF OBJECT_ID('Product_Images', 'U') IS NOT NULL DROP TABLE Product_Images;
GO

CREATE TABLE Product_Images (
    image_id INT PRIMARY KEY IDENTITY(1,1),
    product_id INT NOT NULL,
    image_url NVARCHAR(255) NOT NULL,
    is_main BIT DEFAULT 0,
    display_order INT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);
GO

-- =============================================
-- 4. Bảng Orders (Đơn hàng)
-- =============================================
IF OBJECT_ID('Orders', 'U') IS NOT NULL DROP TABLE Orders;
GO

CREATE TABLE Orders (
    order_id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT,
    order_code NVARCHAR(20) UNIQUE,
    customer_name NVARCHAR(100) NOT NULL,
    customer_email NVARCHAR(100),
    customer_phone NVARCHAR(15) NOT NULL,
    shipping_address NVARCHAR(255) NOT NULL,
    shipping_city NVARCHAR(50),
    shipping_district NVARCHAR(50),
    payment_method NVARCHAR(50) DEFAULT 'COD' CHECK (payment_method IN ('COD', 'Bank Transfer', 'Card')),
    total_amount DECIMAL(18,2) NOT NULL,
    shipping_fee DECIMAL(18,2) DEFAULT 0,
    discount_amount DECIMAL(18,2) DEFAULT 0,
    final_amount DECIMAL(18,2) NOT NULL,
    status NVARCHAR(50) DEFAULT 'Pending' CHECK (status IN ('Pending', 'Confirmed', 'Processing', 'Shipping', 'Completed', 'Cancelled')),
    note NVARCHAR(500),
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
GO

-- =============================================
-- 5. Bảng Order_Details (Chi tiết đơn hàng)
-- =============================================
IF OBJECT_ID('Order_Details', 'U') IS NOT NULL DROP TABLE Order_Details;
GO

CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY IDENTITY(1,1),
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    product_name NVARCHAR(200) NOT NULL,
    product_image NVARCHAR(255),
    price DECIMAL(18,2) NOT NULL,
    quantity INT NOT NULL,
    subtotal DECIMAL(18,2) NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);
GO

-- =============================================
-- 6. Bảng Cart (Giỏ hàng)
-- =============================================
IF OBJECT_ID('Cart', 'U') IS NOT NULL DROP TABLE Cart;
GO

CREATE TABLE Cart (
    cart_id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1,
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    UNIQUE(user_id, product_id)
);
GO

-- =============================================
-- 7. Bảng Reviews (Đánh giá sản phẩm)
-- =============================================
IF OBJECT_ID('Reviews', 'U') IS NOT NULL DROP TABLE Reviews;
GO

CREATE TABLE Reviews (
    review_id INT PRIMARY KEY IDENTITY(1,1),
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comment NVARCHAR(1000),
    status BIT DEFAULT 0, -- 0: chờ duyệt, 1: đã duyệt
    created_at DATETIME DEFAULT GETDATE(),
    updated_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
GO

-- =============================================
-- 8. Bảng Contacts (Liên hệ)
-- =============================================
IF OBJECT_ID('Contacts', 'U') IS NOT NULL DROP TABLE Contacts;
GO

CREATE TABLE Contacts (
    contact_id INT PRIMARY KEY IDENTITY(1,1),
    full_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) NOT NULL,
    phone NVARCHAR(15),
    subject NVARCHAR(200),
    message NVARCHAR(MAX) NOT NULL,
    status BIT DEFAULT 0, -- 0: chưa xử lý, 1: đã xử lý
    created_at DATETIME DEFAULT GETDATE(),
    replied_at DATETIME
);
GO

-- =============================================
-- 9. Bảng Wishlist (Danh sách yêu thích)
-- =============================================
IF OBJECT_ID('Wishlist', 'U') IS NOT NULL DROP TABLE Wishlist;
GO

CREATE TABLE Wishlist (
    wishlist_id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    UNIQUE(user_id, product_id)
);
GO

-- =============================================
-- 10. Bảng Banners (Banner quảng cáo)
-- =============================================
IF OBJECT_ID('Banners', 'U') IS NOT NULL DROP TABLE Banners;
GO

CREATE TABLE Banners (
    banner_id INT PRIMARY KEY IDENTITY(1,1),
    title NVARCHAR(200),
    image_url NVARCHAR(255) NOT NULL,
    link_url NVARCHAR(255),
    display_order INT DEFAULT 0,
    status BIT DEFAULT 1,
    created_at DATETIME DEFAULT GETDATE()
);
GO

-- =============================================
-- TRIGGER: Tự động cập nhật updated_at cho Users
-- =============================================
IF OBJECT_ID('trg_Users_UpdatedAt', 'TR') IS NOT NULL DROP TRIGGER trg_Users_UpdatedAt;
GO

CREATE TRIGGER trg_Users_UpdatedAt ON Users
AFTER UPDATE AS
BEGIN
    UPDATE Users SET updated_at = GETDATE()
    WHERE user_id IN (SELECT DISTINCT user_id FROM inserted)
END;
GO

-- =============================================
-- TRIGGER: Tự động cập nhật updated_at cho Products
-- =============================================
IF OBJECT_ID('trg_Products_UpdatedAt', 'TR') IS NOT NULL DROP TRIGGER trg_Products_UpdatedAt;
GO

CREATE TRIGGER trg_Products_UpdatedAt ON Products
AFTER UPDATE AS
BEGIN
    UPDATE Products SET updated_at = GETDATE()
    WHERE product_id IN (SELECT DISTINCT product_id FROM inserted)
END;
GO

-- =============================================
-- TRIGGER: Tự động cập nhật updated_at cho Orders
-- =============================================
IF OBJECT_ID('trg_Orders_UpdatedAt', 'TR') IS NOT NULL DROP TRIGGER trg_Orders_UpdatedAt;
GO

CREATE TRIGGER trg_Orders_UpdatedAt ON Orders
AFTER UPDATE AS
BEGIN
    UPDATE Orders SET updated_at = GETDATE()
    WHERE order_id IN (SELECT DISTINCT order_id FROM inserted)
END;
GO

-- =============================================
-- TRIGGER: Tự động tạo mã đơn hàng
-- =============================================
IF OBJECT_ID('trg_Orders_GenerateCode', 'TR') IS NOT NULL DROP TRIGGER trg_Orders_GenerateCode;
GO

CREATE TRIGGER trg_Orders_GenerateCode ON Orders
AFTER INSERT AS
BEGIN
    UPDATE Orders 
    SET order_code = 'ORD' + RIGHT('00000' + CAST(order_id AS VARCHAR), 5)
    WHERE order_id IN (SELECT order_id FROM inserted) AND order_code IS NULL
END;
GO

-- =============================================
-- TRIGGER: Giảm số lượng sản phẩm khi đặt hàng
-- =============================================
IF OBJECT_ID('trg_OrderDetails_DecreaseStock', 'TR') IS NOT NULL DROP TRIGGER trg_OrderDetails_DecreaseStock;
GO

CREATE TRIGGER trg_OrderDetails_DecreaseStock ON Order_Details
AFTER INSERT AS
BEGIN
    UPDATE Products
    SET quantity = p.quantity - i.quantity,
        sold = p.sold + i.quantity
    FROM Products p
    INNER JOIN inserted i ON p.product_id = i.product_id
END;
GO

-- =============================================
-- INSERT DỮ LIỆU MẪU
-- =============================================

-- Users
INSERT INTO Users (username, password, full_name, email, phone, address, role) VALUES
('admin', '123456', N'Quản trị viên', 'admin@bamboo.com', '0123456789', N'Hà Nội', 'admin'),
('customer1', '123456', N'Nguyễn Văn A', 'nguyenvana@gmail.com', '0987654321', N'123 Đường ABC, Hà Nội', 'customer'),
('customer2', '123456', N'Trần Thị B', 'tranthib@gmail.com', '0976543210', N'456 Đường XYZ, TP HCM', 'customer');
GO

-- Products
INSERT INTO Products (product_name, description, price, discount_price, quantity, material, size, color, is_featured, is_new) VALUES
(N'Giỏ mây tròn đựng đồ size M', N'Giỏ mây tròn đan thủ công, phù hợp đựng đồ dùng gia đình. Sản phẩm được làm từ mây tự nhiên, thân thiện với môi trường.', 250000, 220000, 50, N'Mây tự nhiên', N'30x25cm', N'Nâu tự nhiên', 1, 0),
(N'Giỏ tre vuông có nắp', N'Giỏ tre vuông tiện lợi, có nắp đậy chắc chắn. Phù hợp để đựng quần áo, đồ dùng cá nhân.', 350000, NULL, 30, N'Tre', N'35x35x30cm', N'Nâu đậm', 1, 1),
(N'Túi xách mây đi biển', N'Túi xách mây thời trang, phong cách bohemian. Thiết kế sang trọng, phù hợp đi chơi, đi biển.', 450000, 399000, 40, N'Mây, vải', N'40x30x15cm', N'Nâu, kem', 1, 1),
(N'Túi tote tre đan', N'Túi tote tre đan tinh xảo, phù hợp đi chơi. Kiểu dáng hiện đại, thân thiện môi trường.', 380000, NULL, 25, N'Tre non', N'35x28x10cm', N'Nâu vàng', 0, 1),
(N'Ghế đan mây tự nhiên', N'Ghế ngồi đan mây cao cấp, thoải mái. Khung gỗ chắc chắn, đệm êm ái.', 1200000, 1100000, 15, N'Mây, khung gỗ', N'45x45x80cm', N'Nâu', 1, 0),
(N'Bàn trà mây tre', N'Bàn trà phong cách tối giản từ mây tre. Thiết kế hiện đại, phù hợp mọi không gian.', 1500000, NULL, 10, N'Tre, mây', N'80x50x45cm', N'Nâu nhạt', 1, 0),
(N'Lọ hoa tre đan', N'Lọ hoa trang trí độc đáo từ tre đan. Thủ công tinh xảo, tạo điểm nhấn cho không gian.', 180000, 150000, 60, N'Tre', N'25x15cm', N'Nâu tự nhiên', 0, 1),
(N'Khay trang trí mây', N'Khay trang trí phong cách rustic. Có thể dùng để đựng đồ, trang trí bàn ăn.', 220000, NULL, 45, N'Mây', N'40x30x5cm', N'Nâu', 0, 0),
(N'Đèn mây hình cầu', N'Đèn trần trang trí hình cầu từ mây đan. Ánh sáng dịu nhẹ, tạo không gian ấm cúng.', 550000, 499000, 20, N'Mây', N'Đường kính 40cm', N'Nâu vàng', 1, 1),
(N'Đèn tre hình trụ', N'Đèn bàn hình trụ từ tre tự nhiên. Thiết kế đơn giản, sang trọng.', 380000, NULL, 35, N'Tre', N'20x40cm', N'Nâu', 0, 1),
(N'Rổ đựng trái cây', N'Rổ tre đựng trái cây, thông thoáng. Giúp bảo quản trái cây tươi lâu hơn.', 150000, 120000, 70, N'Tre', N'30x10cm', N'Nâu nhạt', 0, 0),
(N'Khay đựng bánh mứt', N'Khay mây đựng bánh mứt ngày Tết. Thiết kế truyền thống, ý nghĩa.', 200000, NULL, 50, N'Mây', N'35x25x8cm', N'Nâu đỏ', 0, 0),
(N'Giỏ đựng đồ giặt lớn', N'Giỏ tre đựng quần áo cần giặt. Kích thước lớn, chắc chắn, có nắp đậy.', 420000, 380000, 35, N'Tre', N'50x40x60cm', N'Nâu', 1, 0),
(N'Hộp đựng trang sức tre', N'Hộp đựng trang sức nhỏ xinh từ tre. Nhiều ngăn tiện lợi.', 280000, NULL, 55, N'Tre, nỉ', N'20x15x8cm', N'Nâu đậm', 0, 1),
(N'Thảm mây tròn', N'Thảm mây tròn trang trí sàn nhà. Phong cách tự nhiên, dễ vệ sinh.', 320000, 280000, 40, N'Mây biển', N'Đường kính 80cm', N'Be tự nhiên', 0, 1),
(N'Chậu cây cảnh tre đan', N'Chậu tre đan trồng cây cảnh. Có lót chống thấm nước bên trong.', 190000, NULL, 65, N'Tre', N'25x25cm', N'Nâu', 0, 0),
(N'Tấm lót bàn ăn mây', N'Tấm lót bàn ăn từ mây đan. Bộ 4 chiếc, bảo vệ mặt bàn.', 160000, 140000, 80, N'Mây', N'35x25cm', N'Nâu vàng', 0, 0),
(N'Hộp khăn giấy tre', N'Hộp đựng khăn giấy từ tre tự nhiên. Thiết kế đẹp mắt, tiện dụng.', 120000, NULL, 90, N'Tre', N'25x13x10cm', N'Nâu nhạt', 0, 0);
GO

-- Banners
INSERT INTO Banners (title, image_url, link_url, display_order, status) VALUES
(N'Chào mừng đến với cửa hàng mây tre đan', 'banner1.jpg', '/products', 1, 1),
(N'Khuyến mãi đặc biệt tháng 1', 'banner2.jpg', '/products?discount=true', 2, 1),
(N'Bộ sưu tập sản phẩm mới 2026', 'banner3.jpg', '/products?new=true', 3, 1);
GO

-- =============================================
-- INDEXES để tối ưu hiệu suất
-- =============================================
CREATE INDEX idx_products_status ON Products(status);
CREATE INDEX idx_products_featured ON Products(is_featured);
CREATE INDEX idx_products_new ON Products(is_new);
CREATE INDEX idx_products_price ON Products(price);
CREATE INDEX idx_orders_user ON Orders(user_id);
CREATE INDEX idx_orders_status ON Orders(status);
CREATE INDEX idx_cart_user ON Cart(user_id);
CREATE INDEX idx_reviews_product ON Reviews(product_id);
GO

-- =============================================
-- VIEWS hữu ích
-- =============================================

-- View: Đơn hàng với thông tin khách hàng
IF OBJECT_ID('vw_OrdersWithCustomer', 'V') IS NOT NULL DROP VIEW vw_OrdersWithCustomer;
GO

CREATE VIEW vw_OrdersWithCustomer AS
SELECT 
    o.order_id,
    o.order_code,
    o.customer_name,
    o.customer_phone,
    o.customer_email,
    o.shipping_address,
    o.payment_method,
    o.final_amount,
    o.status,
    o.created_at,
    u.username,
    u.full_name as user_full_name
FROM Orders o
LEFT JOIN Users u ON o.user_id = u.user_id;
GO

-- View: Thống kê sản phẩm bán chạy
IF OBJECT_ID('vw_BestSellingProducts', 'V') IS NOT NULL DROP VIEW vw_BestSellingProducts;
GO

CREATE VIEW vw_BestSellingProducts AS
SELECT TOP 10
    p.product_id,
    p.product_name,
    p.main_image,
    p.price,
    p.discount_price,
    p.sold,
    p.material
FROM Products p
WHERE p.status = 1
ORDER BY p.sold DESC;
GO

-- View: Sản phẩm nổi bật
IF OBJECT_ID('vw_FeaturedProducts', 'V') IS NOT NULL DROP VIEW vw_FeaturedProducts;
GO

CREATE VIEW vw_FeaturedProducts AS
SELECT 
    product_id,
    product_name,
    description,
    price,
    discount_price,
    main_image,
    material,
    size,
    sold,
    views
FROM Products
WHERE is_featured = 1 AND status = 1;
GO

-- =============================================
-- STORED PROCEDURES
-- =============================================

-- SP: Lấy danh sách sản phẩm với phân trang
IF OBJECT_ID('sp_GetProducts', 'P') IS NOT NULL DROP PROCEDURE sp_GetProducts;
GO

CREATE PROCEDURE sp_GetProducts
    @PageNumber INT = 1,
    @PageSize INT = 12,
    @SearchKeyword NVARCHAR(100) = NULL,
    @MinPrice DECIMAL(18,2) = NULL,
    @MaxPrice DECIMAL(18,2) = NULL,
    @IsFeatured BIT = NULL,
    @IsNew BIT = NULL,
    @SortBy NVARCHAR(20) = 'created_at' -- created_at, price_asc, price_desc, sold, name
AS
BEGIN
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredProducts AS (
        SELECT *
        FROM Products
        WHERE status = 1
            AND (@SearchKeyword IS NULL OR product_name LIKE '%' + @SearchKeyword + '%')
            AND (@MinPrice IS NULL OR price >= @MinPrice)
            AND (@MaxPrice IS NULL OR price <= @MaxPrice)
            AND (@IsFeatured IS NULL OR is_featured = @IsFeatured)
            AND (@IsNew IS NULL OR is_new = @IsNew)
    )
    SELECT 
        *,
        (SELECT COUNT(*) FROM FilteredProducts) as TotalCount
    FROM FilteredProducts
    ORDER BY 
        CASE WHEN @SortBy = 'price_asc' THEN price END ASC,
        CASE WHEN @SortBy = 'price_desc' THEN price END DESC,
        CASE WHEN @SortBy = 'sold' THEN sold END DESC,
        CASE WHEN @SortBy = 'name' THEN product_name END ASC,
        CASE WHEN @SortBy = 'created_at' THEN created_at END DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END;
GO

-- SP: Thống kê doanh thu
IF OBJECT_ID('sp_GetRevenueStatistics', 'P') IS NOT NULL DROP PROCEDURE sp_GetRevenueStatistics;
GO

CREATE PROCEDURE sp_GetRevenueStatistics
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SELECT 
        COUNT(DISTINCT order_id) as TotalOrders,
        ISNULL(SUM(final_amount), 0) as TotalRevenue,
        ISNULL(AVG(final_amount), 0) as AverageOrderValue,
        (SELECT COUNT(*) FROM Users WHERE role = 'customer') as TotalCustomers,
        (SELECT COUNT(*) FROM Products WHERE status = 1) as TotalProducts
    FROM Orders
    WHERE status IN ('Completed', 'Shipping')
        AND (@FromDate IS NULL OR CAST(created_at AS DATE) >= @FromDate)
        AND (@ToDate IS NULL OR CAST(created_at AS DATE) <= @ToDate);
END;
GO

-- SP: Lấy chi tiết đơn hàng
IF OBJECT_ID('sp_GetOrderDetails', 'P') IS NOT NULL DROP PROCEDURE sp_GetOrderDetails;
GO

CREATE PROCEDURE sp_GetOrderDetails
    @OrderId INT
AS
BEGIN
    -- Thông tin đơn hàng
    SELECT * FROM Orders WHERE order_id = @OrderId;
    
    -- Chi tiết sản phẩm trong đơn
    SELECT * FROM Order_Details WHERE order_id = @OrderId;
END;
GO

-- SP: Tìm kiếm sản phẩm
IF OBJECT_ID('sp_SearchProducts', 'P') IS NOT NULL DROP PROCEDURE sp_SearchProducts;
GO

CREATE PROCEDURE sp_SearchProducts
    @Keyword NVARCHAR(200)
AS
BEGIN
    SELECT TOP 20
        product_id,
        product_name,
        price,
        discount_price,
        main_image,
        material
    FROM Products
    WHERE status = 1
        AND (product_name LIKE '%' + @Keyword + '%' 
            OR description LIKE '%' + @Keyword + '%'
            OR material LIKE '%' + @Keyword + '%')
    ORDER BY 
        CASE WHEN product_name LIKE @Keyword + '%' THEN 1
             WHEN product_name LIKE '%' + @Keyword + '%' THEN 2
             ELSE 3 
        END,
        sold DESC;
END;
GO

PRINT 'Database BambooShop đã được tạo thành công!';
GO