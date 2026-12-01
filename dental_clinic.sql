CREATE TABLE patient (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    birth_date DATE NOT NULL,
    address VARCHAR(200)
);

CREATE TABLE doctor (
    doctor_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    office_number VARCHAR(10) NOT NULL
);

CREATE TABLE service (
    service_id INT PRIMARY KEY,
    service_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    duration_minutes INT NOT NULL CHECK (duration_minutes > 0)
);

CREATE TABLE appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES patient(patient_id) ON DELETE RESTRICT,
    doctor_id INT NOT NULL REFERENCES doctor(doctor_id) ON DELETE RESTRICT,
    appointment_datetime TIMESTAMPTZ NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'Запланирован'
        CHECK (status IN ('Запланирован', 'Завершен', 'Отменен'))
);

CREATE TABLE payment (
    payment_id INT PRIMARY KEY,
    appointment_id INT NOT NULL REFERENCES appointment(appointment_id) ON DELETE RESTRICT,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    payment_date TIMESTAMPTZ NOT NULL,
    payment_method VARCHAR(50) NOT NULL
);

CREATE TABLE doctor_service (
    doctor_id INT NOT NULL REFERENCES doctor(doctor_id) ON DELETE CASCADE,
    service_id INT NOT NULL REFERENCES service(service_id) ON DELETE RESTRICT,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (doctor_id, service_id)
);

CREATE TABLE appointment_service (
    appointment_id INT NOT NULL REFERENCES appointment(appointment_id) ON DELETE CASCADE,
    service_id INT NOT NULL REFERENCES service(service_id) ON DELETE RESTRICT,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (appointment_id, service_id)
);

CREATE TABLE login_history (
    login_history_id SERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    attempt_time TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_success BOOLEAN NOT NULL DEFAULT FALSE,
    details TEXT
);

CREATE INDEX idx_appointment_patient_id ON appointment(patient_id);
CREATE INDEX idx_appointment_doctor_id ON appointment(doctor_id);
CREATE INDEX idx_payment_appointment_id ON payment(appointment_id);
CREATE INDEX idx_doctor_service_service_id ON doctor_service(service_id);
CREATE INDEX idx_appointment_service_service_id ON appointment_service(service_id);

COMMENT ON TABLE patient IS 'Пациенты стоматологической клиники';
COMMENT ON COLUMN patient.patient_id IS 'Уникальный идентификатор пациента';
COMMENT ON COLUMN patient.full_name IS 'Фамилия, имя и отчество пациента';
COMMENT ON COLUMN patient.phone IS 'Контактный номер телефона пациента';
COMMENT ON COLUMN patient.email IS 'Адрес электронной почты пациента';
COMMENT ON COLUMN patient.birth_date IS 'Дата рождения пациента';
COMMENT ON COLUMN patient.address IS 'Адрес проживания пациента';

COMMENT ON TABLE doctor IS 'Врачи-стоматологи клиники';
COMMENT ON COLUMN doctor.doctor_id IS 'Уникальный идентификатор врача';
COMMENT ON COLUMN doctor.full_name IS 'Фамилия, имя и отчество врача';
COMMENT ON COLUMN doctor.specialization IS 'Специализация врача';
COMMENT ON COLUMN doctor.phone IS 'Рабочий телефон врача';
COMMENT ON COLUMN doctor.office_number IS 'Номер кабинета приёма';

COMMENT ON TABLE service IS 'Прейскурант стоматологических услуг';
COMMENT ON COLUMN service.service_id IS 'Уникальный идентификатор услуги';
COMMENT ON COLUMN service.service_name IS 'Наименование стоматологической услуги';
COMMENT ON COLUMN service.description IS 'Подробное описание процедуры';
COMMENT ON COLUMN service.price IS 'Стоимость услуги в рублях';
COMMENT ON COLUMN service.duration_minutes IS 'Длительность процедуры в минутах';

COMMENT ON TABLE appointment IS 'Записи пациентов на приём к врачам';
COMMENT ON COLUMN appointment.appointment_id IS 'Уникальный идентификатор приёма';
COMMENT ON COLUMN appointment.patient_id IS 'Идентификатор записанного пациента';
COMMENT ON COLUMN appointment.doctor_id IS 'Идентификатор лечащего врача';
COMMENT ON COLUMN appointment.appointment_datetime IS 'Дата и время начала приёма с часовым поясом';
COMMENT ON COLUMN appointment.status IS 'Текущий статус визита (Запланирован, Завершен, Отменен)';

COMMENT ON TABLE payment IS 'Платежи пациентов по приёмам';
COMMENT ON COLUMN payment.payment_id IS 'Уникальный идентификатор платежа';
COMMENT ON COLUMN payment.appointment_id IS 'Идентификатор оплачиваемого приёма';
COMMENT ON COLUMN payment.amount IS 'Сумма внесённого платежа';
COMMENT ON COLUMN payment.payment_date IS 'Дата и время проведения платежа с часовым поясом';
COMMENT ON COLUMN payment.payment_method IS 'Способ оплаты (Карта, Наличные)';

COMMENT ON TABLE doctor_service IS 'Связующая таблица специализаций врачей и оказываемых услуг';
COMMENT ON COLUMN doctor_service.doctor_id IS 'Идентификатор врача';
COMMENT ON COLUMN doctor_service.service_id IS 'Идентификатор услуги';
COMMENT ON COLUMN doctor_service.quantity IS 'Базовое количество единиц услуги';

COMMENT ON TABLE appointment_service IS 'Перечень услуг, оказанных в рамках приёма';
COMMENT ON COLUMN appointment_service.appointment_id IS 'Идентификатор приёма';
COMMENT ON COLUMN appointment_service.service_id IS 'Идентификатор оказанной услуги';
COMMENT ON COLUMN appointment_service.quantity IS 'Количество оказанных услуг';

COMMENT ON TABLE login_history IS 'Журнал попыток аутентификации пользователей в БД';
COMMENT ON COLUMN login_history.login_history_id IS 'Уникальный идентификатор записи журнала';
COMMENT ON COLUMN login_history.username IS 'Имя учётной записи пользователя БД';
COMMENT ON COLUMN login_history.attempt_time IS 'Время попытки входа с часовым поясом';
COMMENT ON COLUMN login_history.is_success IS 'Признак успешности входа';
COMMENT ON COLUMN login_history.details IS 'Дополнительные сведения о попытке входа';

INSERT INTO patient (patient_id, full_name, phone, email, birth_date, address) VALUES
(1, 'Смирнов Алексей Петрович', '+79001112233', 'smirnov@mail.ru', '1990-05-14', 'г. Энгельс, ул. Тельмана, д. 15'),
(2, 'Кузнецова Мария Ивановна', '+79004445566', 'kuznetsova@yandex.ru', '1985-11-23', 'г. Энгельс, пр. Фридриха Энгельса, д. 8'),
(3, 'Попов Дмитрий Сергеевич', '+79007778899', 'popov@gmail.com', '2001-02-10', 'г. Саратов, ул. Московская, д. 42');

INSERT INTO doctor (doctor_id, full_name, specialization, phone, office_number) VALUES
(1, 'Соколов Игорь Владимирович', 'Стоматолог-терапевт', '+79171234567', '101'),
(2, 'Морозова Елена Викторовна', 'Стоматолог-хирург', '+79172345678', '102'),
(3, 'Волков Андрей Николаевич', 'Стоматолог-ортопед', '+79173456789', '205');

INSERT INTO service (service_id, service_name, description, price, duration_minutes) VALUES
(1, 'Лечение кариеса', 'Удаление пораженных тканей зуба и установка пломбы', 3500.00, 60),
(2, 'Профессиональная чистка', 'Ультразвуковая чистка зубов от камня и налета', 2500.00, 45),
(3, 'Удаление зуба', 'Простое удаление зуба под местной анестезией', 3000.00, 30),
(4, 'Установка коронки', 'Изготовление и установка металлокерамической коронки', 12000.00, 90);

INSERT INTO appointment (appointment_id, patient_id, doctor_id, appointment_datetime, status) VALUES
(1, 1, 1, '2026-10-15 10:00:00+03', 'Завершен'),
(2, 2, 2, '2026-10-16 14:30:00+03', 'Завершен'),
(3, 3, 1, '2026-10-20 09:00:00+03', 'Запланирован');

INSERT INTO payment (payment_id, appointment_id, amount, payment_date, payment_method) VALUES
(1, 1, 6000.00, '2026-10-15 11:50:00+03', 'Карта'),
(2, 2, 3000.00, '2026-10-16 15:10:00+03', 'Наличные');

INSERT INTO doctor_service (doctor_id, service_id, quantity) VALUES
(1, 1, 1),
(1, 2, 1),
(2, 3, 1),
(3, 4, 1);

INSERT INTO appointment_service (appointment_id, service_id, quantity) VALUES
(1, 1, 1),
(1, 2, 1),
(2, 3, 1),
(3, 1, 2);

INSERT INTO login_history (username, attempt_time, is_success, details) VALUES
('user_admin_ivanova', '2026-10-15 08:55:00+03', TRUE, 'Успешный вход в систему'),
('user_doctor_sokolov', '2026-10-15 09:02:00+03', TRUE, 'Успешный вход в систему'),
('user_doctor_sokolov', '2026-10-16 08:40:00+03', FALSE, 'Неверный пароль при входе');

CREATE OR REPLACE VIEW v_appointment_balance AS
SELECT
    a.appointment_id,
    p.full_name AS patient_name,
    a.appointment_datetime,
    a.status AS appointment_status,
    COALESCE(srv.total_cost, 0) AS total_cost,
    COALESCE(pay.paid_amount, 0) AS paid_amount,
    COALESCE(srv.total_cost, 0) - COALESCE(pay.paid_amount, 0) AS debt_amount,
    CASE
        WHEN COALESCE(pay.paid_amount, 0) = 0 THEN 'Не оплачен'
        WHEN COALESCE(pay.paid_amount, 0) < COALESCE(srv.total_cost, 0) THEN 'Частично оплачен'
        ELSE 'Оплачен полностью'
    END AS payment_status
FROM appointment a
JOIN patient p ON p.patient_id = a.patient_id
LEFT JOIN (
    SELECT aps.appointment_id, SUM(s.price * aps.quantity) AS total_cost
    FROM appointment_service aps
    JOIN service s ON s.service_id = aps.service_id
    GROUP BY aps.appointment_id
) srv ON srv.appointment_id = a.appointment_id
LEFT JOIN (
    SELECT appointment_id, SUM(amount) AS paid_amount
    FROM payment
    GROUP BY appointment_id
) pay ON pay.appointment_id = a.appointment_id
ORDER BY a.appointment_id;

COMMENT ON VIEW v_appointment_balance IS 'Представление для расчёта стоимости, суммы оплат и остатка долга по приёмам';

CREATE OR REPLACE PROCEDURE register_payment(
    p_payment_id INT,
    p_appointment_id INT,
    p_amount DECIMAL(10, 2),
    p_payment_method VARCHAR(50)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status        VARCHAR(50);
    v_total_cost    DECIMAL(10, 2);
    v_already_paid  DECIMAL(10, 2);
    v_remaining     DECIMAL(10, 2);
BEGIN
    SELECT status INTO v_status
    FROM appointment
    WHERE appointment_id = p_appointment_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Приём с ID % не найден в системе.', p_appointment_id;
    END IF;

    IF v_status = 'Отменен' THEN
        RAISE EXCEPTION 'Невозможно провести оплату для отменённого приёма (ID %).', p_appointment_id;
    END IF;

    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Сумма платежа должна быть больше 0 (передано: %).', p_amount;
    END IF;

    SELECT COALESCE(SUM(s.price * aps.quantity), 0)
    INTO v_total_cost
    FROM appointment_service aps
    JOIN service s ON s.service_id = aps.service_id
    WHERE aps.appointment_id = p_appointment_id;

    IF v_total_cost = 0 THEN
        RAISE EXCEPTION 'К приёму ID % не привязано ни одной услуги.', p_appointment_id;
    END IF;

    SELECT COALESCE(SUM(amount), 0)
    INTO v_already_paid
    FROM payment
    WHERE appointment_id = p_appointment_id;

    IF v_already_paid >= v_total_cost THEN
        RAISE EXCEPTION 'Приём ID % уже оплачен полностью (итоговая сумма: %).',
            p_appointment_id, v_total_cost;
    END IF;

    IF v_already_paid + p_amount > v_total_cost THEN
        RAISE EXCEPTION 'Превышена сумма к оплате. Остаток долга по приёму ID % составляет %.',
            p_appointment_id, (v_total_cost - v_already_paid);
    END IF;

    INSERT INTO payment (payment_id, appointment_id, amount, payment_date, payment_method)
    VALUES (p_payment_id, p_appointment_id, p_amount, CURRENT_TIMESTAMP, p_payment_method);

    v_remaining := v_total_cost - (v_already_paid + p_amount);

    IF v_remaining = 0 THEN
        UPDATE appointment
        SET status = 'Завершен'
        WHERE appointment_id = p_appointment_id;
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION check_doctor_schedule()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.status <> 'Отменен' THEN
        IF EXISTS (
            SELECT 1
            FROM appointment
            WHERE doctor_id = NEW.doctor_id
              AND appointment_datetime = NEW.appointment_datetime
              AND appointment_id <> NEW.appointment_id
              AND status <> 'Отменен'
        ) THEN
            RAISE EXCEPTION 'Накладка в расписании: врач с ID % уже занят на %.',
                NEW.doctor_id, NEW.appointment_datetime;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_doctor_schedule
BEFORE INSERT OR UPDATE ON appointment
FOR EACH ROW
EXECUTE FUNCTION check_doctor_schedule();

CREATE OR REPLACE FUNCTION auto_block_suspicious_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_failed_count INT;
BEGIN
    SELECT COUNT(*)
    INTO v_failed_count
    FROM login_history
    WHERE username = NEW.username
      AND is_success = FALSE
      AND attempt_time >= CURRENT_TIMESTAMP - INTERVAL '15 minutes';

    IF v_failed_count >= 3
       AND NEW.username <> 'postgres'
       AND EXISTS (
           SELECT 1
           FROM pg_catalog.pg_roles
           WHERE rolname = NEW.username
             AND NOT rolsuper
             AND rolcanlogin = TRUE
       ) THEN
        EXECUTE format('ALTER ROLE %I NOLOGIN', NEW.username);

        INSERT INTO login_history (username, is_success, details)
        VALUES (
            NEW.username,
            FALSE,
            'Учётная запись автоматически заблокирована (3+ неудачных попытки входа за 15 минут)'
        );
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_login_history
AFTER INSERT ON login_history
FOR EACH ROW
WHEN (NEW.is_success = FALSE)
EXECUTE FUNCTION auto_block_suspicious_user();

CREATE ROLE role_patient NOLOGIN;
CREATE ROLE role_doctor NOLOGIN;
CREATE ROLE role_admin NOLOGIN;
CREATE ROLE role_director NOLOGIN;

GRANT USAGE ON SCHEMA public TO role_patient, role_doctor, role_admin, role_director;

GRANT SELECT ON doctor, service, doctor_service TO role_patient;

GRANT SELECT ON patient, appointment, appointment_service TO role_doctor;
GRANT UPDATE (status) ON appointment TO role_doctor;
GRANT INSERT, UPDATE ON appointment_service TO role_doctor;

GRANT INSERT, UPDATE ON patient, appointment TO role_admin;
GRANT SELECT, INSERT ON payment TO role_admin;
GRANT UPDATE (payment_method, payment_date) ON payment TO role_admin;
GRANT INSERT, UPDATE ON doctor_service TO role_admin;
GRANT SELECT ON v_appointment_balance TO role_admin;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO role_director;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO role_admin, role_director;

GRANT role_patient TO role_doctor;
GRANT role_doctor TO role_admin;
GRANT role_admin TO role_director;

REVOKE EXECUTE ON PROCEDURE register_payment(INT, INT, DECIMAL, VARCHAR) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE register_payment(INT, INT, DECIMAL, VARCHAR) TO role_admin, role_director;

CREATE ROLE user_doctor_sokolov LOGIN PASSWORD 'DoctorPass_2026!' INHERIT;
CREATE ROLE user_admin_ivanova LOGIN PASSWORD 'AdminPass_2026!' INHERIT;
CREATE ROLE user_director_petrov LOGIN PASSWORD 'DirectorPass_2026!' INHERIT;

GRANT role_doctor TO user_doctor_sokolov;
GRANT role_admin TO user_admin_ivanova;
GRANT role_director TO user_director_petrov;