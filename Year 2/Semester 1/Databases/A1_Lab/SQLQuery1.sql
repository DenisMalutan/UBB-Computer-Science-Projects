-- 1. Create the Database
CREATE DATABASE EquipmentStore2;
GO

USE EquipmentStore2;
GO

-- 2. Create Categories Table
CREATE TABLE Categories (
    CategoryID int PRIMARY KEY IDENTITY(1,1),
    Name varchar(50) NOT NULL,
    Description varchar(255)
);

-- 3. Create Manufacturers Table (NEW)
CREATE TABLE Manufacturers (
    ManufacturerID int PRIMARY KEY IDENTITY(1,1),
    Name varchar(100) NOT NULL,
    Country varchar(50)
);

-- 4. Create Customers Table
CREATE TABLE Customers (
    CustomerID int PRIMARY KEY IDENTITY(1,1),
    FirstName varchar(50) NOT NULL,
    LastName varchar(50) NOT NULL,
    Email varchar(100) NOT NULL,
    Phone varchar(20)
);

-- 5. Create Employees Table (NEW)
CREATE TABLE Employees (
    EmployeeID int PRIMARY KEY IDENTITY(1,1),
    FirstName varchar(50) NOT NULL,
    LastName varchar(50) NOT NULL,
    JobTitle varchar(50)
);

-- 6. Create Shippers Table (NEW)
CREATE TABLE Shippers (
    ShipperID int PRIMARY KEY IDENTITY(1,1),
    CompanyName varchar(100) NOT NULL,
    ContactPhone varchar(20)
);

-- 7. Create Equipment Table (Modified to include ManufacturerID)
CREATE TABLE Equipment (
    EquipmentID int PRIMARY KEY IDENTITY(1,1),
    Name varchar(100) NOT NULL,
    Price decimal(10,2) NOT NULL,
    CategoryID int,
    ManufacturerID int,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    FOREIGN KEY (ManufacturerID) REFERENCES Manufacturers(ManufacturerID)
);

-- 8. Create Orders Table (Modified to include EmployeeID and ShipperID)
CREATE TABLE Orders (
    OrderID int PRIMARY KEY IDENTITY(1,1),
    CustomerID int,
    EmployeeID int,
    ShipperID int,
    OrderDate datetime DEFAULT GETDATE(),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    FOREIGN KEY (ShipperID) REFERENCES Shippers(ShipperID)
);

-- 9. Create OrderDetails Table
CREATE TABLE OrderDetails (
    OrderDetailID int PRIMARY KEY IDENTITY(1,1),
    OrderID int,
    EquipmentID int,
    Quantity int NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID)
);

-- 10. Create Payments Table (NEW)
CREATE TABLE Payments (
    PaymentID int PRIMARY KEY IDENTITY(1,1),
    OrderID int,
    PaymentDate datetime DEFAULT GETDATE(),
    Amount decimal(10,2) NOT NULL,
    PaymentMethod varchar(50),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- 11. Create Reviews Table (NEW)
CREATE TABLE Reviews (
    ReviewID int PRIMARY KEY IDENTITY(1,1),
    EquipmentID int,
    CustomerID int,
    Rating int CHECK (Rating >= 1 AND Rating <= 5),
    Comment varchar(255),
    ReviewDate datetime DEFAULT GETDATE(),
    FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);