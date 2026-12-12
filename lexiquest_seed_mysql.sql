-- =====================================================================
-- LexiQuest : seed (MySQL version) -> starting data, run AFTER lexiquest_schema_v2.sql
-- Run this file ONCE. Running it twice gives duplicate-entry errors.
-- 5 categories x 10 advanced English words = 50 words.
-- More words and categories can be added at any time from the application.
-- No learner is created here: every learner registers with a name and a PIN.
-- =====================================================================
SET NAMES utf8mb4;
USE lexiquest_dbms;

INSERT INTO Category (Category_Name, Description) VALUES
 ('Character & Behaviour', 'Words that describe a person''s nature and conduct'),
 ('Emotions & Mood',       'Precise words for feelings and states of mind'),
 ('Speech & Writing',      'Words about expression, argument and style'),
 ('Thought & Academia',    'Words used in study, research and reasoning'),
 ('Time & Existence',      'Words about change, permanence and the nature of things');

INSERT INTO Word (Category_ID, English_Word, Meaning_En, Meaning_Bn, Part_Of_Speech, Example_Sentence, Difficulty) VALUES
 -- 1. Character & Behaviour
 (1, 'Magnanimous', 'Generous and forgiving, especially towards a rival', 'উদারমনা, মহানুভব', 'adjective', 'The champion was magnanimous in victory and praised his opponent.', 'Hard'),
 (1, 'Obstinate',   'Stubbornly refusing to change one''s mind', 'একগুঁয়ে, জেদি', 'adjective', 'Despite clear evidence, he remained obstinate and refused to apologise.', 'Medium'),
 (1, 'Gregarious',  'Fond of company; sociable', 'মিশুক, সঙ্গপ্রিয়', 'adjective', 'She is a gregarious host who loves filling the house with guests.', 'Medium'),
 (1, 'Taciturn',    'Reserved and saying very little', 'স্বল্পভাষী, কম কথা বলা', 'adjective', 'The taciturn farmer answered every question with a single word.', 'Hard'),
 (1, 'Benevolent',  'Kind, generous and well-meaning', 'দয়ালু, হিতৈষী', 'adjective', 'A benevolent donor funded scholarships for the village school.', 'Medium'),
 (1, 'Meticulous',  'Showing great attention to detail; very careful', 'অতি যত্নশীল, খুঁটিনাটিতে নিখুঁত', 'adjective', 'The editor was meticulous, checking every comma and citation.', 'Medium'),
 (1, 'Audacious',   'Willing to take bold risks', 'দুঃসাহসী, নির্ভীক', 'adjective', 'Her audacious plan to start a company during the crisis paid off.', 'Medium'),
 (1, 'Frugal',      'Careful about spending money; economical', 'মিতব্যয়ী', 'adjective', 'Growing up poor made him frugal even after he became rich.', 'Medium'),
 (1, 'Pragmatic',   'Practical and sensible rather than idealistic', 'বাস্তববাদী, ব্যবহারিক', 'adjective', 'Take a pragmatic approach and fix the biggest problem first.', 'Medium'),
 (1, 'Resilient',   'Able to recover quickly from difficulties', 'দ্রুত ঘুরে দাঁড়াতে সক্ষম', 'adjective', 'Resilient communities rebuild quickly after floods.', 'Medium'),

 -- 2. Emotions & Mood
 (2, 'Melancholy',  'A deep, lingering sadness', 'বিষণ্ণতা, বিষাদ', 'noun', 'A quiet melancholy settled over him as autumn arrived.', 'Medium'),
 (2, 'Euphoria',    'A feeling of intense happiness and excitement', 'পরম উল্লাস, আনন্দোচ্ছ্বাস', 'noun', 'The team was filled with euphoria after the last-minute goal.', 'Medium'),
 (2, 'Nostalgia',   'A sentimental longing for the past', 'স্মৃতিকাতরতা, অতীতের জন্য আকুলতা', 'noun', 'The old song filled her with nostalgia for her school days.', 'Medium'),
 (2, 'Apathy',      'Lack of interest, enthusiasm or concern', 'উদাসীনতা, নির্লিপ্ততা', 'noun', 'Voter apathy led to a very low turnout.', 'Medium'),
 (2, 'Serenity',    'The state of being calm and untroubled', 'প্রশান্তি, নির্মল শান্ত ভাব', 'noun', 'The lake at dawn had a rare serenity.', 'Medium'),
 (2, 'Trepidation', 'Fearful anxiety about something that may happen', 'আশঙ্কা, শঙ্কিত ভীতি', 'noun', 'He opened the exam paper with trepidation.', 'Hard'),
 (2, 'Indignation', 'Anger caused by something unfair or unjust', 'ন্যায্য ক্ষোভ, অন্যায় দেখে ক্রোধ', 'noun', 'The crowd''s indignation grew when the truth came out.', 'Hard'),
 (2, 'Exuberant',   'Full of lively energy and excitement', 'উচ্ছ্বল, প্রাণবন্ত', 'adjective', 'The exuberant crowd cheered all night.', 'Medium'),
 (2, 'Wistful',     'Longing for something past, tinged with sadness', 'সকরুণ আকুলতাপূর্ণ, উদাস', 'adjective', 'He gave a wistful smile as he looked at the old photographs.', 'Hard'),
 (2, 'Anguish',     'Severe mental or physical suffering', 'তীব্র মানসিক যন্ত্রণা', 'noun', 'She cried out in anguish at the news.', 'Medium'),

 -- 3. Speech & Writing
 (3, 'Eloquent',    'Fluent and expressive in speech or writing', 'বাগ্মী, সাবলীল ও প্রভাবশালী', 'adjective', 'The lawyer gave an eloquent closing speech.', 'Medium'),
 (3, 'Concise',     'Giving much information in few words', 'সংক্ষিপ্ত ও স্পষ্ট', 'adjective', 'Write a concise summary of no more than one hundred words.', 'Medium'),
 (3, 'Verbose',     'Using more words than necessary', 'বাক্যবহুল, অতিকথনপূর্ণ', 'adjective', 'His verbose emails hid the main point.', 'Medium'),
 (3, 'Candid',      'Truthful and frank, even when uncomfortable', 'খোলাখুলি, স্পষ্টবাদী', 'adjective', 'In a candid interview, she admitted her mistakes.', 'Medium'),
 (3, 'Lucid',       'Clearly expressed; easy to follow', 'স্বচ্ছ, সহজবোধ্য', 'adjective', 'The professor gave a lucid explanation of a difficult theory.', 'Medium'),
 (3, 'Cogent',      'Logically sound and therefore convincing', 'যুক্তিপূর্ণ ও প্রত্যয়জনক', 'adjective', 'She made a cogent argument for smaller class sizes.', 'Hard'),
 (3, 'Rhetoric',    'The art of persuasive speaking or writing', 'বাগ্মিতা, অলংকারশাস্ত্র', 'noun', 'The speech was full of rhetoric but short on facts.', 'Medium'),
 (3, 'Articulate',  'Able to put ideas into clear words', 'সুস্পষ্টভাবে মনের ভাব প্রকাশে সক্ষম', 'adjective', 'An articulate student, he explained the project calmly.', 'Medium'),
 (3, 'Eulogy',      'A speech or text praising someone, often at a funeral', 'প্রশস্তি, স্মরণসভায় প্রশংসাবাণী', 'noun', 'He delivered a moving eulogy for his teacher.', 'Hard'),
 (3, 'Ambiguous',   'Open to more than one interpretation', 'দ্ব্যর্থক, অস্পষ্ট', 'adjective', 'The ambiguous instructions confused everyone.', 'Medium'),

 -- 4. Thought & Academia
 (4, 'Empirical',   'Based on observation or experience, not theory', 'পর্যবেক্ষণ ও অভিজ্ঞতাভিত্তিক', 'adjective', 'The study provides empirical evidence for the theory.', 'Medium'),
 (4, 'Hypothesis',  'A proposed explanation that can be tested', 'প্রকল্প, অনুমিত সিদ্ধান্ত', 'noun', 'Our hypothesis is that regular sleep improves memory.', 'Medium'),
 (4, 'Rigorous',    'Extremely thorough, exact and careful', 'কঠোর ও নিখুঁত', 'adjective', 'The journal demands rigorous peer review.', 'Medium'),
 (4, 'Cognitive',   'Relating to thinking, knowing and learning', 'জ্ঞানীয়, চিন্তা ও বোধ সম্পর্কিত', 'adjective', 'Reading every day improves cognitive skills.', 'Medium'),
 (4, 'Paradigm',    'A model or framework of ideas', 'আদর্শ কাঠামো, চিন্তার মডেল', 'noun', 'The discovery caused a paradigm shift in physics.', 'Hard'),
 (4, 'Scrutinize',  'To examine something very closely and critically', 'খুঁটিয়ে পরীক্ষা করা', 'verb', 'Auditors scrutinize every transaction.', 'Medium'),
 (4, 'Elucidate',   'To make something clear by explaining it', 'ব্যাখ্যা করে পরিষ্কার করা', 'verb', 'Could you elucidate the second step of the proof?', 'Hard'),
 (4, 'Substantiate','To support a claim with evidence', 'প্রমাণ দিয়ে সমর্থন করা', 'verb', 'You must substantiate your claims with data.', 'Hard'),
 (4, 'Dichotomy',   'A division into two sharply contrasting parts', 'দুই বিপরীত অংশে বিভাজন', 'noun', 'There is a false dichotomy between theory and practice.', 'Hard'),
 (4, 'Pedantic',    'Overly concerned with minor details or rules', 'খুঁটিনাটি নিয়ে বাড়াবাড়ি করা', 'adjective', 'It is pedantic to correct every tiny slip.', 'Hard'),

 -- 5. Time & Existence
 (5, 'Ephemeral',   'Lasting for a very short time', 'ক্ষণস্থায়ী', 'adjective', 'Fame can be ephemeral.', 'Medium'),
 (5, 'Ubiquitous',  'Present or found everywhere', 'সর্বব্যাপী, সর্বত্র বিদ্যমান', 'adjective', 'Smartphones are ubiquitous in modern life.', 'Medium'),
 (5, 'Inevitable',  'Certain to happen; unavoidable', 'অনিবার্য', 'adjective', 'Change is inevitable.', 'Medium'),
 (5, 'Paradox',     'A statement that seems contradictory yet may be true', 'আপাতবিরোধী উক্তি, বিরোধাভাস', 'noun', 'It is a paradox that more choices can make us less happy.', 'Medium'),
 (5, 'Transient',   'Lasting only briefly; temporary', 'অস্থায়ী, ক্ষণকালীন', 'adjective', 'The island has a transient population of seasonal workers.', 'Medium'),
 (5, 'Perpetual',   'Never ending or changing', 'চিরস্থায়ী, অবিরাম', 'adjective', 'The perpetual noise of the city never let him sleep.', 'Medium'),
 (5, 'Obsolete',    'No longer used; out of date', 'অচল, সেকেলে', 'adjective', 'Floppy disks are now obsolete.', 'Medium'),
 (5, 'Pervasive',   'Spreading widely through every part', 'ব্যাপক, সর্বত্র ছড়িয়ে পড়া', 'adjective', 'A pervasive sense of fear filled the town.', 'Hard'),
 (5, 'Ethereal',    'Extremely delicate and light, almost unearthly', 'অপার্থিব, সূক্ষ্ম ও মনোহর', 'adjective', 'Ethereal music drifted through the hall.', 'Hard'),
 (5, 'Juxtapose',   'To place side by side for contrast', 'তুলনার জন্য পাশাপাশি রাখা', 'verb', 'The exhibition juxtaposes old and new photographs.', 'Hard');

-- Synonym / antonym links (Word_Relation, stored in one direction only)
INSERT INTO Word_Relation (Word_ID, Related_Word_ID, Relation_Type)
SELECT a.Word_ID, b.Word_ID, r.Relation_Type
FROM (SELECT 'Ephemeral' AS W1, 'Transient'   AS W2, 'Synonym' AS Relation_Type UNION ALL
      SELECT 'Ephemeral',      'Perpetual',        'Antonym' UNION ALL
      SELECT 'Ubiquitous',     'Pervasive',        'Synonym' UNION ALL
      SELECT 'Verbose',        'Concise',          'Antonym' UNION ALL
      SELECT 'Taciturn',       'Gregarious',       'Antonym' UNION ALL
      SELECT 'Benevolent',     'Magnanimous',      'Synonym' UNION ALL
      SELECT 'Melancholy',     'Euphoria',         'Antonym' UNION ALL
      SELECT 'Lucid',          'Ambiguous',        'Antonym' UNION ALL
      SELECT 'Serenity',       'Trepidation',      'Antonym' UNION ALL
      SELECT 'Eloquent',       'Articulate',       'Synonym' UNION ALL
      SELECT 'Meticulous',     'Rigorous',         'Synonym' UNION ALL
      SELECT 'Euphoria',       'Exuberant',        'Synonym') r
JOIN Word a ON a.English_Word = r.W1
JOIN Word b ON b.English_Word = r.W2;
