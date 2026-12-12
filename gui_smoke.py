"""Smoke test for lexiquest/gui.py WITHOUT a display: Tkinter is replaced by a recording stub, the database is real.
Run:  python tests/gui_smoke.py
It walks through register, login, every page, a full quiz, adding/editing/deleting words and the SQL Lab."""
import sys, types, tempfile, os, csv
from pathlib import Path

class TclError(Exception): pass
class W:
    _n = 0
    def __init__(self, master=None, *a, **k):
        self._kw = dict(k); self._children = []; self._master = master if isinstance(master, W) else None
        self._bind = {}; self._text = ""; self._cur = -1; self._sel = (); self._items = {}; self._order = []
        if self._master is not None: self._master._children.append(self)
    def __getitem__(self, key): return self._kw.get(key, "#ffffff")
    def __setitem__(self, key, value): self._kw[key] = value
    def cget(self, key): return self._kw.get(key, "#ffffff")
    def configure(self, *a, **k): self._kw.update(k)
    config = configure
    def winfo_children(self): return list(self._children)
    def winfo_width(self): return 900
    def winfo_height(self): return 700
    def winfo_reqheight(self): return 300
    def winfo_exists(self): return 1
    def destroy(self):
        for c in list(self._children): c.destroy()
        if self._master is not None and self in self._master._children: self._master._children.remove(self)
    def bind(self, seq, fn, add=None): self._bind[seq] = fn
    def after(self, ms, fn=None): return 1
    def after_cancel(self, i): pass
    def _id(self): W._n += 1; return W._n
    # canvas
    def create_rectangle(self, *a, **k): return self._id()
    create_oval = create_arc = create_text = create_polygon = create_line = create_window = create_image = create_rectangle
    def bbox(self, *a): return (0, 0, 10, 10)
    # entry / text / combobox / listbox / tree
    def insert(self, *a, **k):
        if self.__class__.__name__ == "Tree":
            iid = k.get("iid") or "i%d" % len(self._items); self._items[iid] = (k.get("values", ()), k.get("tags", ())); self._order.append(iid)
        elif self.__class__.__name__ in ("Entry", "Text"):
            self._text += a[1]
        else:
            self._order.append(a[-1])
    def get(self, *a): return self._text if self.__class__.__name__ in ("Entry", "Text") else (self._kw.get("values") or [""])[max(self._cur, 0)]
    def delete(self, *a):
        if self.__class__.__name__ == "Tree": self._items.clear(); self._order.clear()
        elif self.__class__.__name__ in ("Entry", "Text"): self._text = ""
    def get_children(self, *a): return tuple(self._order)
    def selection(self): return self._sel
    def selection_set(self, *i): self._sel = tuple(str(x) for x in i)
    def current(self, i=None):
        if i is None: return self._cur
        self._cur = i
    def set(self, v):
        vals = list(self._kw.get("values") or [])
        if v in vals: self._cur = vals.index(v)
    def curselection(self): return self._sel
    def heading(self, *a, **k): pass
    def column(self, *a, **k): pass
    def tag_configure(self, *a, **k): pass
    def __getattr__(self, name):
        if name.startswith("__"): raise AttributeError(name)
        return lambda *a, **k: None
class Entry(W):
    def __init__(self, master=None, *a, **k):
        super().__init__(master, *a, **k)
class Text(W): pass
class Tree(W): pass
class Listbox(W):
    def selection_set(self, i): self._sel = (i,)
    def curselection(self): return self._sel
class Tk(W):
    def mainloop(self): pass
class Var:
    def __init__(self, master=None, value=""): self.v = value
    def get(self): return self.v
    def set(self, v): self.v = v
    def trace_add(self, *a): pass
class Font:
    def __init__(self, **k): pass
    def measure(self, t): return 8 * len(t)
class PhotoImage:
    def __init__(self, file=None, **k): self.f = file
    def height(self): return 500
class Combobox(W):
    def __init__(self, master=None, *a, **k):
        super().__init__(master, *a, **k); self._cur = -1
logs = []
tk = types.ModuleType("tkinter")
for n, c in dict(Tk=Tk, Toplevel=W, Frame=W, Label=W, Canvas=W, Checkbutton=W, Entry=Entry, Text=Text, Listbox=Listbox,
                 StringVar=Var, BooleanVar=Var, PhotoImage=PhotoImage, TclError=TclError).items(): setattr(tk, n, c)
ttk = types.ModuleType("tkinter.ttk"); ttk.Combobox, ttk.Treeview, ttk.Scrollbar, ttk.Notebook = Combobox, Tree, W, W
ttk.Style = type("Style", (), {"__init__": lambda s, *a, **k: None, "configure": lambda s, *a, **k: None, "map": lambda s, *a, **k: None, "theme_use": lambda s, *a, **k: None})
tf = types.ModuleType("tkinter.font"); tf.Font = Font; tf.families = lambda: ["Georgia", "Helvetica", "Segoe UI"]
mb = types.ModuleType("tkinter.messagebox")
for n in ("showinfo", "showerror"): setattr(mb, n, lambda *a, n=n, **k: logs.append((n, a[:2])))
mb.askyesno = lambda *a, **k: True
sd = types.ModuleType("tkinter.simpledialog"); sd.askinteger = lambda *a, **k: 30; sd.askstring = lambda *a, **k: "Colours"
fd = types.ModuleType("tkinter.filedialog"); fd.askopenfilename = lambda **k: CSV_PATH; fd.asksaveasfilename = lambda **k: OUT_PATH
tk.ttk, tk.messagebox, tk.simpledialog, tk.filedialog, tk.font = ttk, mb, sd, fd, tf
sys.modules.update({"tkinter": tk, "tkinter.ttk": ttk, "tkinter.font": tf, "tkinter.messagebox": mb, "tkinter.simpledialog": sd, "tkinter.filedialog": fd})

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from lexiquest.database import Database
import lexiquest.gui as g

tmp = tempfile.mkdtemp(); CSV_PATH = os.path.join(tmp, "w.csv"); OUT_PATH = os.path.join(tmp, "out.csv")
g.THEME_FILE = Path(tmp) / "theme"
with open(CSV_PATH, "w", newline="", encoding="utf-8") as fh:
    w = csv.writer(fh); w.writerow(["category", "word", "meaning_en"]); w.writerow(["Rhetoric", "Quixotic", "Extremely idealistic and impractical"])

db = Database(":memory:"); app = g.App(db)
auth = app.winfo_children()[0]; assert isinstance(auth, g.Auth) and auth.mode == "register"       # nobody registered yet

def fill(entry_, text): entry_._text = text
# --- register: PINs differ, then correct
fill(auth.name, "Rafi Ahmed"); fill(auth.pin, "4821"); fill(auth.pin2, "1111"); auth.submit()
assert auth.err["text"] == "The two PINs do not match."
fill(auth.pin2, "4821"); auth.submit()
assert app.user["Username"] == "Rafi Ahmed"
# --- sign out, wrong PIN, right PIN (three times)
for attempt in range(3):
    app.show_auth(); auth = app.winfo_children()[0]; assert auth.mode == "login"
    fill(auth.name, "rafi ahmed"); fill(auth.pin, "0000"); auth.submit(); assert auth.err["text"] == "Name or PIN is not correct." and app.user is None
    fill(auth.pin, "4821"); auth.submit(); assert app.user["Username"] == "Rafi Ahmed"
app.show_auth(); auth = app.winfo_children()[0]; auth.switch("register"); auth.paint(); auth.tick(); auth.switch("login")
fill(auth.name, "Rafi Ahmed"); fill(auth.pin, "4821"); auth.submit()
for theme in g.THEMES: app.set_theme(theme)                                  # re-draws the whole shell
app.set_theme("blend")

# --- every page opens
for name, _cls, _sym in g.App.PAGES: app.go(name)

# --- study
app.go("Study"); st = app.page; assert len(st.items) == 50
st.cat_box.current(2); st.reload(); assert len(st.items) == 10
st.flip(); st.step(1); st.favourite(st.items[st.idx]); assert db.summary(app.user["User_ID"])["favorites"] == 1
st.switch(); st.draw(); st.switch()

# --- full quiz with one wrong answer, listening mode too
app.go("Quiz"); qz = app.page
qz.count_c.current(0); qz.start(); assert qz.total0 == 5
first = True
while True:
    q = qz.q; right = q["options"].index(db.get_word(q["word_id"])["Meaning_En"])
    qz.on_key(types.SimpleNamespace(char=str((right + 1) % 4 + 1 if first else right + 1), keysym="x")); first = False
    if not qz.queue: break
    qz.next_question()
assert qz.answered == 6, qz.answered                                         # 5 questions + 1 retry of the wrong one
qz.next_question()                                                           # queue empty -> result page
row = dict(db.con.execute("SELECT * FROM Quiz_Session WHERE Session_ID = ?", (qz.sid,)).fetchone())
assert (row["Total_Questions"], row["Correct_Answers"]) == (6, 5), row
assert app.user["Streak"] == 1
qz.setup(); qz.dir_c.current(2); qz.timed.v = True; qz.start(); qz.tick(); qz.finish()      # leave at once: empty session is discarded
assert db.con.execute("SELECT COUNT(*) FROM Quiz_Session").fetchone()[0] == 1
app.go("Quiz", mode="weak"); qz = app.page; assert qz.mode_c.current() == 1

# --- weak words, dashboard goal, progress, database page
app.go("Weak Words"); assert len(app.page.winfo_children()) >= 1
app.go("Dashboard"); app.page.change_goal(); assert app.user["Daily_Goal"] == 30
app.go("Progress")
app.go("Database"); dbp = app.page
dbp.pick.current(2); dbp.load_example(); dbp.run(); assert "row(s)" in dbp.status["text"], dbp.status["text"]
dbp.sql._text = "DELETE FROM Word"; dbp.run(); assert "Only SELECT" in dbp.status["text"]
assert db.con.execute("SELECT COUNT(*) FROM Word").fetchone()[0] == 50

# --- words page: add (with relation), duplicate, edit, delete, category, CSV
app.go("Words"); wp = app.page
form = g.WordForm(app, wp)
form.cat.current(4); form.word_e._text = "Fleeting"; form.en_t._text = "Lasting a very short time"; form.bn_e._text = "ক্ষণস্থায়ী"
form.rel_e._text = "ephemeral"; form.save()
fleet = db.con.execute("SELECT * FROM Word WHERE English_Word='Fleeting'").fetchone(); assert fleet and fleet["Meaning_Bn"] == "ক্ষণস্থায়ী"
assert db.all_relations()[fleet["Word_ID"]][0]["word"] == "Ephemeral"
form = g.WordForm(app, wp); form.cat.current(4); form.word_e._text = "Fleeting"; form.en_t._text = "dup"; form.save()
assert logs[-1][0] == "showerror"
edit = g.WordForm(app, wp, db.get_word(fleet["Word_ID"])); edit.en_t._text = "Passing quickly"; edit.save()
assert db.get_word(fleet["Word_ID"])["Meaning_En"] == "Passing quickly"
wp.t._sel = (str(fleet["Word_ID"]),); wp.delete(); assert db.get_word(fleet["Word_ID"]) is None
wp.add_category(); assert "Colours" in [c["Category_Name"] for c in db.categories()]
wp.import_csv(); assert db.con.execute("SELECT COUNT(*) FROM Word WHERE English_Word='Quixotic'").fetchone()[0] == 1
wp.export_csv(); assert "Quixotic" in open(OUT_PATH, encoding="utf-8-sig").read()
for name, _c, _s in g.App.PAGES: app.go(name)
app.show_auth()
print("GUI smoke test OK")
