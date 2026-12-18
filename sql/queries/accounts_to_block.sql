WITH failed_attempts AS (
    SELECT ua.account_id,
           ua.login,
           ua.email,
           ua.last_login_at,
           ua.client_id,
           ua.trainer_id,
           ua.receptionist_id,
           ua.technician_id,
           ua.administrator_id,
           COUNT(*)             AS attempt_count,
           MIN(fl.attempted_at) AS first_attempt_at,
           MAX(fl.attempted_at) AS last_attempt_at
    FROM failed_login fl
    JOIN user_account ua ON ua.account_id = fl.account_id
    WHERE ua.is_active          -- only accounts not yet blocked, filtered early
      AND fl.attempted_at > COALESCE(ua.last_login_at, ua.created_at)
    GROUP BY ua.account_id
    HAVING COUNT(*) >= 2
)
SELECT
    fa.account_id,
    fa.login,
    fa.email,
    CASE
        WHEN fa.administrator_id IS NOT NULL THEN 'administrator'
        WHEN fa.trainer_id       IS NOT NULL THEN 'trainer'
        WHEN fa.receptionist_id  IS NOT NULL THEN 'receptionist'
        WHEN fa.technician_id    IS NOT NULL THEN 'technician'
        WHEN fa.client_id        IS NOT NULL THEN 'client'
        ELSE 'unlinked'
    END                                           AS role,
    COALESCE(c.first_name  || ' ' || c.last_name,
             t.first_name  || ' ' || t.last_name,
             r.first_name  || ' ' || r.last_name,
             te.first_name || ' ' || te.last_name,
             a.first_name  || ' ' || a.last_name) AS person_name,
    fa.last_login_at,
    fa.attempt_count,
    fa.first_attempt_at,
    fa.last_attempt_at
FROM failed_attempts fa
LEFT JOIN client        c  ON c.client_id        = fa.client_id
LEFT JOIN trainer       t  ON t.trainer_id       = fa.trainer_id
LEFT JOIN receptionist  r  ON r.receptionist_id  = fa.receptionist_id
LEFT JOIN technician    te ON te.technician_id   = fa.technician_id
LEFT JOIN administrator a  ON a.administrator_id = fa.administrator_id
ORDER BY fa.attempt_count DESC, fa.last_attempt_at DESC;
