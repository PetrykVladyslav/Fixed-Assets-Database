-- Адміністратор
CREATE LOGIN admin_user WITH PASSWORD = '*password here*';
CREATE USER admin_user FOR LOGIN admin_user;
ALTER ROLE db_owner ADD MEMBER admin_user;

--Працівник
CREATE LOGIN worker_user0 WITH PASSWORD = '*password here*';
CREATE USER worker_user0 FOR LOGIN worker_user0;
GRANT SELECT, INSERT ON Reports TO worker_user0;
GRANT SELECT ON Main_means TO worker_user0;
GRANT SELECT ON Materially_responsible_person TO worker_user0;
GRANT SELECT ON Providers TO worker_user0;

-- Перегляд ролей БД та користувачів
SELECT
    dp.name AS PrincipalName,
    dp.type_desc AS PrincipalType,
    drm.role_principal_id AS RoleID,
    dp2.name AS RoleName,
    sl.name AS LoginName
FROM
    sys.database_principals AS dp
LEFT JOIN
    sys.database_role_members AS drm ON dp.principal_id = drm.member_principal_id
LEFT JOIN
    sys.database_principals AS dp2 ON drm.role_principal_id = dp2.principal_id
LEFT JOIN
    sys.server_principals AS sl ON dp.sid = sl.sid -- Зв'язок з логінами
WHERE
    dp.type IN ('S', 'U') -- S = SQL_USER, U = WINDOWS_USER
    OR dp.type = 'R'      -- R = DATABASE_ROLE
ORDER BY
    dp.name;