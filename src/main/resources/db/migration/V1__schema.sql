-- Value Odisha schema (portable MySQL 8 / H2 MySQL-mode SQL).

CREATE TABLE users (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  username         VARCHAR(60)  NOT NULL,
  display_name     VARCHAR(100) NOT NULL,
  password_hash    VARCHAR(100) NOT NULL,
  role             VARCHAR(20)  NOT NULL,
  enabled          BOOLEAN      NOT NULL DEFAULT TRUE,
  failed_attempts  INT          NOT NULL DEFAULT 0,
  locked_until     DATETIME(6)  NULL,
  token_version    INT          NOT NULL DEFAULT 0,
  last_login_at    DATETIME(6)  NULL,
  created_at       DATETIME(6)  NOT NULL,
  CONSTRAINT uk_users_username UNIQUE (username)
);

CREATE TABLE refresh_tokens (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id     BIGINT       NOT NULL,
  token_hash  VARCHAR(64)  NOT NULL,
  family_id   VARCHAR(36)  NOT NULL,
  expires_at  DATETIME(6)  NOT NULL,
  revoked     BOOLEAN      NOT NULL DEFAULT FALSE,
  created_at  DATETIME(6)  NOT NULL,
  user_agent  VARCHAR(255) NULL,
  ip          VARCHAR(45)  NULL,
  CONSTRAINT uk_refresh_hash UNIQUE (token_hash),
  CONSTRAINT fk_refresh_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);
CREATE INDEX idx_refresh_family ON refresh_tokens (family_id);

CREATE TABLE builders (
  id     BIGINT AUTO_INCREMENT PRIMARY KEY,
  name   VARCHAR(120) NOT NULL,
  phone  VARCHAR(20)  NULL,
  email  VARCHAR(120) NULL,
  notes  VARCHAR(500) NULL
);

CREATE TABLE locations (
  id        BIGINT AUTO_INCREMENT PRIMARY KEY,
  state     VARCHAR(80)  NOT NULL,
  district  VARCHAR(80)  NOT NULL,
  city      VARCHAR(80)  NOT NULL,
  locality  VARCHAR(120) NULL
);

CREATE TABLE media_assets (
  id            VARCHAR(36)  PRIMARY KEY,
  kind          VARCHAR(20)  NOT NULL,
  file_name     VARCHAR(255) NOT NULL,
  content_type  VARCHAR(100) NOT NULL,
  size_bytes    BIGINT       NOT NULL,
  property_id   BIGINT       NULL,
  uploaded_at   DATETIME(6)  NOT NULL,
  uploaded_by   VARCHAR(60)  NULL
);
CREATE INDEX idx_media_property ON media_assets (property_id);

CREATE TABLE properties (
  id                   BIGINT AUTO_INCREMENT PRIMARY KEY,
  code                 VARCHAR(36)   NOT NULL,
  title                VARCHAR(150)  NOT NULL,
  category             VARCHAR(20)   NOT NULL,
  subtype              VARCHAR(30)   NULL,
  description          TEXT          NULL,
  featured             BOOLEAN       NOT NULL DEFAULT FALSE,
  documentation_status VARCHAR(20)   NOT NULL DEFAULT 'NOT_VERIFIED',
  documentation_notes  VARCHAR(1000) NULL,
  builder_id           BIGINT        NULL,
  price                DECIMAL(15,2) NULL,
  area                 DECIMAL(14,2) NULL,
  area_unit            VARCHAR(12)   NULL,
  negotiable           BOOLEAN       NOT NULL DEFAULT FALSE,
  state                VARCHAR(80)   NULL,
  district             VARCHAR(80)   NULL,
  city                 VARCHAR(80)   NULL,
  locality             VARCHAR(120)  NULL,
  address              VARCHAR(300)  NULL,
  landmark             VARCHAR(200)  NULL,
  map_url              VARCHAR(500)  NULL,
  amenities            TEXT          NULL,
  details              TEXT          NULL,
  brochure_id          VARCHAR(36)   NULL,
  floor_plan_id        VARCHAR(36)   NULL,
  publish_status       VARCHAR(12)   NOT NULL DEFAULT 'DRAFT',
  published_at         DATETIME(6)   NULL,
  created_at           DATETIME(6)   NOT NULL,
  updated_at           DATETIME(6)   NOT NULL,
  created_by           VARCHAR(60)   NULL,
  version              BIGINT        NOT NULL DEFAULT 0,
  CONSTRAINT uk_properties_code UNIQUE (code),
  CONSTRAINT fk_properties_builder FOREIGN KEY (builder_id) REFERENCES builders (id) ON DELETE SET NULL
);
CREATE INDEX idx_properties_status_category ON properties (publish_status, category);
CREATE INDEX idx_properties_location ON properties (district, city);

CREATE TABLE property_images (
  property_id BIGINT      NOT NULL,
  media_id    VARCHAR(36) NOT NULL,
  cover       BOOLEAN     NOT NULL DEFAULT FALSE,
  sort_order  INT         NOT NULL DEFAULT 0,
  PRIMARY KEY (property_id, media_id),
  CONSTRAINT fk_images_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE CASCADE
);

CREATE TABLE customers (
  id                   BIGINT AUTO_INCREMENT PRIMARY KEY,
  name                 VARCHAR(100) NOT NULL,
  mobile               VARCHAR(15)  NOT NULL,
  whatsapp_number      VARCHAR(15)  NULL,
  lead_source          VARCHAR(20)  NOT NULL,
  priority             VARCHAR(10)  NOT NULL,
  status               VARCHAR(30)  NOT NULL,
  assigned_to          BIGINT       NULL,
  whatsapp_consent     VARCHAR(15)  NOT NULL DEFAULT 'NOT_PROVIDED',
  whatsapp_consent_at  DATETIME(6)  NULL,
  notes                TEXT         NULL,
  created_at           DATETIME(6)  NOT NULL,
  updated_at           DATETIME(6)  NOT NULL,
  CONSTRAINT uk_customers_mobile UNIQUE (mobile),
  CONSTRAINT fk_customers_user FOREIGN KEY (assigned_to) REFERENCES users (id) ON DELETE SET NULL
);
CREATE INDEX idx_customers_status ON customers (status);

CREATE TABLE customer_requirements (
  id           BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id  BIGINT        NOT NULL,
  category     VARCHAR(20)   NOT NULL,
  budget_min   DECIMAL(15,2) NULL,
  budget_max   DECIMAL(15,2) NULL,
  districts    TEXT          NULL,
  cities       TEXT          NULL,
  localities   TEXT          NULL,
  area_min     DECIMAL(14,2) NULL,
  area_max     DECIMAL(14,2) NULL,
  area_unit    VARCHAR(12)   NULL,
  bhk          INT           NULL,
  purpose      VARCHAR(20)   NOT NULL,
  notes        TEXT          NULL,
  active       BOOLEAN       NOT NULL DEFAULT TRUE,
  created_at   DATETIME(6)   NOT NULL,
  CONSTRAINT fk_req_customer FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE
);
CREATE INDEX idx_req_category ON customer_requirements (category, active);

CREATE TABLE enquiries (
  id                 BIGINT AUTO_INCREMENT PRIMARY KEY,
  name               VARCHAR(100) NOT NULL,
  mobile             VARCHAR(15)  NOT NULL,
  property_id        BIGINT       NULL,
  preferred_category VARCHAR(20)  NULL,
  requirements       TEXT         NULL,
  whatsapp_consent   BOOLEAN      NOT NULL DEFAULT FALSE,
  status             VARCHAR(20)  NOT NULL DEFAULT 'NEW',
  customer_id        BIGINT       NULL,
  created_at         DATETIME(6)  NOT NULL,
  CONSTRAINT fk_enq_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE SET NULL,
  CONSTRAINT fk_enq_customer FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE SET NULL
);

CREATE TABLE site_visits (
  id                BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id       BIGINT       NOT NULL,
  property_id       BIGINT       NOT NULL,
  scheduled_at      DATETIME(6)  NOT NULL,
  meeting_location  VARCHAR(300) NOT NULL,
  assigned_to       BIGINT       NULL,
  reminder_minutes  INT          NULL,
  notes             TEXT         NULL,
  status            VARCHAR(20)  NOT NULL,
  feedback          TEXT         NULL,
  next_action       VARCHAR(300) NULL,
  created_at        DATETIME(6)  NOT NULL,
  CONSTRAINT fk_visit_customer FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE,
  CONSTRAINT fk_visit_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE CASCADE,
  CONSTRAINT fk_visit_user FOREIGN KEY (assigned_to) REFERENCES users (id) ON DELETE SET NULL
);
CREATE INDEX idx_visit_scheduled ON site_visits (scheduled_at);

CREATE TABLE follow_ups (
  id                    BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id           BIGINT       NOT NULL,
  type                  VARCHAR(20)  NOT NULL,
  outcome               VARCHAR(30)  NOT NULL,
  next_follow_up_date   DATE         NULL,
  notes                 TEXT         NULL,
  created_by            VARCHAR(60)  NULL,
  created_at            DATETIME(6)  NOT NULL,
  CONSTRAINT fk_followup_customer FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE
);
CREATE INDEX idx_followup_next ON follow_ups (next_follow_up_date);

CREATE TABLE notifications (
  id             BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id    BIGINT       NOT NULL,
  property_id    BIGINT       NOT NULL,
  kind           VARCHAR(20)  NOT NULL,
  status         VARCHAR(20)  NOT NULL,
  match_score    INT          NULL,
  error_code     VARCHAR(50)  NULL,
  error_message  VARCHAR(500) NULL,
  wa_message_id  VARCHAR(120) NULL,
  created_at     DATETIME(6)  NOT NULL,
  sent_at        DATETIME(6)  NULL,
  delivered_at   DATETIME(6)  NULL,
  read_at        DATETIME(6)  NULL,
  -- One notification per customer, property and kind: prevents duplicate sends.
  CONSTRAINT uk_notification_event UNIQUE (customer_id, property_id, kind),
  CONSTRAINT fk_notif_customer FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE,
  CONSTRAINT fk_notif_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE CASCADE
);

CREATE TABLE app_settings (
  setting_key    VARCHAR(60)  PRIMARY KEY,
  setting_value  VARCHAR(500) NULL
);

INSERT INTO app_settings (setting_key, setting_value) VALUES ('notification_mode', 'MANUAL');
INSERT INTO app_settings (setting_key, setting_value) VALUES ('min_match_score', '60');
