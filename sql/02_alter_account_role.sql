BEGIN;

ALTER TABLE user_account
    ADD COLUMN client_id         INTEGER,
    ADD COLUMN trainer_id        INTEGER,
    ADD COLUMN receptionist_id   INTEGER,
    ADD COLUMN technician_id     INTEGER,
    ADD COLUMN administrator_id  INTEGER;

UPDATE user_account ua SET client_id        = c.client_id
FROM client c        WHERE c.account_id = ua.account_id;

UPDATE user_account ua SET trainer_id       = t.trainer_id
FROM trainer t       WHERE t.account_id = ua.account_id;

UPDATE user_account ua SET receptionist_id  = r.receptionist_id
FROM receptionist r  WHERE r.account_id = ua.account_id;

UPDATE user_account ua SET technician_id    = te.technician_id
FROM technician te   WHERE te.account_id = ua.account_id;

UPDATE user_account ua SET administrator_id = a.administrator_id
FROM administrator a WHERE a.account_id = ua.account_id;

DO $$
DECLARE
    v_no_role    INTEGER;
    v_many_roles INTEGER;
BEGIN
    SELECT COUNT(*) FILTER (WHERE n = 0),
           COUNT(*) FILTER (WHERE n > 1)
    INTO v_no_role, v_many_roles
    FROM (SELECT num_nonnulls(client_id, trainer_id, receptionist_id,
                              technician_id, administrator_id) AS n
          FROM user_account) x;

    IF v_no_role > 0 OR v_many_roles > 0 THEN
        RAISE EXCEPTION 'Migration halted: % accounts with no role, % accounts with multiple roles',
                        v_no_role, v_many_roles;
    END IF;
END $$;

ALTER TABLE user_account
    ADD CONSTRAINT uq_account_client        UNIQUE (client_id),
    ADD CONSTRAINT uq_account_trainer       UNIQUE (trainer_id),
    ADD CONSTRAINT uq_account_receptionist  UNIQUE (receptionist_id),
    ADD CONSTRAINT uq_account_technician    UNIQUE (technician_id),
    ADD CONSTRAINT uq_account_administrator UNIQUE (administrator_id),

    ADD CONSTRAINT fk_account_client        FOREIGN KEY (client_id)
        REFERENCES client (client_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_account_trainer       FOREIGN KEY (trainer_id)
        REFERENCES trainer (trainer_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_account_receptionist  FOREIGN KEY (receptionist_id)
        REFERENCES receptionist (receptionist_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_account_technician    FOREIGN KEY (technician_id)
        REFERENCES technician (technician_id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_account_administrator FOREIGN KEY (administrator_id)
        REFERENCES administrator (administrator_id) ON DELETE CASCADE,

    ADD CONSTRAINT chk_account_one_role     CHECK (num_nonnulls(
        client_id, trainer_id, receptionist_id,
        technician_id, administrator_id) = 1);

ALTER TABLE client
    DROP CONSTRAINT fk_client_account,
    DROP CONSTRAINT uq_client_account,
    DROP COLUMN account_id;

ALTER TABLE trainer
    DROP CONSTRAINT fk_trainer_account,
    DROP CONSTRAINT uq_trainer_account,
    DROP COLUMN account_id;

ALTER TABLE receptionist
    DROP CONSTRAINT fk_receptionist_account,
    DROP CONSTRAINT uq_receptionist_account,
    DROP COLUMN account_id;

ALTER TABLE technician
    DROP CONSTRAINT fk_technician_account,
    DROP CONSTRAINT uq_technician_account,
    DROP COLUMN account_id;

ALTER TABLE administrator
    DROP CONSTRAINT fk_administrator_account,
    DROP CONSTRAINT uq_administrator_account,
    DROP COLUMN account_id;

COMMIT;
