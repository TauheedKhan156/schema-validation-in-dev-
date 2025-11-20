-- ============================================
-- MS SQL Server Database Schema Script
-- E-commerce System with Users, Products, Orders
-- Converted from PostgreSQL
-- ============================================

-- ============================================
-- FUNCTIONS
-- ============================================

-- Function: Calculate order discount based on user role
CREATE OR ALTER FUNCTION dbo.fn_calculate_order_discount(
    @p_subtotal decimal(18,2),
    @p_user_role nvarchar(100)
) RETURNS decimal(18,2)
AS
BEGIN
    DECLARE @discount decimal(18,2) = 0;
    
    -- Apply role-based discounts
    IF @p_user_role = 'SuperAdmin'
        SET @discount = @p_subtotal * 0.20; -- 20% discount
    ELSE IF @p_user_role = 'Admin'
        SET @discount = @p_subtotal * 0.15; -- 15% discount
    ELSE IF @p_user_role = 'Moderator'
        SET @discount = @p_subtotal * 0.10; -- 10% discount
    ELSE IF @p_subtotal > 1000
        SET @discount = @p_subtotal * 0.05; -- 5% for orders over $1000
    
    RETURN @discount;
END;
GO

-- Function: Calculate user lifetime value
CREATE OR ALTER FUNCTION dbo.fn_calculate_user_lifetime_value(
    @p_user_id uniqueidentifier
) RETURNS decimal(18,2)
AS
BEGIN
    DECLARE @lifetime_value decimal(18,2);
    
    SELECT @lifetime_value = ISNULL(SUM(total), 0)
    FROM Orders
    WHERE user_id = @p_user_id 
        AND status IN ('Delivered', 'Processing', 'Shipped');
    
    RETURN @lifetime_value;
END;
GO

-- Function: Get product average rating
CREATE OR ALTER FUNCTION dbo.fn_get_product_average_rating(
    @p_product_id uniqueidentifier
) RETURNS decimal(3,2)
AS
BEGIN
    DECLARE @average_rating decimal(3,2);
    
    SELECT @average_rating = ISNULL(AVG(CAST(rating AS decimal(3,2))), 0)
    FROM ProductReviews
    WHERE product_id = @p_product_id AND status = 'Approved';
    
    RETURN @average_rating;
END;
GO

-- ============================================
-- TABLES
-- ============================================

-- Table: Users
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Users]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[Users] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        username nvarchar(100) NOT NULL,
        email nvarchar(255) NOT NULL,
        bio nvarchar(500) NULL,
        last_login_at datetime2 NULL,
        birth_date date NOT NULL,
        preferred_login_time time NOT NULL,
        metadata nvarchar(max) NULL,
        tags nvarchar(max) NULL,
        favorite_numbers nvarchar(max) NULL,
        credit_score decimal(18,6) NOT NULL,
        balance decimal(19,4) NOT NULL,
        profile_picture varbinary(max) NULL,
        status nvarchar(50) NOT NULL,
        role nvarchar(50) NOT NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_users PRIMARY KEY (id)
    );
END
GO

-- Table: UserProfiles
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[UserProfiles]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[UserProfiles] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        user_id uniqueidentifier NOT NULL,
        first_name nvarchar(100) NULL,
        last_name nvarchar(100) NULL,
        phone_number nvarchar(20) NULL,
        home_address_street nvarchar(200) NULL,
        home_address_city nvarchar(100) NULL,
        home_address_state nvarchar(100) NULL,
        home_address_postal_code nvarchar(20) NULL,
        home_address_country nvarchar(100) NULL,
        home_address_latitude float NULL,
        home_address_longitude float NULL,
        work_address_street nvarchar(200) NULL,
        work_address_city nvarchar(100) NULL,
        work_address_state nvarchar(100) NULL,
        work_address_postal_code nvarchar(20) NULL,
        work_address_country nvarchar(100) NULL,
        work_address_latitude float NULL,
        work_address_longitude float NULL,
        preferences nvarchar(max) NULL,
        skills nvarchar(max) NULL,
        languages nvarchar(max) NULL,
        anniversary date NULL,
        avatar varbinary(max) NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_user_profiles PRIMARY KEY (id)
    );
END
GO

-- Table: Products
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Products]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[Products] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        name nvarchar(200) NOT NULL,
        description nvarchar(1000) NULL,
        sku nvarchar(100) NULL,
        barcode nvarchar(50) NULL,
        price decimal(18,4) NOT NULL,
        sale_price decimal(18,4) NULL,
        cost decimal(18,4) NULL,
        specifications nvarchar(max) NULL,
        tags nvarchar(max) NULL,
        categories nvarchar(max) NULL,
        images nvarchar(max) NULL,
        dimensions_length decimal(18,4) NULL,
        dimensions_width decimal(18,4) NULL,
        dimensions_height decimal(18,4) NULL,
        dimensions_unit nvarchar(10) NULL,
        weight_value decimal(18,4) NULL,
        weight_unit nvarchar(10) NULL,
        thumbnail varbinary(max) NULL,
        manual_pdf varbinary(max) NULL,
        discontinued_at datetime2 NULL,
        status nvarchar(50) NOT NULL,
        type nvarchar(50) NOT NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_products PRIMARY KEY (id)
    );
END
GO

-- Table: Orders
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Orders]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[Orders] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        user_id uniqueidentifier NOT NULL,
        order_number nvarchar(50) NULL,
        shipped_at datetime2 NULL,
        delivered_at datetime2 NULL,
        subtotal decimal(18,2) NOT NULL,
        tax_amount decimal(18,2) NOT NULL,
        shipping_cost decimal(18,2) NOT NULL,
        total decimal(18,2) NOT NULL,
        order_data nvarchar(max) NULL,
        tags nvarchar(max) NULL,
        status nvarchar(50) NOT NULL,
        payment_method nvarchar(50) NOT NULL,
        shipping_address_street nvarchar(200) NULL,
        shipping_address_city nvarchar(100) NULL,
        shipping_address_state nvarchar(100) NULL,
        shipping_address_postal_code nvarchar(20) NULL,
        shipping_address_country nvarchar(100) NULL,
        shipping_address_latitude float NULL,
        shipping_address_longitude float NULL,
        billing_address_street nvarchar(200) NULL,
        billing_address_city nvarchar(100) NULL,
        billing_address_state nvarchar(100) NULL,
        billing_address_postal_code nvarchar(20) NULL,
        billing_address_country nvarchar(100) NULL,
        billing_address_latitude float NULL,
        billing_address_longitude float NULL,
        receipt_pdf varbinary(max) NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_orders PRIMARY KEY (id)
    );
END
GO

-- Table: OrderItems
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrderItems]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[OrderItems] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        order_id uniqueidentifier NOT NULL,
        product_id uniqueidentifier NOT NULL,
        product_name nvarchar(200) NULL,
        description nvarchar(1000) NULL,
        quantity int NOT NULL,
        unit_price decimal(18,4) NOT NULL,
        total_price decimal(18,4) NOT NULL,
        product_data nvarchar(max) NULL,
        attributes nvarchar(max) NULL,
        categories nvarchar(max) NULL,
        product_image varbinary(max) NULL,
        added_at datetime2 NOT NULL DEFAULT GETDATE(),
        modified_at datetime2 NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_order_items PRIMARY KEY (id)
    );
END
GO

-- Table: ProductInventories
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[ProductInventories]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[ProductInventories] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        product_id uniqueidentifier NOT NULL,
        warehouse_code nvarchar(100) NULL,
        location nvarchar(200) NULL,
        quantity int NOT NULL,
        reserved_quantity int NULL,
        available_quantity int NULL,
        unit_cost decimal(18,4) NULL,
        unit_price decimal(18,4) NULL,
        last_updated datetime2 NOT NULL DEFAULT GETDATE(),
        last_restocked datetime2 NULL,
        expiry_date datetime2 NULL,
        inventory_data nvarchar(max) NULL,
        batch_numbers nvarchar(max) NULL,
        serial_numbers nvarchar(max) NULL,
        barcode_image varbinary(max) NULL,
        status nvarchar(50) NOT NULL,
        type nvarchar(50) NOT NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_product_inventories PRIMARY KEY (id)
    );
END
GO

-- Table: ProductReviews
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[ProductReviews]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[ProductReviews] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        product_id uniqueidentifier NOT NULL,
        user_id uniqueidentifier NOT NULL,
        title nvarchar(200) NULL,
        comment nvarchar(2000) NULL,
        rating int NOT NULL,
        review_data nvarchar(max) NULL,
        tags nvarchar(max) NULL,
        review_image varbinary(max) NULL,
        status nvarchar(50) NOT NULL,
        type nvarchar(50) NOT NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_product_reviews PRIMARY KEY (id)
    );
END
GO

-- Table: UserSessions
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[UserSessions]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[UserSessions] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        user_id uniqueidentifier NOT NULL,
        session_token nvarchar(500) NULL,
        ip_address nvarchar(45) NULL,
        user_agent nvarchar(500) NULL,
        expires_at datetime2 NULL,
        last_activity_at datetime2 NULL,
        session_data nvarchar(max) NULL,
        permissions nvarchar(max) NULL,
        encryption_key varbinary(max) NULL,
        status nvarchar(50) NOT NULL,
        type nvarchar(50) NOT NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_user_sessions PRIMARY KEY (id)
    );
END
GO

-- Table: OrderStatusHistories
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[OrderStatusHistories]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[OrderStatusHistories] (
        id uniqueidentifier NOT NULL DEFAULT NEWID(),
        order_id uniqueidentifier NOT NULL,
        changed_by nvarchar(100) NULL,
        old_status nvarchar(50) NOT NULL,
        new_status nvarchar(50) NOT NULL,
        changed_at datetime2 NOT NULL DEFAULT GETDATE(),
        reason nvarchar(500) NULL,
        notes nvarchar(1000) NULL,
        change_data nvarchar(max) NULL,
        tags nvarchar(max) NULL,
        document varbinary(max) NULL,
        created_at datetime2 NOT NULL DEFAULT GETDATE(),
        updated_at datetime2 NULL,
        CONSTRAINT pk_order_status_histories PRIMARY KEY (id)
    );
END
GO

-- Table: SalesReportDto (DTO table for reporting)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[SalesReportDto]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[SalesReportDto] (
        order_date datetime2 NOT NULL,
        total_orders int NOT NULL,
        unique_customers int NOT NULL,
        total_revenue decimal(18,2) NOT NULL,
        average_order_value decimal(18,2) NOT NULL,
        total_tax decimal(18,2) NOT NULL,
        total_shipping decimal(18,2) NOT NULL,
        total_items_sold int NOT NULL
    );
END
GO

-- ============================================
-- VIEWS
-- ============================================

-- View: User profile summary
CREATE OR ALTER VIEW [dbo].[vw_user_profile_summary]
AS
SELECT 
    u.id AS user_id,
    u.username,
    u.email,
    u.status,
    u.role,
    u.balance,
    u.credit_score,
    u.created_at,
    u.last_login_at,
    up.first_name,
    up.last_name,
    up.phone_number,
    up.home_address_city AS city,
    up.home_address_state AS state,
    up.home_address_country AS country,
    (SELECT COUNT(*) FROM Orders WHERE user_id = u.id) AS total_orders,
    (SELECT SUM(total) FROM Orders WHERE user_id = u.id) AS total_spent
FROM Users u
LEFT JOIN UserProfiles up ON u.id = up.user_id;
GO

-- View: Product inventory status
CREATE OR ALTER VIEW [dbo].[vw_product_inventory_status]
AS
SELECT 
    p.id AS product_id,
    p.name AS product_name,
    p.sku,
    p.price,
    p.sale_price,
    p.status AS product_status,
    p.type AS product_type,
    pi.warehouse_code,
    pi.quantity,
    pi.available_quantity,
    pi.reserved_quantity,
    pi.status AS inventory_status,
    pi.last_updated,
    CASE 
        WHEN pi.available_quantity > 100 THEN 'High Stock'
        WHEN pi.available_quantity BETWEEN 20 AND 100 THEN 'Medium Stock'
        WHEN pi.available_quantity BETWEEN 1 AND 19 THEN 'Low Stock'
        ELSE 'Out of Stock'
    END AS stock_level
FROM Products p
LEFT JOIN ProductInventories pi ON p.id = pi.product_id;
GO

-- View: Order details summary
CREATE OR ALTER VIEW [dbo].[vw_order_details_summary]
AS
SELECT 
    o.id AS order_id,
    o.order_number,
    o.user_id,
    u.username,
    u.email,
    o.created_at AS order_date,
    o.status AS order_status,
    o.payment_method,
    o.subtotal,
    o.tax_amount,
    o.shipping_cost,
    o.total,
    o.shipping_address_city AS ship_to_city,
    o.shipping_address_state AS ship_to_state,
    o.shipping_address_country AS ship_to_country,
    (SELECT COUNT(*) FROM OrderItems WHERE order_id = o.id) AS total_items,
    (SELECT SUM(quantity) FROM OrderItems WHERE order_id = o.id) AS total_quantity
FROM Orders o
INNER JOIN Users u ON o.user_id = u.id;
GO

-- View: Product reviews summary
CREATE OR ALTER VIEW [dbo].[vw_product_reviews_summary]
AS
SELECT 
    p.id AS product_id,
    p.name AS product_name,
    p.sku,
    COUNT(pr.id) AS total_reviews,
    AVG(CAST(pr.rating AS float)) AS average_rating,
    SUM(CASE WHEN pr.rating = 5 THEN 1 ELSE 0 END) AS five_star_count,
    SUM(CASE WHEN pr.rating = 4 THEN 1 ELSE 0 END) AS four_star_count,
    SUM(CASE WHEN pr.rating = 3 THEN 1 ELSE 0 END) AS three_star_count,
    SUM(CASE WHEN pr.rating = 2 THEN 1 ELSE 0 END) AS two_star_count,
    SUM(CASE WHEN pr.rating = 1 THEN 1 ELSE 0 END) AS one_star_count
FROM Products p
LEFT JOIN ProductReviews pr ON p.id = pr.product_id
GROUP BY p.id, p.name, p.sku;
GO

-- View: Active user sessions
CREATE OR ALTER VIEW [dbo].[vw_active_user_sessions]
AS
SELECT 
    us.id AS session_id,
    us.user_id,
    u.username,
    u.email,
    us.session_token,
    us.ip_address,
    us.type AS session_type,
    us.status AS session_status,
    us.created_at,
    us.last_activity_at,
    us.expires_at,
    DATEDIFF(MINUTE, us.last_activity_at, GETDATE()) AS minutes_since_last_activity
FROM UserSessions us
INNER JOIN Users u ON us.user_id = u.id
WHERE us.status = 'Active' AND us.expires_at > GETDATE();
GO

-- ============================================
-- TABLE-VALUED FUNCTIONS
-- ============================================

-- Function: Get user order history
CREATE OR ALTER FUNCTION [dbo].[fn_get_user_order_history](
    @p_user_id uniqueidentifier,
    @p_from_date datetime2 = NULL,
    @p_to_date datetime2 = NULL
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        o.id,
        o.order_number,
        o.created_at,
        o.status,
        o.payment_method,
        o.total,
        COUNT(oi.id) AS item_count,
        SUM(oi.quantity) AS total_quantity
    FROM Orders o
    LEFT JOIN OrderItems oi ON o.id = oi.order_id
    WHERE o.user_id = @p_user_id
        AND (@p_from_date IS NULL OR o.created_at >= @p_from_date)
        AND (@p_to_date IS NULL OR o.created_at <= @p_to_date)
    GROUP BY o.id, o.order_number, o.created_at, o.status, o.payment_method, o.total
);
GO

-- Function: Get top selling products
CREATE OR ALTER FUNCTION [dbo].[fn_get_top_selling_products](
    @p_top_n int = 10,
    @p_from_date datetime2 = NULL,
    @p_to_date datetime2 = NULL
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (@p_top_n)
        p.id AS product_id,
        p.name AS product_name,
        p.sku,
        p.price,
        COUNT(oi.id) AS times_sold,
        SUM(oi.quantity) AS total_quantity_sold,
        SUM(oi.total_price) AS total_revenue,
        AVG(oi.unit_price) AS average_selling_price
    FROM Products p
    INNER JOIN OrderItems oi ON p.id = oi.product_id
    INNER JOIN Orders o ON oi.order_id = o.id
    WHERE (@p_from_date IS NULL OR o.created_at >= @p_from_date)
        AND (@p_to_date IS NULL OR o.created_at <= @p_to_date)
        AND o.status IN ('Processing', 'Shipped', 'Delivered')
    GROUP BY p.id, p.name, p.sku, p.price
    ORDER BY total_quantity_sold DESC
);
GO

-- Function: Get products low on stock
CREATE OR ALTER FUNCTION [dbo].[fn_get_products_low_on_stock](
    @p_threshold int = 20
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        p.id AS product_id,
        p.name AS product_name,
        p.sku,
        p.status AS product_status,
        pi.warehouse_code,
        pi.quantity,
        pi.available_quantity,
        pi.reserved_quantity,
        pi.last_restocked
    FROM Products p
    INNER JOIN ProductInventories pi ON p.id = pi.product_id
    WHERE pi.available_quantity <= @p_threshold
        AND p.status = 'Active'
        AND pi.status = 'InStock'
);
GO

-- Function: Get user activity summary
CREATE OR ALTER FUNCTION [dbo].[fn_get_user_activity_summary](
    @p_user_id uniqueidentifier
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        @p_user_id AS user_id,
        (SELECT COUNT(*) FROM Orders WHERE user_id = @p_user_id) AS total_orders,
        (SELECT SUM(total) FROM Orders WHERE user_id = @p_user_id AND status = 'Delivered') AS total_spent,
        (SELECT COUNT(*) FROM ProductReviews WHERE user_id = @p_user_id) AS total_reviews,
        (SELECT COUNT(*) FROM UserSessions WHERE user_id = @p_user_id AND status = 'Active') AS active_sessions,
        (SELECT MAX(last_activity_at) FROM UserSessions WHERE user_id = @p_user_id) AS last_activity,
        (SELECT AVG(CAST(rating AS float)) FROM ProductReviews WHERE user_id = @p_user_id) AS average_rating
);
GO

-- ============================================
-- INDEXES
-- ============================================

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_order_items_order_id' AND object_id = OBJECT_ID('OrderItems'))
    CREATE INDEX ix_order_items_order_id ON OrderItems (order_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_order_items_product_id' AND object_id = OBJECT_ID('OrderItems'))
    CREATE INDEX ix_order_items_product_id ON OrderItems (product_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_orders_user_id' AND object_id = OBJECT_ID('Orders'))
    CREATE INDEX ix_orders_user_id ON Orders (user_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_order_status_histories_order_id' AND object_id = OBJECT_ID('OrderStatusHistories'))
    CREATE INDEX ix_order_status_histories_order_id ON OrderStatusHistories (order_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_product_inventories_product_id' AND object_id = OBJECT_ID('ProductInventories'))
    CREATE INDEX ix_product_inventories_product_id ON ProductInventories (product_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_product_reviews_product_id' AND object_id = OBJECT_ID('ProductReviews'))
    CREATE INDEX ix_product_reviews_product_id ON ProductReviews (product_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_product_reviews_user_id' AND object_id = OBJECT_ID('ProductReviews'))
    CREATE INDEX ix_product_reviews_user_id ON ProductReviews (user_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_user_profiles_user_id' AND object_id = OBJECT_ID('UserProfiles'))
    CREATE UNIQUE INDEX ix_user_profiles_user_id ON UserProfiles (user_id);
GO

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_user_sessions_user_id' AND object_id = OBJECT_ID('UserSessions'))
    CREATE INDEX ix_user_sessions_user_id ON UserSessions (user_id);
GO

-- ============================================
-- FOREIGN KEY CONSTRAINTS
-- ============================================

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_order_items_orders_order_id')
    ALTER TABLE OrderItems 
        ADD CONSTRAINT fk_order_items_orders_order_id 
        FOREIGN KEY (order_id) REFERENCES Orders (id) ON DELETE CASCADE;
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_order_items_products_product_id')
    ALTER TABLE OrderItems 
        ADD CONSTRAINT fk_order_items_products_product_id 
        FOREIGN KEY (product_id) REFERENCES Products (id);
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_orders_users_user_id')
    ALTER TABLE Orders 
        ADD CONSTRAINT fk_orders_users_user_id 
        FOREIGN KEY (user_id) REFERENCES Users (id) ON DELETE CASCADE;
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_order_status_histories_orders_order_id')
    ALTER TABLE OrderStatusHistories 
        ADD CONSTRAINT fk_order_status_histories_orders_order_id 
        FOREIGN KEY (order_id) REFERENCES Orders (id) ON DELETE CASCADE;
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_product_inventories_products_product_id')
    ALTER TABLE ProductInventories 
        ADD CONSTRAINT fk_product_inventories_products_product_id 
        FOREIGN KEY (product_id) REFERENCES Products (id) ON DELETE CASCADE;
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_product_reviews_products_product_id')
    ALTER TABLE ProductReviews 
        ADD CONSTRAINT fk_product_reviews_products_product_id 
        FOREIGN KEY (product_id) REFERENCES Products (id) ON DELETE CASCADE;
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_product_reviews_users_user_id')
    ALTER TABLE ProductReviews 
        ADD CONSTRAINT fk_product_reviews_users_user_id 
        FOREIGN KEY (user_id) REFERENCES Users (id);
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_user_profiles_users_user_id')
    ALTER TABLE UserProfiles 
        ADD CONSTRAINT fk_user_profiles_users_user_id 
        FOREIGN KEY (user_id) REFERENCES Users (id) ON DELETE CASCADE;
GO

IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'fk_user_sessions_users_user_id')
    ALTER TABLE UserSessions 
        ADD CONSTRAINT fk_user_sessions_users_user_id 
        FOREIGN KEY (user_id) REFERENCES Users (id) ON DELETE CASCADE;
GO
