-- Production SQL Server Full Backup with Compression, Checksum & RESTORE VERIFYONLY
DECLARE @DbName SYSNAME = N'CorpERP_Prod';
DECLARE @Stamp VARCHAR(20) = CONVERT(VARCHAR(8), GETDATE(), 112) + '_' + REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '');
DECLARE @BackupPath NVARCHAR(400) = N'\backup-nas\sql-dumps' + @DbName + '_FULL_' + @Stamp + '.bak';

BACKUP DATABASE @DbName
TO DISK = @BackupPath
WITH COMPRESSION, CHECKSUM, STATS = 10, INIT;

RESTORE VERIFYONLY FROM DISK = @BackupPath WITH CHECKSUM;
GO
