# LexiQuest: A Vocabulary Learning Application (DBMS Project)

LexiQuest helps a learner master advanced English words. Everything is stored in a relational database (SQLite);
the Python application only sends SQL to the database and draws the screens (Tkinter desktop GUI).

## How to run

Requirements: Python 3.8 or newer **with Tkinter** (included in the normal Windows and macOS installer; on Linux install
`python3-tk`). No other package is needed.

```
python main.py
```

The first run creates `lexiquest.db` from `sql/schema.sql` and `sql/seed.sql` (5 categories, 50 advanced words).
In PyCharm: open this folder, open `main.py`, press Run.

* **Register once** with your name and a PIN of your choice (4 to 8 digits). The PIN is stored only as a salted PBKDF2 hash.
* **Sign in** with the same name and PIN as many times as you like.
* To reset all data, close the app and delete `lexiquest.db`.

Tests: `python -m unittest discover -s tests -v` (database layer, 42 tests) and `python tests/gui_smoke.py`
(walks through every screen of the application without opening a window).

## Folder structure

```
main.py                  starts the application
sql/schema.sql           7 tables, 5 indexes, 4 views, 4 triggers  (identical to the diagrams)
sql/seed.sql             5 categories, 50 advanced words, 12 synonym/antonym links
sql/queries.sql          11 demo queries, trigger demo, integrity demo (also usable in the SQL Lab page)
lexiquest/database.py    all SQL used by the application
lexiquest/gui.py         Tkinter screens (no SQL inside)
assets/                  ER diagram and schema diagram (PNG, SVG), fonts
tests/                   automatic tests
docs/                    ER diagram, schema diagram and logical schema (PDF)
```

## Database design

| Type | Tables |
|---|---|
| Independent entities | Category, Word, Users, Quiz_Session |
| Link entities | User_Word_Progress (Users and Word), Quiz_Answer (Quiz_Session and Word), Word_Relation (Word and Word) |

All relationships are one-to-many; the many-to-many links are resolved with link entities. The **Database** page of the
application shows the ER diagram, the schema diagram, every table with its keys, the views, the triggers and a read-only SQL Lab.

## Features and where they are stored

| Feature | Data |
|---|---|
| Register with name and PIN, unlimited sign-ins | Users |
| Study flashcards, meaning, Bangla meaning, example | Category, Word |
| Add, edit, delete unlimited words and categories, CSV import and export | Category, Word, Word_Relation |
| Quiz: word to meaning, meaning to word, listening; timed option | Quiz_Session, Quiz_Answer |
| Wrong word returns once with a new question | handled by the application |
| Weak words (set by a trigger) and mastered words (7 correct, set by a trigger) | User_Word_Progress, views |
| Spaced review of due words | User_Word_Progress.Next_Review_Date |
| Daily goal and streak | Users |
| XP, level, achievements, activity map | calculated from the tables above |

CSV columns: `category, word, meaning_en, meaning_bn, part_of_speech, example, difficulty` (first three required).

## DBMS concepts used

Primary and composite keys, foreign keys (CASCADE / RESTRICT), UNIQUE, NOT NULL, DEFAULT, CHECK, indexes, views, triggers,
transactions (`record_answer`), UPSERT, joins, GROUP BY / HAVING, subqueries, recursive query, 3NF (stored flags Is_Mastered
and Is_Weak are the one documented exception, kept up to date by triggers).

## Security notes

PINs are never stored in plain text. The SQL Lab accepts only SELECT (enforced by SQLite's authorizer), hides the PIN hashes
and stops long-running queries.

## Fonts

Lora and Poppins (SIL Open Font License) are bundled in `assets/fonts`. On Windows the program loads them automatically;
on other systems it uses Georgia and a clean system font.
