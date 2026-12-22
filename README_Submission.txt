CAMPUS EQUIPMENT LENDING — SUBMISSION FILES

1. Campus_Equipment_Lending_Revised_Report.docx
   Editable course report. The report uses the teacher's requested title and template-style cover.

2. Campus_Equipment_Lending_Revised_Report.pdf
   PDF preview/export of the report.

3. build.sql
   Creates campus_lending_26 and loads the four core relations plus the availability view and synthetic data.

4. triggers.sql
   Run after build.sql. Adds BEFORE INSERT and BEFORE UPDATE triggers to reject overlapping custody periods.

5. test_cases.sql
   Baseline checks, a rollback demonstration, and commented negative tests to execute individually.

IMPORTANT BEFORE SUBMISSION:
- Replace the GitHub repository placeholder in the report with your real repository URL.
- Run build.sql, then triggers.sql, then test_cases.sql in MySQL 8.4.
- Confirm the trigger test and all expected row counts on your installation. The test table in the report is a test plan, not a claim that every negative test was independently executed here.
- Upload the SQL files to the same GitHub repository and make sure the report matches the submitted scripts.
