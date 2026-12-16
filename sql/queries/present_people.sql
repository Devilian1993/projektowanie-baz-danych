WITH present_account_data AS (
    SELECT account_id, entered_at
    FROM entry
    WHERE result
      AND exited_at IS NULL
),

users AS (SELECT user_account.account_id, 'Administrator' AS role_name, first_name, last_name
          FROM administrator
          JOIN user_account ON user_account.administrator_id = administrator.administrator_id

          UNION ALL

          SELECT user_account.account_id, 'Receptionist' AS role_name, first_name, last_name
          FROM receptionist
          JOIN user_account ON user_account.receptionist_id = receptionist.receptionist_id

          UNION ALL

          SELECT user_account.account_id, 'Technician' AS role_name, first_name, last_name
          FROM technician
          JOIN user_account ON user_account.technician_id = technician.technician_id

          UNION ALL

          SELECT user_account.account_id, 'Trainer' AS role_name, first_name, last_name
          FROM trainer
          JOIN user_account ON user_account.trainer_id = trainer.trainer_id

          UNION ALL

          SELECT user_account.account_id, 'Client' AS role_name, first_name, last_name
          FROM client
          JOIN user_account ON user_account.client_id = client.client_id)

SELECT users.role_name,
       users.first_name || ' ' || users.last_name as person_name,
       present_account_data.entered_at
FROM users

JOIN present_account_data ON present_account_data.account_id = users.account_id

ORDER BY users.role_name, present_account_data.entered_at, users.last_name, users.first_name;
