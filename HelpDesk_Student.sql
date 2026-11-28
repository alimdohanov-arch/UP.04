

USE master;
GO

IF DB_ID(N'HelpDesk_Student') IS NOT NULL
BEGIN
    THROW 50001, N'База HelpDesk_Student уже существует. Не запускайте скрипт повторно поверх готовой базы.', 1;
END;
GO

CREATE DATABASE [HelpDesk_Student];
GO

USE [HelpDesk_Student];
GO

SET NOCOUNT ON;
GO


CREATE TABLE dbo.Roles
(
    Id   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Roles PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL CONSTRAINT UQ_Roles_Name UNIQUE
);
GO


CREATE TABLE dbo.Categories
(
    Id   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_Categories_Name UNIQUE
);
GO


CREATE TABLE dbo.Priorities
(
    Id        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Priorities PRIMARY KEY,
    Name      NVARCHAR(50) NOT NULL CONSTRAINT UQ_Priorities_Name UNIQUE,
    SortOrder INT NOT NULL
);
GO


CREATE TABLE dbo.Statuses
(
    Id   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Statuses PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL CONSTRAINT UQ_Statuses_Name UNIQUE
);
GO


CREATE TABLE dbo.Users
(
    Id           INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    Login        NVARCHAR(50) NOT NULL CONSTRAINT UQ_Users_Login UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    FullName     NVARCHAR(150) NOT NULL,
    RoleId       INT NOT NULL,
    IsActive     BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
    CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(Id)
);
GO


CREATE TABLE dbo.Tickets
(
    Id             INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tickets PRIMARY KEY,
    UserId         INT NOT NULL,
    CategoryId     INT NOT NULL,
    Description    NVARCHAR(1000) NOT NULL,
    PriorityId     INT NOT NULL,
    StatusId       INT NOT NULL,
    AssignedUserId INT NULL,
    CreatedAt      DATETIME2 NOT NULL CONSTRAINT DF_Tickets_CreatedAt DEFAULT (SYSDATETIME()),
    UpdatedAt      DATETIME2 NULL,
    CONSTRAINT FK_Tickets_Users FOREIGN KEY (UserId) REFERENCES dbo.Users(Id),
    CONSTRAINT FK_Tickets_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(Id),
    CONSTRAINT FK_Tickets_Priorities FOREIGN KEY (PriorityId) REFERENCES dbo.Priorities(Id),
    CONSTRAINT FK_Tickets_Statuses FOREIGN KEY (StatusId) REFERENCES dbo.Statuses(Id),
    CONSTRAINT FK_Tickets_AssignedUser FOREIGN KEY (AssignedUserId) REFERENCES dbo.Users(Id)
);
GO


INSERT INTO dbo.Roles (Name)
VALUES (N'Пользователь'), (N'Специалист'), (N'Администратор');
GO


INSERT INTO dbo.Categories (Name)
VALUES
    (N'Оборудование'),
    (N'Программное обеспечение'),
    (N'Сеть'),
    (N'Учётная запись'),
    (N'Периферия'),
    (N'Другое');
GO


INSERT INTO dbo.Priorities (Name, SortOrder)
VALUES (N'Низкий', 1), (N'Средний', 2), (N'Высокий', 3);
GO


INSERT INTO dbo.Statuses (Name)
VALUES (N'Новая'), (N'В работе'), (N'Выполнена'), (N'Отклонена');
GO


INSERT INTO dbo.Users (Login, PasswordHash, FullName, RoleId, IsActive)
SELECT N'admin', N'TEMP_ADMIN', N'Администратор системы', Id, 1
FROM dbo.Roles WHERE Name = N'Администратор'
UNION ALL
SELECT N'support1', N'TEMP_SUPPORT', N'Специалист технической поддержки', Id, 1
FROM dbo.Roles WHERE Name = N'Специалист'
UNION ALL
SELECT N'user1', N'TEMP_USER', N'Тестовый пользователь', Id, 1
FROM dbo.Roles WHERE Name = N'Пользователь';
GO


DECLARE
    @UserId INT,
    @SupportId INT,
    @EquipmentId INT,
    @SoftwareId INT,
    @NetworkId INT,
    @AccountId INT,
    @PeripheralId INT,
    @LowId INT,
    @MediumId INT,
    @HighId INT,
    @NewId INT,
    @InProgressId INT,
    @CompletedId INT,
    @RejectedId INT;

SELECT @UserId = Id FROM dbo.Users WHERE Login = N'user1';
SELECT @SupportId = Id FROM dbo.Users WHERE Login = N'support1';
SELECT @EquipmentId = Id FROM dbo.Categories WHERE Name = N'Оборудование';
SELECT @SoftwareId = Id FROM dbo.Categories WHERE Name = N'Программное обеспечение';
SELECT @NetworkId = Id FROM dbo.Categories WHERE Name = N'Сеть';
SELECT @AccountId = Id FROM dbo.Categories WHERE Name = N'Учётная запись';
SELECT @PeripheralId = Id FROM dbo.Categories WHERE Name = N'Периферия';
SELECT @LowId = Id FROM dbo.Priorities WHERE Name = N'Низкий';
SELECT @MediumId = Id FROM dbo.Priorities WHERE Name = N'Средний';
SELECT @HighId = Id FROM dbo.Priorities WHERE Name = N'Высокий';
SELECT @NewId = Id FROM dbo.Statuses WHERE Name = N'Новая';
SELECT @InProgressId = Id FROM dbo.Statuses WHERE Name = N'В работе';
SELECT @CompletedId = Id FROM dbo.Statuses WHERE Name = N'Выполнена';
SELECT @RejectedId = Id FROM dbo.Statuses WHERE Name = N'Отклонена';

INSERT INTO dbo.Tickets
    (UserId, CategoryId, Description, PriorityId, StatusId, AssignedUserId)
VALUES
    (@UserId, @NetworkId,    N'Нет доступа в Интернет',                    @HighId,   @NewId,        NULL),
    (@UserId, @SoftwareId,   N'Не запускается Microsoft Word',              @MediumId, @InProgressId, @SupportId),
    (@UserId, @EquipmentId,  N'Не включается компьютер',                    @HighId,   @InProgressId, @SupportId),
    (@UserId, @PeripheralId, N'Не работает принтер',                        @MediumId, @NewId,        NULL),
    (@UserId, @AccountId,    N'Не удаётся войти в учётную запись',          @HighId,   @RejectedId,   @SupportId);
GO


SELECT * FROM dbo.Roles;
SELECT * FROM dbo.Categories;
SELECT * FROM dbo.Priorities ORDER BY SortOrder;
SELECT * FROM dbo.Statuses;
SELECT Id, Login, FullName, RoleId, IsActive FROM dbo.Users;
SELECT * FROM dbo.Tickets;
GO


SELECT
    t.Id,
    u.FullName AS [Пользователь],
    c.Name AS [Категория],
    t.Description AS [Описание],
    p.Name AS [Приоритет],
    s.Name AS [Статус],
    t.CreatedAt AS [Дата создания]
FROM dbo.Tickets AS t
INNER JOIN dbo.Users AS u ON t.UserId = u.Id
INNER JOIN dbo.Categories AS c ON t.CategoryId = c.Id
INNER JOIN dbo.Priorities AS p ON t.PriorityId = p.Id
INNER JOIN dbo.Statuses AS s ON t.StatusId = s.Id
ORDER BY t.Id;
GO


SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
  AND TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME;
GO

