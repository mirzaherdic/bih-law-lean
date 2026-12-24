import BihLaw.Defects

/-!
# BIH-1112: the professional exam owed only by teachers first employed after 'the act of čl. 97 st. 4', a paragraph that names no act

Hercegovačko-neretvanski kanton, Zakon o srednjoškolskom odgoju i obrazovanju (Službene novine Hercegovačko-neretvanskog
kantona 8/00, 4/04, 5/04, 8/06). **The text is not from the gazette**: it is the unofficial consolidation of the canton's
Ministry of Education. Formalized in MH-927; the shape of the certified BIH-0431.

čl. 114: 'Obaveza polaganja stručnog ispita iz člana 97. ovog zakona odnosi se na nastavnike koji prvi put zasnivaju radni
odnos u struci, nakon stupanja na snagu akta iz člana 97. stava 4. ovog zakona.'

čl. 97, whose paragraphs carry no numbers and are counted by position, as the act counts them:
* st. 1: 'Srednja škola i đački dom s profesorima i stručnim saradnicama koji nemaju radnog iskustva u struci zaključuje ugovor o
  obavljanju pripravničkog staža na vrijeme u skladu sa zakonom i drugim propisom.'
* st. 2: 'Pripravnički staž u srednjoj školi traje najduže godinu dana, ali ne kraće od šest (6) mjeseci.'
* st. 3: 'Nakon obavljenog pripravničkog staža pripravnik stiče pravo polaganja stručnog ispita.'
* st. 4: 'Pripravniku koji ne položi stručni ispit u roku od šest (6) mjeseci od dana kada je stekao pravo polaganja stručnog
  ispita, prestaje radni odnos u srednjoj školi.'
* st. 5: 'Program, način i uslove polaganja stručnog ispita uređuje Ministarstvo posebnim propisom.'

**The count** was made again in MH-927 in the three files of the source record. Both consolidations (the Ministry's and the
Zavod's) have these five paragraphs and 'stava 4.' in čl. 114. The Ministry's copy of 8/00 as adopted has four: st. 2 and 3 were one
paragraph and the regulation was st. 4, so čl. 114 fitted.

**The reading.** 'Akt iz člana 97. stava 4.' is an act the fourth paragraph of čl. 97, as the law now reads, provides for. That
paragraph ends an employment by operation of law and provides for no act. Read as a reference frozen to the paragraph's number in
8/00, or as the drafters meant ('stava 5.'), čl. 114 lives (`repaired_live`).
-/

namespace BihLaw.Findings.Bih1112

open BihLaw

/-- The paragraphs of čl. 97, by position. -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5
  deriving DecidableEq

/-- Acts that can enter into force. -/
inductive LegalAct where
  /-- the Ministry's regulation on the programme, manner and conditions of the exam -/
  | examRegulation
  /-- any other act -/
  | other
  deriving DecidableEq

/-- The acts each paragraph of čl. 97 provides for: st. 5 the Ministry's regulation ('uređuje Ministarstvo posebnim propisom'). St. 1
speaks of a contract with the trainee, which is concluded and does not enter into force as an act; st. 2 to 4 name none. -/
def ProvidesFor : Paragraph → LegalAct → Prop
  | .st5, a => a = .examRegulation
  | _, _ => False

/-- A teacher's employment in a secondary school of the canton. -/
structure Employment where
  /-- 'prvi put zasnivaju radni odnos u struci' -/
  firstInProfession : Bool
  /-- the day it began -/
  day : Nat
  /-- the day each act entered into force, if it did -/
  inForceFrom : LegalAct → Option Nat

/-- The condition 'nakon stupanja na snagu akta iz člana 97. stava N.': some act that paragraph provides for entered into force
before the employment began. -/
def AfterActOf (p : Paragraph) (e : Employment) : Prop :=
  ∃ a, ProvidesFor p a ∧ ∃ d, e.inForceFrom a = some d ∧ d < e.day

/-- čl. 114 (quoted above): who owes the professional exam of čl. 97.

Conditions encoded: the teacher is employed in the profession for the first time, and after the act of čl. 97 st. 4 entered into
force. Conduct: whether the teacher passes the exam. No exception is written elsewhere. -/
def examDuty : Norm Employment Bool :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o srednjoškolskom odgoju i obrazovanju",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06",
        article := "čl. 114" }
    scope := fun e => e.firstInProfession = true ∧ AfterActOf .st4 e
    deontic := .duty fun _ passes => passes = true }

/-- St. 4 provides for no act, so no teacher is employed after its entry into force: čl. 114 has no case. -/
theorem defect : DeadRule examDuty :=
  fun _ ⟨_, _, h, _⟩ => h

/-- Control: with 'stava 5.' the rule is live: a teacher first employed on day 2, the Ministry's regulation in force from day 1. -/
theorem repaired_live :
    ¬ DeadRule { examDuty with scope := fun e => e.firstInProfession = true ∧ AfterActOf .st5 e } :=
  not_deadRule_of_scope (s := ⟨true, 2, fun _ => some 1⟩) ⟨rfl, .examRegulation, rfl, 1, rfl, by decide⟩

end BihLaw.Findings.Bih1112
