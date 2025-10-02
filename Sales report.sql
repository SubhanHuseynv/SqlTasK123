CREATE DATABASE [Sales report]
USE [Sales report]



--Sellers:
--SellerID (int, primary key)
--SellerName (nvarchar)
--Region (nvarchar)

CREATE TABLE Sellers(
SellerID INT PRIMARY KEY IDENTITY,
SellerName NVARCHAR(50) NOT NULL,
Region NVARCHAR(75) NOT NULL
)

--Customers:
--CustomerID (int, primary key)
--CustomerName (nvarchar)
--City (nvarchar)
--Country (nvarchar)


CREATE TABLE Customers(
CustomerID INT PRIMARY KEY IDENTITY,
CustomerName NVARCHAR(50) NOT NULL,
City NVARCHAR(75) NOT NULL,
Country NVARCHAR(75) NOT NULL
)

--Products:
--ProductID (int, primary key)
--ProductName (nvarchar)
--Category (nvarchar)
--UnitPrice (decimal)

CREATE TABLE Products(
ProductID INT PRIMARY KEY IDENTITY,
ProductName NVARCHAR(100) NOT NULL,
Category NVARCHAR(30) NOT NULL,
UnitPrice DECIMAL(7,2) NOT NULL
)

--Orders:
--OrderID (int, primary key)
--OrderDate (datetime)
--CustomerID (int, foreign key to Customers)
--SellerID (int, foreign key to Sellers)


CREATE TABLE Orders(
OrderID INT PRIMARY KEY IDENTITY,
OrderDate DATETIME NOT NULL,
CustomerID INT REFERENCES Customers(CustomerID) NOT NULL,
SellerID INT REFERENCES Sellers(SellerID) NOT NULL
)

--OrderItems:
--OrderItemID (int, primary key)
--OrderID (int, foreign key to Orders)
--ProductID (int, foreign key to Products)
--Quantity (int)
--UnitPrice (decimal)


CREATE TABLE OrderItems(
OrderItemID INT PRIMARY KEY IDENTITY,
OrderID INT REFERENCES Orders(OrderID) NOT NULL,
ProductID INT REFERENCES Products(ProductID) NOT NULL,
Quantity INT NOT NULL,
UnitPrice DECIMAL(7,2) NOT NULL
)

--1.Hər ay üçün ən çox satış məbləği edən(en chox satan) satıcını göstər.

ALTER VIEW GetSeller
AS
SELECT s.SellerName,oi.UnitPrice,o.OrderDate,oi.Quantity FROM OrderItems oi
JOIN Orders AS o
ON oi.OrderID=o.OrderID
JOIN Sellers AS s
ON o.SellerID=s.SellerID

ALTER VIEW GetSellTotal
AS
SELECT SellerName,UnitPrice*COUNT(UnitPrice)*Quantity AS Total,OrderDate FROM GetSeller
GROUP BY SellerName,UnitPrice,OrderDate,Quantity


 ALTER PROCEDURE usp_GetDate @startdate DATE,@enddate DATE
 AS
 SELECT SellerName,Total FROM GetSellTotal AS g
WHERE g.Total=(SELECT MAX(Total) FROM GetSellTotal) AND OrderDate BETWEEN @startdate AND @enddate


  EXEC usp_GetDate '2019.08.02','2025.07.8'


  --2.Hər bir satıcının satdığı məhsul kateqoriyalarına görə ümumi satış məbləğini göstər.

CREATE VIEW GetCat
AS
SELECT s.SellerName,p.Category,p.UnitPrice,oi.Quantity FROM OrderItems AS oi
JOIN Orders AS o
ON oi.OrderID=o.OrderID
JOIN Sellers AS s
ON o.SellerID=s.SellerID
JOIN Products AS p
ON oi.ProductID=p.ProductID

ALTER VIEW GetCount
AS
SELECT SellerName,Category,SUM(UnitPrice) * SUM(Quantity)AS [Total] FROM GetCat
GROUP BY SellerName,Category


SELECT * FROM GetCount




--3.Hər bölgə (Region) üzrə ən çox satış edən satıcını müəyyən et.


CREATE VIEW GetSel
AS
SELECT s.SellerName,s.Region,oi.Quantity FROM OrderItems AS oi
JOIN Orders AS o
ON oi.OrderID=o.OrderID
JOIN Sellers AS s
ON o.SellerID=s.SellerID


ALTER VIEW GetReg
AS
SELECT Region AS Seller,MAX(Sale)AS [Sale]  FROM (SELECT Region,SellerName,SUM(QUANTITY) AS [Sale] FROM GetSel
GROUP BY SellerName,Region)AS sub
GROUP BY Region



--4.Müştərilərdən hər hansı biri ilin hansı aylarında ən çox alış-veriş edib göstər(Mueyyen bir Id-li mushteri)


CREATE VIEW GetCustomSale
AS
SELECT c.CustomerID,c.CustomerName,oi.Quantity*oi.UnitPrice AS Total,o.OrderDate FROM OrderItems AS oi
JOIN Orders AS o
ON oi.OrderID=o.OrderID
JOIN Customers AS c
ON o.CustomerID=c.CustomerID


ALTER PROCEDURE usp_GetID @id INT,@starttime DATE,@endtime DATE
AS
SELECT CustomerName,MAX(Total) AS [Total],OrderDate FROM (SELECT * FROM GetCustomSale
WHERE CustomerID=@id AND OrderDate BETWEEN @starttime and @endtime) AS sub
GROUP BY CustomerName,OrderDate



EXEC usp_GetID 2 ,'2025','2026'





--5.Son 7 günün satışlarını göstərən bir hesabat sorğusu. Hər bir satıcının son 7 gün ərzində: Neçə sifariş qəbul etdiyi ve Ümumi satış məbləği





