-- LexiQuest database (MySQL 8.0.16+ / MariaDB 10.5+, XAMPP compatible)
-- Version 2: tables, indexes, views and triggers as in the project report.
-- Safe to re-run: it drops the old objects first.

CREATE DATABASE IF NOT EXISTS lexiquest_dbms
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE lexiquest_dbms;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW  IF EXISTS v_weak_words;
DROP VIEW  IF EXISTS v_mastered_words;
DROP VIEW  IF EXISTS v_session_summary;
DROP VIEW  IF EXISTS v_user_category_progress;
DROP TABLE IF EXISTS Quiz_Answer;
DROP TABLE IF EXISTS Quiz_Session;
DROP TABLE IF EXISTS User_Word_Progress;
DROP TABLE IF EXISTS Word_Relation;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS Word;
DROP TABLE IF EXISTS Category;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------
-- TABLES
-- ---------------------------------------------------------------

CREATE TABLE Category (
    Category_ID   INT AUTO_INCREMENT PRIMARY KEY,
    Category_Name VARCHAR(50) NOT NULL,
    Description   VARCHAR(200),
    CONSTRAINT uq_category_name UNIQUE (Category_Name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Word (
    Word_ID          INT AUTO_INCREMENT PRIMARY KEY,
    Category_ID      INT NOT NULL,
    English_Word     VARCHAR(100) NOT NULL,
    Meaning_En       TEXT NOT NULL,
    Meaning_Bn       TEXT,
    Part_Of_Speech   VARCHAR(20),
    Example_Sentence TEXT,
    Difficulty       VARCHAR(10) NOT NULL DEFAULT 'Easy',
    CONSTRAINT fk_word_category FOREIGN KEY (Category_ID)
        REFERENCES Category (Category_ID) ON DELETE RESTRICT,
    CONSTRAINT uq_word_category_english UNIQUE (Category_ID, English_Word),
    CONSTRAINT chk_word_difficulty CHECK (Difficulty IN ('Easy','Medium','Hard'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Self relationship. MySQL does not allow a CHECK on a column that has a
-- cascading foreign key, so "a word cannot relate to itself" is a trigger.
CREATE TABLE Word_Relation (
    Word_ID         INT NOT NULL,
    Related_Word_ID INT NOT NULL,
    Relation_Type   VARCHAR(10) NOT NULL,
    PRIMARY KEY (Word_ID, Related_Word_ID),
    CONSTRAINT fk_wr_word FOREIGN KEY (Word_ID)
        REFERENCES Word (Word_ID) ON DELETE CASCADE,
    CONSTRAINT fk_wr_related FOREIGN KEY (Related_Word_ID)
        REFERENCES Word (Word_ID) ON DELETE CASCADE,
    CONSTRAINT chk_wr_type CHECK (Relation_Type IN ('Synonym','Antonym'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Users (
    User_ID            INT AUTO_INCREMENT PRIMARY KEY,
    Username           VARCHAR(50)  NOT NULL,
    Email              VARCHAR(100) NULL,
    Password_Hash      CHAR(64)     NOT NULL,
    Daily_Goal         INT NOT NULL DEFAULT 20,
    Streak             INT NOT NULL DEFAULT 0,
    Last_Activity_Date DATE NULL,
    CONSTRAINT uq_users_username UNIQUE (Username),
    CONSTRAINT uq_users_email UNIQUE (Email),
    CONSTRAINT chk_users_goal CHECK (Daily_Goal > 0),
    CONSTRAINT chk_users_streak CHECK (Streak >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE User_Word_Progress (
    User_ID          INT NOT NULL,
    Word_ID          INT NOT NULL,
    Correct_Count    INT NOT NULL DEFAULT 0,
    Incorrect_Count  INT NOT NULL DEFAULT 0,
    Is_Mastered      BOOLEAN NOT NULL DEFAULT 0,
    Is_Weak          BOOLEAN NOT NULL DEFAULT 0,
    Is_Favorite      BOOLEAN NOT NULL DEFAULT 0,
    Next_Review_Date DATE NULL,
    PRIMARY KEY (User_ID, Word_ID),
    CONSTRAINT fk_uwp_user FOREIGN KEY (User_ID)
        REFERENCES Users (User_ID) ON DELETE CASCADE,
    CONSTRAINT fk_uwp_word FOREIGN KEY (Word_ID)
        REFERENCES Word (Word_ID) ON DELETE CASCADE,
    CONSTRAINT chk_uwp_counts CHECK (Correct_Count >= 0 AND Incorrect_Count >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Quiz_Session (
    Session_ID      INT AUTO_INCREMENT PRIMARY KEY,
    User_ID         INT NOT NULL,
    Quiz_Mode       VARCHAR(20) NOT NULL,
    Started_At      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Completed_At    TIMESTAMP NULL DEFAULT NULL,
    Total_Questions INT NOT NULL DEFAULT 0,
    Correct_Answers INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_qs_user FOREIGN KEY (User_ID)
        REFERENCES Users (User_ID) ON DELETE CASCADE,
    CONSTRAINT chk_qs_correct CHECK (Correct_Answers >= 0 AND Correct_Answers <= Total_Questions)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE Quiz_Answer (
    Session_ID      INT NOT NULL,
    Question_No     INT NOT NULL,
    Word_ID         INT NOT NULL,
    Selected_Answer VARCHAR(200),
    Is_Correct      BOOLEAN NOT NULL,
    PRIMARY KEY (Session_ID, Question_No),
    CONSTRAINT fk_qa_session FOREIGN KEY (Session_ID)
        REFERENCES Quiz_Session (Session_ID) ON DELETE CASCADE,
    CONSTRAINT fk_qa_word FOREIGN KEY (Word_ID)
        REFERENCES Word (Word_ID) ON DELETE RESTRICT,
    CONSTRAINT chk_qa_correct CHECK (Is_Correct IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------------

CREATE INDEX idx_word_category    ON Word (Category_ID);
CREATE INDEX idx_progress_flags   ON User_Word_Progress (User_ID, Is_Weak, Is_Mastered);
CREATE INDEX idx_progress_review  ON User_Word_Progress (User_ID, Next_Review_Date);
CREATE INDEX idx_session_user     ON Quiz_Session (User_ID, Started_At);
CREATE INDEX idx_answer_word      ON Quiz_Answer (Word_ID);

-- ---------------------------------------------------------------
-- VIEWS
-- ---------------------------------------------------------------

CREATE VIEW v_weak_words AS
SELECT p.User_ID, w.Word_ID, w.English_Word, w.Meaning_En, c.Category_Name,
       p.Correct_Count, p.Incorrect_Count, p.Next_Review_Date
FROM User_Word_Progress p
JOIN Word w ON w.Word_ID = p.Word_ID
JOIN Category c ON c.Category_ID = w.Category_ID
WHERE p.Is_Weak = 1 AND p.Is_Mastered = 0;

CREATE VIEW v_mastered_words AS
SELECT p.User_ID, w.Word_ID, w.English_Word, w.Meaning_En, c.Category_Name,
       p.Correct_Count, p.Incorrect_Count
FROM User_Word_Progress p
JOIN Word w ON w.Word_ID = p.Word_ID
JOIN Category c ON c.Category_ID = w.Category_ID
WHERE p.Is_Mastered = 1;

CREATE VIEW v_session_summary AS
SELECT s.Session_ID, s.User_ID, s.Quiz_Mode, s.Started_At, s.Completed_At,
       s.Total_Questions, s.Correct_Answers,
       (s.Total_Questions - s.Correct_Answers) AS Incorrect_Answers,
       ROUND(100.0 * s.Correct_Answers / NULLIF(s.Total_Questions, 0), 1) AS Score_Percent
FROM Quiz_Session s;

CREATE VIEW v_user_category_progress AS
SELECT p.User_ID, c.Category_ID, c.Category_Name,
       COUNT(*)                AS Words_Practised,
       SUM(p.Is_Mastered)      AS Words_Mastered,
       SUM(p.Correct_Count)    AS Correct,
       SUM(p.Incorrect_Count)  AS Incorrect
FROM User_Word_Progress p
JOIN Word w ON w.Word_ID = p.Word_ID
JOIN Category c ON c.Category_ID = w.Category_ID
GROUP BY p.User_ID, c.Category_ID, c.Category_Name;

-- ---------------------------------------------------------------
-- TRIGGERS
-- MySQL cannot update a table inside its own AFTER trigger, so these are
-- BEFORE triggers that set the new values. Within one event they run in
-- creation order: the weak rule first, the mastered rule last (mastered wins).
-- ---------------------------------------------------------------

DELIMITER $$

CREATE TRIGGER trg_weak_on_insert
BEFORE INSERT ON User_Word_Progress
FOR EACH ROW
BEGIN
    IF NEW.Incorrect_Count > 0 AND NEW.Is_Mastered = 0 THEN
        SET NEW.Is_Weak = 1;
    END IF;
END$$

CREATE TRIGGER trg_mastered_on_insert
BEFORE INSERT ON User_Word_Progress
FOR EACH ROW
BEGIN
    IF NEW.Correct_Count >= 7 THEN
        SET NEW.Is_Mastered = 1;
        SET NEW.Is_Weak = 0;
    END IF;
END$$

CREATE TRIGGER trg_weak_on_update
BEFORE UPDATE ON User_Word_Progress
FOR EACH ROW
BEGIN
    IF NEW.Incorrect_Count > OLD.Incorrect_Count AND NEW.Is_Mastered = 0 THEN
        SET NEW.Is_Weak = 1;
    END IF;
END$$

CREATE TRIGGER trg_mastered_on_update
BEFORE UPDATE ON User_Word_Progress
FOR EACH ROW
BEGIN
    IF NEW.Correct_Count >= 7 THEN
        SET NEW.Is_Mastered = 1;
        SET NEW.Is_Weak = 0;
    END IF;
END$$

CREATE TRIGGER trg_wr_not_self_insert
BEFORE INSERT ON Word_Relation
FOR EACH ROW
BEGIN
    IF NEW.Word_ID = NEW.Related_Word_ID THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A word cannot be related to itself';
    END IF;
END$$

CREATE TRIGGER trg_wr_not_self_update
BEFORE UPDATE ON Word_Relation
FOR EACH ROW
BEGIN
    IF NEW.Word_ID = NEW.Related_Word_ID THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A word cannot be related to itself';
    END IF;
END$$

DELIMITER ;
