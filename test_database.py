import sqlite3
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from lexiquest.database import Database


class Base(unittest.TestCase):
    def setUp(self):
        self.db = Database(":memory:")
        self.user = self.db.register("Rafi Ahmed", "4821")["User_ID"]

    def tearDown(self):
        self.db.close()

    def wid(self, word):
        return self.db.con.execute("SELECT Word_ID FROM Word WHERE English_Word = ?", (word,)).fetchone()[0]

    def answer(self, word, correct, session=None, no=None):
        session = session or self.db.start_session(self.user)
        no = no or (self.db.con.execute("SELECT COUNT(*) FROM Quiz_Answer WHERE Session_ID = ?", (session,)).fetchone()[0] + 1)
        self.db.record_answer(session, self.user, no, self.wid(word), "x", correct)
        return session


class TestSeed(Base):
    def test_counts(self):
        one = lambda s: self.db.con.execute(s).fetchone()[0]
        self.assertEqual(one("SELECT COUNT(*) FROM Word"), 50)
        self.assertEqual(one("SELECT COUNT(*) FROM Category"), 5)
        self.assertEqual(one("SELECT COUNT(*) FROM Word_Relation"), 12)
        self.assertEqual(one("SELECT COUNT(*) FROM Word WHERE Meaning_Bn IS NULL OR Example_Sentence IS NULL"), 0)

    def test_seven_tables(self):
        self.assertEqual(len(self.db.schema_info()["tables"]), 7)


class TestAuth(Base):
    def test_register_login_many_times(self):
        for _ in range(3):
            self.assertEqual(self.db.login("rafi ahmed", "4821")["Username"], "Rafi Ahmed")

    def test_wrong_pin(self):
        self.assertIsNone(self.db.login("Rafi Ahmed", "1111"))
        self.assertIsNone(self.db.login("Nobody", "4821"))

    def test_validation(self):
        for name, pin in (("R", "1234"), ("Sara", "12"), ("Sara", "abcd"), ("Sara", "123456789")):
            with self.assertRaises(ValueError):
                self.db.register(name, pin)

    def test_duplicate_name_any_case(self):
        with self.assertRaises(ValueError):
            self.db.register("RAFI AHMED", "9999")

    def test_pin_is_hashed(self):
        h = self.db.con.execute("SELECT Password_Hash FROM Users").fetchone()[0]
        self.assertEqual(len(h), 64)
        self.assertNotIn("4821", h)

    def test_names(self):
        self.db.register("Anika", "1234")
        self.assertEqual(self.db.names(), ["Anika", "Rafi Ahmed"])

    def test_get_user_hides_hash(self):
        self.assertNotIn("Password_Hash", self.db.get_user(self.user))


class TestWords(Base):
    def test_add_unlimited_and_listed(self):
        cat = self.db.categories()[0]["Category_ID"]
        for i in range(30):
            self.db.add_word(cat, f"Testword{i}", "meaning")
        self.assertEqual(len(self.db.words(self.user)), 80)

    def test_duplicate_rejected(self):
        with self.assertRaises(ValueError):
            self.db.add_word(5, "Ephemeral", "dup")

    def test_bad_category_and_difficulty(self):
        with self.assertRaises(ValueError):
            self.db.add_word(99, "Zeal", "x")
        with self.assertRaises(ValueError):
            self.db.add_word(1, "Zeal", "x", difficulty="Impossible")

    def test_relation_on_add(self):
        wid = self.db.add_word(5, "Fleeting", "Lasting a very short time", related_word="ephemeral")
        rel = [w for w in self.db.words(self.user) if w["Word_ID"] == wid][0]["Related"]
        self.assertEqual(rel, [{"word": "Ephemeral", "type": "Synonym"}])
        with self.assertRaises(ValueError):
            self.db.add_word(5, "Other", "x", related_word="NoSuchWord")
        self.assertIsNone(self.db.con.execute("SELECT 1 FROM Word WHERE English_Word='Other'").fetchone())

    def test_update_delete(self):
        wid = self.db.add_word(1, "Zealous", "Full of energy")
        self.db.update_word(wid, 1, "Zealous", "Very eager")
        self.assertEqual(self.db.get_word(wid)["Meaning_En"], "Very eager")
        self.db.delete_word(wid)
        self.assertIsNone(self.db.get_word(wid))

    def test_delete_word_with_history_blocked(self):
        self.answer("Ephemeral", True)
        with self.assertRaises(ValueError):
            self.db.delete_word(self.wid("Ephemeral"))

    def test_category_delete_restricted(self):
        with self.assertRaises(ValueError):
            self.db.delete_category(1)
        cid = self.db.add_category("Empty")
        self.db.delete_category(cid)

    def test_favorite_toggle(self):
        w = self.wid("Lucid")
        self.assertTrue(self.db.toggle_favorite(self.user, w))
        self.assertFalse(self.db.toggle_favorite(self.user, w))

    def test_csv_roundtrip(self):
        added, skipped = self.db.import_words_csv_text(
            "category,word,meaning_en,difficulty\nNew Cat,Zephyr,A gentle breeze,hard\n,NoCat,x,\nNew Cat,Zephyr,dup,\n")
        self.assertEqual((added, skipped), (1, 2))
        self.assertIn("Zephyr", self.db.export_words_csv())

    def test_search(self):
        self.assertTrue(any(w["English_Word"] == "Ephemeral" for w in self.db.words(self.user, search="ephem")))


class TestQuiz(Base):
    def test_questions_shape(self):
        qs = self.db.build_questions(self.user, count=10)
        self.assertEqual(len(qs), 10)
        for q in qs:
            self.assertEqual(len(q["options"]), 4)
            self.assertIn(q["answer"], q["options"])
            self.assertEqual(len(set(q["options"])), 4)

    def test_synonym_never_distractor(self):
        w, syn = self.wid("Ephemeral"), "Transient"
        syn_meaning = self.db.con.execute("SELECT Meaning_En FROM Word WHERE English_Word=?", (syn,)).fetchone()[0]
        for _ in range(60):
            self.assertNotIn(syn_meaning, self.db.question_for(w)["options"])

    def test_m2w_and_listen(self):
        q = self.db.question_for(self.wid("Lucid"), "m2w")
        self.assertEqual(q["answer"], "Lucid")
        q = self.db.question_for(self.wid("Lucid"), "listen")
        self.assertEqual(q["prompt"], "")
        self.assertEqual(q["speak"], "Lucid")

    def test_wrong_makes_weak_right_masters(self):
        s = self.answer("Lucid", False)
        self.assertEqual(len(self.db.weak_words(self.user)), 1)
        for _ in range(7):
            self.answer("Lucid", True)
        self.assertEqual(self.db.weak_words(self.user), [])
        self.assertEqual(len(self.db.mastered_words(self.user)), 1)
        self.assertEqual(self.db.build_questions(self.user, count=50, mode="weak"), [])

    def test_answer_question_server_side(self):
        s = self.db.start_session(self.user)
        q = self.db.question_for(self.wid("Lucid"))
        bad = [o for o in q["options"] if o != q["answer"]][0]
        r = self.db.answer_question(self.user, s, 1, q["word_id"], bad)
        self.assertFalse(r["correct"])
        r = self.db.answer_question(self.user, s, 2, q["word_id"], q["answer"])
        self.assertTrue(r["correct"])
        with self.assertRaises(ValueError):
            self.db.answer_question(self.user, s, 2, q["word_id"], q["answer"])   # same question twice
        other = self.db.register("Other", "5555")["User_ID"]
        with self.assertRaises(ValueError):
            self.db.answer_question(other, s, 3, q["word_id"], q["answer"])      # someone else's session

    def test_newly_mastered_flag(self):
        s = self.db.start_session(self.user)
        w = self.wid("Lucid")
        ans = self.db.get_word(w)["Meaning_En"]
        flags = [self.db.answer_question(self.user, s, i, w, ans)["newly_mastered"] for i in range(1, 8)]
        self.assertEqual(flags, [False] * 6 + [True])

    def test_finish_and_streak(self):
        s = self.answer("Lucid", True)
        self.answer("Verbose", False, session=s)
        res = self.db.finish_session(s, self.user)
        self.assertEqual((res["summary"]["Total_Questions"], res["summary"]["Correct_Answers"]), (2, 1))
        self.assertEqual(self.db.get_user(self.user)["Streak"], 1)
        s2 = self.db.start_session(self.user)
        self.db.finish_session(s2, self.user)
        self.assertEqual(self.db.get_user(self.user)["Streak"], 1)    # same day does not add

    def test_due_mode(self):
        self.assertEqual(self.db.build_questions(self.user, mode="due"), [])
        self.answer("Lucid", False)
        self.assertEqual(len(self.db.build_questions(self.user, mode="due")), 1)

    def test_session_label_fits(self):
        s = self.db.start_session(self.user, "Mixed · Listen · extra long label")
        self.assertLessEqual(len(self.db.con.execute("SELECT Quiz_Mode FROM Quiz_Session WHERE Session_ID=?", (s,)).fetchone()[0]), 20)


class TestReports(Base):
    def test_summary_and_levels(self):
        s = self.db.summary(self.user)
        self.assertEqual((s["total_words"], s["xp"], s["level"], s["accuracy"]), (50, 0, 1, 0.0))
        self.answer("Lucid", True)
        self.answer("Verbose", False)
        s = self.db.summary(self.user)
        self.assertEqual((s["correct"], s["incorrect"], s["accuracy"], s["xp"]), (1, 1, 50.0, 10))

    def test_activity_length_and_today(self):
        self.answer("Lucid", True)
        a = self.db.activity(self.user, 84)
        self.assertEqual(len(a), 84)
        self.assertEqual(a[-1]["count"], 1)

    def test_achievements_unlock(self):
        ids = {a["id"]: a["unlocked"] for a in self.db.achievements(self.user)}
        self.assertFalse(any(ids.values()))
        s = self.answer("Lucid", True)
        self.db.finish_session(s, self.user)
        ids = {a["id"]: a["unlocked"] for a in self.db.achievements(self.user)}
        self.assertTrue(ids["first_quiz"])

    def test_word_of_day_and_category_progress(self):
        self.assertIn("English_Word", self.db.word_of_day(self.user))
        self.assertEqual(len(self.db.category_progress(self.user)), 5)

    def test_per_user_isolation(self):
        other = self.db.register("Other", "5555")["User_ID"]
        self.answer("Lucid", False)
        self.assertEqual(self.db.weak_words(other), [])


class TestSqlLab(Base):
    def test_select_ok(self):
        r = self.db.run_readonly("SELECT COUNT(*) AS n FROM Word;")
        self.assertEqual(r["rows"], [[50]])

    def test_writes_refused(self):
        for sql in ("DELETE FROM Word", "UPDATE Word SET Meaning_En='x'", "DROP TABLE Word",
                    "INSERT INTO Category (Category_Name) VALUES ('x')", "PRAGMA foreign_keys = OFF",
                    "SELECT 1; DELETE FROM Word"):
            with self.assertRaises(ValueError, msg=sql):
                self.db.run_readonly(sql)
        self.assertEqual(self.db.con.execute("SELECT COUNT(*) FROM Word").fetchone()[0], 50)

    def test_hash_hidden(self):
        r = self.db.run_readonly("SELECT Username, Password_Hash FROM Users")
        self.assertIsNone(r["rows"][0][1])

    def test_runaway_stopped(self):
        with self.assertRaises(ValueError):
            self.db.run_readonly("WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x+1 FROM c) SELECT COUNT(*) FROM c")

    def test_connection_usable_afterwards(self):
        with self.assertRaises(ValueError):
            self.db.run_readonly("DELETE FROM Word")
        self.answer("Lucid", True)                       # writes work again

    def test_examples_all_run(self):
        self.answer("Lucid", False)
        examples = self.db.sql_examples(self.user)
        self.assertEqual(len(examples), 11)
        for e in examples:
            self.db.run_readonly(e["sql"])

    def test_limit(self):
        r = self.db.run_readonly("SELECT * FROM Word", limit=10)
        self.assertEqual((len(r["rows"]), r["truncated"]), (10, True))


class TestIntegrity(Base):
    def test_foreign_keys_on(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.con.execute("INSERT INTO Word (Category_ID, English_Word, Meaning_En) VALUES (99,'T','t')")

    def test_trigger_demo(self):
        w = self.wid("Lucid")
        self.db.con.execute("INSERT INTO User_Word_Progress (User_ID, Word_ID, Correct_Count, Incorrect_Count) VALUES (?,?,0,1)", (self.user, w))
        self.assertEqual(self.db.con.execute("SELECT Is_Weak FROM User_Word_Progress").fetchone()[0], 1)
        self.db.con.execute("UPDATE User_Word_Progress SET Correct_Count = 7")
        self.assertEqual(tuple(self.db.con.execute("SELECT Is_Weak, Is_Mastered FROM User_Word_Progress").fetchone()), (0, 1))


if __name__ == "__main__":
    unittest.main()
