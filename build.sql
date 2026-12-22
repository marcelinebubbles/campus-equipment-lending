CREATE DATABASE campus_lending_26 CHARACTER SET utf8mb4;
USE campus_lending_26;

CREATE TABLE category(
 category_id INT PRIMARY KEY,
 label VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE borrower(
 borrower_id INT PRIMARY KEY,
 display_name VARCHAR(60) NOT NULL,
 email VARCHAR(90) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE asset(
 asset_id INT PRIMARY KEY,
 tag VARCHAR(20) NOT NULL UNIQUE,
 category_id INT NOT NULL,
 FOREIGN KEY(category_id) REFERENCES category(category_id)
) ENGINE=InnoDB;

CREATE TABLE loan(
 loan_id INT AUTO_INCREMENT PRIMARY KEY,
 asset_id INT NOT NULL,
 borrower_id INT NOT NULL,
 issued_on DATE NOT NULL,
 due_on DATE NOT NULL,
 returned_on DATE,
 open_asset INT GENERATED ALWAYS AS (IF(returned_on IS NULL,asset_id,NULL)) STORED,
 UNIQUE KEY one_open(open_asset),
 KEY follow_up(returned_on,due_on),
 FOREIGN KEY(asset_id) REFERENCES asset(asset_id),
 FOREIGN KEY(borrower_id) REFERENCES borrower(borrower_id),
 CONSTRAINT due_after_issue CHECK(due_on>issued_on),
 CONSTRAINT valid_return CHECK(returned_on IS NULL OR returned_on>=issued_on)
) ENGINE=InnoDB;

INSERT INTO category VALUES
(1,'Camera'),(2,'Tripod'),(3,'Microphone'),(4,'Projector'),(5,'Recorder');

CREATE TEMPORARY TABLE nums(n INT PRIMARY KEY);
INSERT INTO nums
WITH RECURSIVE seq AS (
 SELECT 1 n UNION ALL SELECT n+1 FROM seq WHERE n<1000
)
SELECT n FROM seq;

INSERT INTO borrower
SELECT n,CONCAT('Student ',n),CONCAT('s',n,'@example.org')
FROM nums WHERE n<=500;

INSERT INTO asset
SELECT n,CONCAT('EQ-',LPAD(n,4,'0')),1+MOD(n-1,5)
FROM nums;

CREATE TEMPORARY TABLE cycles AS SELECT n AS k FROM nums WHERE n<=50;

INSERT INTO loan(loan_id,asset_id,borrower_id,issued_on,due_on,returned_on)
SELECT (k-1)*1000+n,n,1+MOD(n-1+17*k,500),d,
 DATE_ADD(d,INTERVAL (IF(k=50,1+MOD(FLOOR((n-1)/5),10),4)) DAY),
 IF(k=50 AND n<=200,NULL,DATE_ADD(d,INTERVAL (IF(k=50,1,1+MOD(n+k,6))) DAY))
FROM (
 SELECT n,k,DATE_SUB('2026-11-30',INTERVAL ((50-k)*7) DAY) d
 FROM nums CROSS JOIN cycles
) s ORDER BY k,n;

CREATE SQL SECURITY INVOKER VIEW available_asset AS
SELECT a.asset_id,a.tag,c.label
FROM asset a JOIN category c USING(category_id)
WHERE NOT EXISTS(
 SELECT 1 FROM loan l WHERE l.open_asset=a.asset_id
);

-- Optional deployment step: run triggers.sql after the seed data is loaded.
