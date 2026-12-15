CREATE TABLE [Роли] (
    [КодРоли] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_Роли] PRIMARY KEY ([КодРоли]),
    CONSTRAINT [UQ_Роли_Наименование] UNIQUE ([Наименование])
);


CREATE TABLE [Пользователи] (
    [КодПользователя] INT IDENTITY(1,1) NOT NULL,
    [Фамилия] NVARCHAR(50) NOT NULL,
    [Имя] NVARCHAR(50) NOT NULL,
    [Отчество] NVARCHAR(50) NULL,
    [Логин] NVARCHAR(50) NOT NULL,
    [КодРоли] INT NOT NULL,
    CONSTRAINT [PK_Пользователи] PRIMARY KEY ([КодПользователя]),
    CONSTRAINT [UQ_Пользователи_Логин] UNIQUE ([Логин]),
    CONSTRAINT [FK_Пользователи_Роли] FOREIGN KEY ([КодРоли]) REFERENCES [Роли]([КодРоли])
);


CREATE TABLE [Категории] (
    [КодКатегории] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(100) NOT NULL,
    CONSTRAINT [PK_Категории] PRIMARY KEY ([КодКатегории]),
    CONSTRAINT [UQ_Категории_Наименование] UNIQUE ([Наименование])
);


CREATE TABLE [Подкатегории] (
    [КодПодкатегории] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(100) NOT NULL,
    [КодКатегории] INT NOT NULL,
    CONSTRAINT [PK_Подкатегории] PRIMARY KEY ([КодПодкатегории]),
    CONSTRAINT [FK_Подкатегории_Категории] FOREIGN KEY ([КодКатегории]) REFERENCES [Категории]([КодКатегории]) ON DELETE CASCADE
);


CREATE TABLE [Толщины] (
    [КодТолщины] INT IDENTITY(1,1) NOT NULL,
    [Значение] DECIMAL(4,1) NOT NULL,
    CONSTRAINT [PK_Толщины] PRIMARY KEY ([КодТолщины]),
    CONSTRAINT [UQ_Толщины_Значение] UNIQUE ([Значение]),
    CONSTRAINT [CK_Толщины_Значение] CHECK ([Значение] >= 0.1 AND [Значение] <= 10.0)
);


CREATE TABLE [Детали] (
    [КодДетали] INT IDENTITY(1,1) NOT NULL,
    [Наименование] NVARCHAR(200) NOT NULL,
    [Размеры] NVARCHAR(100) NULL,
    [КодКатегории] INT NOT NULL,
    [Цена] DECIMAL(18,2) NOT NULL,
    CONSTRAINT [PK_Детали] PRIMARY KEY ([КодДетали]),
    CONSTRAINT [FK_Детали_Категории] FOREIGN KEY ([КодКатегории]) REFERENCES [Категории]([КодКатегории]),
    CONSTRAINT [CK_Детали_Цена] CHECK ([Цена] >= 0)
);


CREATE TABLE [ОстаткиНаСкладе] (
    [КодОстатка] INT IDENTITY(1,1) NOT NULL,
    [КодДетали] INT NOT NULL,
    [КодТолщины] INT NOT NULL,
    [Количество] INT NOT NULL,
    CONSTRAINT [PK_ОстаткиНаСкладе] PRIMARY KEY ([КодОстатка]),
    CONSTRAINT [FK_Остатки_Детали] FOREIGN KEY ([КодДетали]) REFERENCES [Детали]([КодДетали]) ON DELETE CASCADE,
    CONSTRAINT [FK_Остатки_Толщины] FOREIGN KEY ([КодТолщины]) REFERENCES [Толщины]([КодТолщины]),
    CONSTRAINT [UQ_Остатки_ДетальТолщина] UNIQUE ([КодДетали], [КодТолщины]),
    CONSTRAINT [CK_Остатки_Количество] CHECK ([Количество] >= 0)
);


CREATE TABLE [Клиенты] (
    [КодКлиента] INT IDENTITY(1,1) NOT NULL,
    [Фамилия] NVARCHAR(50) NOT NULL,
    [Имя] NVARCHAR(50) NOT NULL,
    [Отчество] NVARCHAR(50) NULL,
    CONSTRAINT [PK_Клиенты] PRIMARY KEY ([КодКлиента])
);


CREATE TABLE [Заказы] (
    [КодЗаказа] INT IDENTITY(1,1) NOT NULL,
    [НомерЗаказа] NVARCHAR(20) NOT NULL,
    [ДатаЗаказа] DATE NOT NULL DEFAULT GETDATE(),
    [КодКлиента] INT NOT NULL,
    [КодПользователя] INT NOT NULL,
    CONSTRAINT [PK_Заказы] PRIMARY KEY ([КодЗаказа]),
    CONSTRAINT [UQ_Заказы_Номер] UNIQUE ([НомерЗаказа]),
    CONSTRAINT [FK_Заказы_Клиенты] FOREIGN KEY ([КодКлиента]) REFERENCES [Клиенты]([КодКлиента]),
    CONSTRAINT [FK_Заказы_Пользователи] FOREIGN KEY ([КодПользователя]) REFERENCES [Пользователи]([КодПользователя])
);


CREATE TABLE [СоставЗаказа] (
    [КодПозиции] INT IDENTITY(1,1) NOT NULL,
    [КодЗаказа] INT NOT NULL,
    [КодОстатка] INT NOT NULL,
    [Количество] INT NOT NULL,
    [ЦенаЗаЕдиницу] DECIMAL(18,2) NOT NULL,
    CONSTRAINT [PK_СоставЗаказа] PRIMARY KEY ([КодПозиции]),
    CONSTRAINT [FK_СоставЗаказа_Заказы] FOREIGN KEY ([КодЗаказа]) REFERENCES [Заказы]([КодЗаказа]) ON DELETE CASCADE,
    CONSTRAINT [FK_СоставЗаказа_Остатки] FOREIGN KEY ([КодОстатка]) REFERENCES [ОстаткиНаСкладе]([КодОстатка]),
    CONSTRAINT [CK_СоставЗаказа_Количество] CHECK ([Количество] > 0)
);
GO


INSERT INTO [Роли] ([Наименование]) VALUES (N'Пользователь'), (N'Менеджер'), (N'Администратор');

INSERT INTO [Пользователи] ([Фамилия], [Имя], [Отчество], [Логин], [КодРоли]) VALUES 
(N'Иванов', N'Иван', N'Иванович', N'admin1', 3),
(N'Петров', N'Петр', N'Петрович', N'admin2', 3),
(N'Сидоров', N'Сидор', N'Сидорович', N'manager1', 2),
(N'Смирнов', N'Алексей', N'Владимирович', N'manager2', 2),
(N'Кузнецов', N'Дмитрий', N'Сергеевич', N'manager3', 2),
(N'Попов', N'Андрей', N'Андреевич', N'user1', 1),
(N'Васильев', N'Василий', N'Васильевич', N'user2', 1),
(N'Соколов', N'Сергей', N'Сергеевич', N'user3', 1),
(N'Михайлов', N'Михаил', N'Михайлович', N'user4', 1),
(N'Новиков', N'Николай', N'Николаевич', N'user5', 1),
(N'Федоров', N'Федор', N'Федорович', N'user6', 1),
(N'Морозов', N'Максим', N'Максимович', N'user7', 1),
(N'Волков', N'Владимир', N'Владимирович', N'user8', 1),
(N'Алексеев', N'Алексей', N'Алексеевич', N'user9', 1),
(N'Лебедев', N'Леонид', N'Леонидович', N'user10', 1);

INSERT INTO [Категории] ([Наименование]) VALUES (N'Сталь'), (N'Нержавейка'), (N'Алюминий');

INSERT INTO [Подкатегории] ([Наименование], [КодКатегории]) VALUES 
(N'Листовые детали', 1), (N'Фасонные детали', 1),
(N'Листовые детали', 2), (N'Фасонные детали', 2),
(N'Листовые детали', 3), (N'Фасонные детали', 3);

INSERT INTO [Толщины] ([Значение]) VALUES (0.1), (1.0), (1.5), (2.0), (3.0), (4.0), (5.0), (6.0), (10.0);

INSERT INTO [Детали] ([Наименование], [Размеры], [КодКатегории], [Цена]) VALUES 
(N'СУПР-2Л-2.000.003', N'540.0mm x 22.2mm', 1, 1500.00),
(N'СУПР-1300.010.001', N'580.0mm x 183.1mm', 1, 1200.00),
(N'СУПР-1300.010.002', N'530.0mm x 124.0mm', 1, 1100.00),
(N'СУПР-1300.010.003', N'506.0mm x 92.1mm', 1, 1300.00),
(N'СУПР-1300.4.009.001', N'884.8mm x 629.8mm', 1, 2500.00),
(N'СУПР-2Л-2.008.001', N'629.8mm x 474.8mm', 1, 1800.00),
(N'СУПР-2Л-2.010.003', N'1343.6mm x 369.8mm', 1, 3200.00),
(N'СУПР-2Л-2.010.005', N'1343.6mm x 369.8mm', 1, 3100.00),
(N'СУПР-2Л.010.002', N'480.0mm x 91.8mm', 1, 900.00),
(N'СУПР-2Л.010.006', N'1290.2mm x 530.4mm', 1, 2900.00),
(N'8.0101-5.01.08', N'83.4mm x 24.4mm', 1, 400.00),
(N'СУ-2Л 08.01', N'200.0mm x 170.0mm', 1, 700.00),
(N'LRD 90 1302 081112 012', N'860.0mm x 84.0mm', 1, 2000.00),
(N'LRD 90 1302 081112 001', N'1368.9mm x 203.2mm', 1, 3500.00),
(N'LRD 90 1302 081112 002', N'1368.9mm x 203.2mm', 1, 3500.00),
(N'LRD 90 1302 081112 008', N'160.0mm x 117.1mm', 1, 800.00),
(N'LRD 90 1302 081112 009', N'160.0mm x 117.1mm', 1, 800.00),
(N'LRD 90 1302 081112 011', N'100.0mm x 68.0mm', 1, 500.00),
(N'СУПР-1300.010.007', N'66.5mm x 30.0mm', 2, 1500.00),
(N'8.0101-12.024.002', N'200.0mm x 200.0mm', 2, 3000.00),
(N'8.0101-5.10.01', N'70.0mm x 50.0mm', 2, 1800.00),
(N'LRD 90 1302 081112 004', N'200.0mm x 168.4mm', 2, 2200.00),
(N'LRD 90 1302 081112 005', N'200.0mm x 160.4mm', 2, 2100.00),
(N'LRD 90 1302 081112 006', N'440.4mm x 195.0mm', 2, 2800.00),
(N'LRD 90 1302 081112 007', N'126.4mm x 96.8mm', 2, 1200.00),
(N'LRD 90 1302 081112 003', N'475.0mm x 183.1mm', 2, 2600.00),
(N'LRD 90 1302 081112 010', N'140.0mm x 80.0mm', 2, 1100.00),
(N'ИС 10.1.003.006', N'41.0mm x 15.0mm', 3, 300.00),
(N'СУ-2Л 00.01-01', N'580.0mm x 277.0mm', 3, 4500.00);

INSERT INTO [ОстаткиНаСкладе] ([КодДетали], [КодТолщины], [Количество]) VALUES 
(1, 2, 150), (1, 3, 80), (1, 5, 3),
(2, 2, 200), (2, 4, 120), (2, 7, 50),
(3, 2, 90), (3, 5, 2),
(4, 4, 70), (4, 6, 60),
(5, 5, 40), (5, 9, 1),
(6, 2, 300), (6, 4, 200), (6, 5, 100),
(7, 4, 150), (7, 6, 80),
(8, 2, 500), (8, 5, 300), (8, 7, 50),
(9, 4, 100), (9, 9, 30),
(10, 5, 60), (10, 9, 2),
(11, 2, 800), (11, 4, 600), (11, 5, 400),
(12, 4, 700), (12, 6, 200),
(13, 5, 120), (13, 7, 80),
(14, 6, 150), (14, 9, 50),
(15, 7, 80), (15, 9, 3),
(16, 2, 250), (16, 4, 120), (16, 5, 60),
(17, 4, 180), (17, 6, 90),
(18, 2, 200), (18, 5, 150), (18, 7, 70),
(19, 4, 140), (19, 6, 110),
(20, 5, 100), (20, 9, 20),
(21, 2, 120), (21, 5, 50),
(22, 4, 100), (22, 6, 40),
(23, 3, 70), (23, 5, 30),
(24, 2, 90), (24, 7, 25),
(25, 3, 60), (25, 6, 15),
(26, 2, 80), (26, 5, 35),
(27, 2, 50), (27, 4, 20),
(28, 2, 40), (28, 5, 10),
(29, 3, 30), (29, 5, 5);

INSERT INTO [Клиенты] ([Фамилия], [Имя], [Отчество]) VALUES 
(N'ООО "Стройка"', N'Иван', N'Иванович'),
(N'ИП Петров', N'Петр', N'Петрович'),
(N'ООО "Металлург"', N'Сергей', N'Сергеевич'),
(N'Сидоров', N'Алексей', N'Алексеевич'),
(N'Кузнецов', N'Дмитрий', N'Дмитриевич'),
(N'Смирнова', N'Анна', N'Сергеевна'),
(N'ООО "Ромашка"', N'Николай', N'Николаевич'),
(N'Волков', N'Владимир', N'Владимирович'),
(N'ООО "СтройТрест"', N'Андрей', N'Андреевич'),
(N'Морозов', N'Максим', N'Максимович');


DECLARE @i INT = 1;
DECLARE @OrderDate DATE;
DECLARE @ClientId INT;
DECLARE @UserId INT;
DECLARE @StockId INT;
DECLARE @Price DECIMAL(18,2);
DECLARE @Qty INT;

WHILE @i <= 30
BEGIN
    SET @OrderDate = DATEADD(day, -ABS(CHECKSUM(NEWID())) % 90, CAST(GETDATE() AS DATE));
    SET @ClientId = (SELECT TOP 1 [КодКлиента] FROM [Клиенты] ORDER BY NEWID());
    SET @UserId = (SELECT TOP 1 [КодПользователя] FROM [Пользователи] ORDER BY NEWID());
    
    INSERT INTO [Заказы] ([НомерЗаказа], [ДатаЗаказа], [КодКлиента], [КодПользователя]) 
    VALUES (CONCAT('ORD-', RIGHT('0000' + CAST(@i AS VARCHAR), 4)), @OrderDate, @ClientId, @UserId);
    
    DECLARE @OrderId INT = SCOPE_IDENTITY();
    
    DECLARE @j INT = 1;
    DECLARE @ItemsCount INT = ABS(CHECKSUM(NEWID())) % 3 + 1;
    
    WHILE @j <= @ItemsCount
    BEGIN
        SET @StockId = (SELECT TOP 1 [КодОстатка] FROM [ОстаткиНаСкладе] ORDER BY NEWID());
        SET @Price = (SELECT p.[Цена] FROM [Детали] p 
                      INNER JOIN [ОстаткиНаСкладе] o ON p.[КодДетали] = o.[КодДетали] 
                      WHERE o.[КодОстатка] = @StockId);
        SET @Qty = ABS(CHECKSUM(NEWID())) % 10 + 1;
        
        IF NOT EXISTS (SELECT 1 FROM [СоставЗаказа] WHERE [КодЗаказа] = @OrderId AND [КодОстатка] = @StockId)
        BEGIN
            INSERT INTO [СоставЗаказа] ([КодЗаказа], [КодОстатка], [Количество], [ЦенаЗаЕдиницу])
            VALUES (@OrderId, @StockId, @Qty, @Price);
        END
        SET @j = @j + 1;
    END
    SET @i = @i + 1;
END
GO
