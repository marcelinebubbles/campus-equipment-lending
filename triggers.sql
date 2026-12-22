USE campus_lending_26;

-- Prevent overlapping custody intervals for the same physical asset.
-- Install after build.sql has loaded the initial synthetic dataset.
DELIMITER //
CREATE TRIGGER loan_no_overlap_bi
BEFORE INSERT ON loan
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1
    FROM loan l
    WHERE l.asset_id = NEW.asset_id
      AND l.issued_on <= COALESCE(NEW.returned_on, '9999-12-31')
      AND NEW.issued_on <= COALESCE(l.returned_on, '9999-12-31')
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Overlapping loan period for asset';
  END IF;
END//

CREATE TRIGGER loan_no_overlap_bu
BEFORE UPDATE ON loan
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1
    FROM loan l
    WHERE l.asset_id = NEW.asset_id
      AND l.loan_id <> OLD.loan_id
      AND l.issued_on <= COALESCE(NEW.returned_on, '9999-12-31')
      AND NEW.issued_on <= COALESCE(l.returned_on, '9999-12-31')
  ) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Overlapping loan period for asset';
  END IF;
END//
DELIMITER ;
