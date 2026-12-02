CREATE TABLE contact_submissions (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  mobile     VARCHAR(15)  NOT NULL,
  email      VARCHAR(254) NULL,
  message    TEXT         NOT NULL,
  created_at DATETIME(6)  NOT NULL
);
