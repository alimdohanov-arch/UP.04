IF DB_ID(N'HelpDesk_Dohanov') IS NULL
BEGIN
    CREATE DATABASE [HelpDesk_Dohanov];
END;
GO

USE [HelpDesk_Dohanov];
GO

IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles
    (
        Id int IDENTITY(1, 1) PRIMARY KEY,
        Name nvarchar(40) NOT NULL UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Categories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Categories
    (
        Id int IDENTITY(1, 1) PRIMARY KEY,
        Name nvarchar(80) NOT NULL UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Priorities', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Priorities
    (
        Id int IDENTITY(1, 1) PRIMARY KEY,
        Name nvarchar(40) NOT NULL UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Statuses', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Statuses
    (
        Id int IDENTITY(1, 1) PRIMARY KEY,
        Name nvarchar(40) NOT NULL UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users
    (
        Id int IDENTITY(1, 1) PRIMARY KEY,
        Login nvarchar(60) NOT NULL UNIQUE,
        PasswordHash nvarchar(300) NOT NULL,
        FullName nvarchar(160) NOT NULL,
        RoleId int NOT NULL,
        IsActive bit NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
        CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(Id)
    );
END;

IF OBJECT_ID(N'dbo.Tickets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tickets
    (
        Id int IDENTITY(1, 1) PRIMARY KEY,
        Title nvarchar(200) NOT NULL,
        Description nvarchar(max) NOT NULL,
        CategoryId int NOT NULL,
        PriorityId int NOT NULL,
        StatusId int NOT NULL,
        CreatedBy int NOT NULL,
        AssignedTo int NULL,
        CreatedAt datetime2 NOT NULL CONSTRAINT DF_Tickets_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT FK_Tickets_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(Id),
        CONSTRAINT FK_Tickets_Priorities FOREIGN KEY (PriorityId) REFERENCES dbo.Priorities(Id),
        CONSTRAINT FK_Tickets_Statuses FOREIGN KEY (StatusId) REFERENCES dbo.Statuses(Id),
        CONSTRAINT FK_Tickets_Creator FOREIGN KEY (CreatedBy) REFERENCES dbo.Users(Id),
        CONSTRAINT FK_Tickets_Assignee FOREIGN KEY (AssignedTo) REFERENCES dbo.Users(Id)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Roles)
BEGIN
    INSERT dbo.Roles (Name)
    VALUES (N'Администратор'), (N'Специалист'), (N'Пользователь');
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Categories)
BEGIN
    INSERT dbo.Categories (Name)
    VALUES
        (N'Оборудование'),
        (N'Программное обеспечение'),
        (N'Сеть'),
        (N'Учётная запись'),
        (N'Периферия'),
        (N'Другое');
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Priorities)
BEGIN
    INSERT dbo.Priorities (Name)
    VALUES (N'Низкий'), (N'Средний'), (N'Высокий');
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Statuses)
BEGIN
    INSERT dbo.Statuses (Name)
    VALUES (N'Новая'), (N'В работе'), (N'Выполнена'), (N'Отклонена');
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Login = N'admin')
BEGIN
    INSERT dbo.Users (Login, PasswordHash, FullName, RoleId, IsActive)
    VALUES
    (
        N'admin',
        N'100000:PV9L1Mqvh7dr3ckd+9KeWg==:TMWpxA5DMuXoD1QKoaQqhXTJJ0GQRB3jqY3KmfdErhg=',
        N'Администратор HelpDesk',
        1,
        1
    );
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Login = N'support1')
BEGIN
    INSERT dbo.Users (Login, PasswordHash, FullName, RoleId, IsActive)
    VALUES
    (
        N'support1',
        N'100000:K1pguiYoqZinvFalHcVZoA==:GrtGWHclDOxj1tobI//6btLT+bb/8tq7m+0D3rUMcRQ=',
        N'Специалист HelpDesk',
        2,
        1
    );
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Login = N'user1')
BEGIN
    INSERT dbo.Users (Login, PasswordHash, FullName, RoleId, IsActive)
    VALUES
    (
        N'user1',
        N'100000:1VN51Pl2Oz9SJZLf1ZptLw==:i1LJvnKa5yqYVF/j/l65j+enXzUB5sTGTkLILrtAqf4=',
        N'Пользователь HelpDesk',
        3,
        1
    );
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Tickets)
BEGIN
    INSERT dbo.Tickets (Title, Description, CategoryId, PriorityId, StatusId, CreatedBy)
    VALUES
        (N'Нет доступа в Интернет', N'Рабочая станция не подключается к сети', 3, 3, 1, 3),
        (N'Не открывается Word', N'Ошибка при запуске текстового редактора', 2, 2, 2, 3),
        (N'Не печатает принтер', N'Проверить очередь и подключение принтера', 5, 2, 3, 3),
        (N'Сброс пароля', N'Восстановление доступа к учётной записи', 4, 1, 1, 3),
        (N'Замена клавиатуры', N'Некорректно работают клавиши', 5, 2, 2, 3);
END;

SELECT
    t.Id,
    t.Title,
    c.Name AS Category,
    p.Name AS Priority,
    s.Name AS Status,
    u.FullName AS CreatedBy
FROM dbo.Tickets AS t
INNER JOIN dbo.Categories AS c ON c.Id = t.CategoryId
INNER JOIN dbo.Priorities AS p ON p.Id = t.PriorityId
INNER JOIN dbo.Statuses AS s ON s.Id = t.StatusId
INNER JOIN dbo.Users AS u ON u.Id = t.CreatedBy
ORDER BY t.Id;
GO
