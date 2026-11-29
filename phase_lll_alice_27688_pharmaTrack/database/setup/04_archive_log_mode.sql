
-- Verify the current database archive log configuration.
-- Run in CDB$ROOT.

ALTER SESSION SET CONTAINER = CDB$ROOT;

ARCHIVE LOG LIST;

SELECT LOG_MODE
FROM V$DATABASE;
