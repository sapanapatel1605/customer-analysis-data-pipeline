-- SQL schema for the Customer Analysis Data Pipeline

-- Accounts – SCD Type 1
CREATE TABLE dbo.Account (
    AccountID INT PRIMARY KEY,
    CustomerID INT,
    AccountType VARCHAR(100),
    AccountBalance FLOAT,
    CreatedBy VARCHAR(100),
    CreatedDate DATETIME,
    UpdatedBy VARCHAR(100),
    UpdatedDate DATETIME,
    HashKey BIGINT
);

-- Customers – SCD Type 2
CREATE TABLE dbo.Customer (
    CustomerID INT,
    FullName VARCHAR(255),
    LastName VARCHAR(255),
    FULL_Address VARCHAR(255),
    CreatedBy VARCHAR(100),
    CreatedDate DATETIME,
    UpdatedBy VARCHAR(100),
    UpdatedDate DATETIME,
    HashKey BIGINT,
    IsActive INT,
    PRIMARY KEY (CustomerID, HashKey)
);

-- LoanPayments – SCD Type 1 (Transactional append)
CREATE TABLE dbo.LoanPayment (
    PaymentID INT PRIMARY KEY,
    LoanID INT,
    PaymentDate DATETIME,
    PaymentAmount FLOAT,
    CreatedBy VARCHAR(100),
    CreatedDate DATETIME,
    UpdatedBy VARCHAR(100),
    UpdatedDate DATETIME,
    HashKey BIGINT
);

-- Loans – SCD Type 2
CREATE TABLE dbo.Loan (
    LoanID INT,
    CustomerID INT,
    LoanAmount FLOAT,
    InterestRate FLOAT,
    LoanTerm INT,
    CreatedBy VARCHAR(100),
    CreatedDate DATETIME,
    UpdatedBy VARCHAR(100),
    UpdatedDate DATETIME,
    HashKey BIGINT,
    IsActive INT,
    PRIMARY KEY (LoanID, HashKey)
);

-- Transactions – SCD Type 1
CREATE TABLE dbo.Transaction (
    TransactionID INT PRIMARY KEY,
    AccountID INT,
    TransactionDate DATETIME,
    TransactionAmount FLOAT,
    TransactionType VARCHAR(50),
    CreatedBy VARCHAR(100),
    CreatedDate DATETIME,
    UpdatedBy VARCHAR(100),
    UpdatedDate DATETIME,
    HashKey BIGINT
);
