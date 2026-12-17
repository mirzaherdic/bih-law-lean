import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0227, cross-check (MH-470)

Second formalization, written without reading `BihLaw.Findings.Bih0227` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-470 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` and
`corpus/rs/pravilnik-o-nacinu-osnivanja-i-odrzavanja-katastra-nepokretnosti-republike-srpske/`.

**The law.** Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12,
110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 86 st. 1: "Na osnovu činjenica utvrđenih u postupku izlaganja podataka, komisija donosi rješenje,
  koje sadrži podatke o nepokretnostima, označenje prava na nepokretnosti i nosilaca tih prava, …
  nalog za upis podataka o nepokretnostima i nosiocima prava na nepokretnostima."
* čl. 86 st. 2: "Privremeni list nepokretnosti sa podacima o nepokretnostima i pravima na
  nepokretnostima sastavni je dio rješenja iz stava 1. ovog člana."
* čl. 87 st. 3 (110/16, 90/23): "U pogledu utvrđivanja prava na nepokretnostima može se u roku od 30
  dana od dana prijema rješenja pokrenuti parnični ili vanparnični postupak kod nadležnog suda protiv
  lica kome su utvrđena prava rješenjem iz člana 86. ovog zakona."
* čl. 87 st. 4 (110/16): "U slučaju iz stava 3. ovog člana Komisija nastavlja postupak osnivanja
  katastra nepokretnosti, s tim što će se u V list privremenog lista nepokretnosti upisati zabilježba
  parničnog, odnosno vanparničnog postupka."
* čl. 85 st. 3 (110/16), the other case: "Ako je stranka već pokrenula spor kod nadležnog suda u cilju
  utvrđivanja prava na nepokretnostima, Komisija osniva katastar nepokretnosti i u privremeni list
  nepokretnosti upisuje pravo u korist lica koje je upisano u javnim evidencijama …"
* čl. 179a st. 2 and čl. 179v st. 3: the transitional clauses keeping the bylaws (see BIH-0226's
  cross-check; not a `yields` of the bylaw).

**The bylaw.** Правилник о начину оснивања и одржавања катастра непокретности Републике Српске
(Službeni glasnik Republike Srpske 11/14, 25/14, 31/15); čl. 51 replaced by 25/14, not touched since:

* čl. 51 st. 4: "Ако је странка већ покренула спор код надлежног суда …, Комисија ће основати катастар
  непокретности на начин да ће у привремени лист непокретности уписати право у корист лица које је
  уписано у јавним евиденцијама …"
* čl. 51 st. 5: "Уколико се покрене судски поступак у складу са чланом 87. став 3. Закона, Комисија ће
  прекинути поступак утврђивања права на непокретности, с тим што ће основати катастар непокретности
  тако што ће у привремени лист непокретности уписати право у корист лица које је уписано у јавним
  евиденцијама у којима се уписују стварна права на непокретностима, о чему се по службеној дужности
  врши забиљежба у В листу привременог листа непокретности."

**The collision.** The Commission's decision under čl. 86 established a right on an immovable for a
person other than the one registered in the public records of real rights (the land register), for
instance on a contract or on the cadastral data (čl. 84 st. 1 tač. b, v). Within 30 days of receiving
the decision, a party brings a court action on the right against that person (čl. 87 st. 3). The law:
the Commission continues establishing the cadastre, the litigation noted in sheet V; the right stays
entered for the person the decision named. The bylaw: the Commission suspends the determination of the
right and enters the right for the person registered in the public records. One entry names one
holder; no entry honours both. A law and its bylaw: genuine (`conflict`); the law is applied
(`law_prevails`).

**Readings.**

* *Continuing means the decision's entries stand.* čl. 87 st. 4 says only "nastavlja postupak osnivanja
  katastra nepokretnosti" with a note added. The rights and their holders are already determined by the
  čl. 86 decision, whose temporary property sheet is part of it (st. 2) and which orders their entry
  (st. 1); continuing the procedure with only a note added leaves that entry. The law writes the other
  treatment, the public-records holder, only for a dispute already pending at the exposure (čl. 85
  st. 3); the bylaw applies that treatment (its čl. 51 st. 4) also to the action brought after the
  decision (čl. 51 st. 5).
* *Holders as persons.* The decision's holder and the public-records holder are fields of the
  situation (`Nat` ids). Where they are the same person, both entries coincide and nothing collides
  (`no_collision_same_holder`); the witness is the case where they differ, which čl. 87 st. 3 itself
  presupposes (an action "protiv lica kome su utvrđena prava rješenjem").
* *The note.* Both norms require the litigation to be noted in sheet V; it is in both compliance
  conditions and plays no part in the clash.
* *The bylaw's condition by reference.* "у складу са чланом 87. став 3. Закона" is read with the law's
  current text (90/23 added "protiv lica kome su utvrđena prava rješenjem iz člana 86"), so both norms
  carry the same conditions. The bylaw (25/14) was written against the 6/12 text of čl. 87 st. 3 and 4;
  st. 4 got its present wording from 110/16 (in force 30 December 2016), so the two govern together
  since then. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0227CrossCheck

open BihLaw

/-- A court action against the Commission's decision on rights, in the establishment of the cadastre. -/
structure Case where
  /-- the Commission issued a decision under law čl. 86 determining rights and their holders -/
  decision86 : Bool
  /-- a contentious or non-contentious proceeding on the determination of rights was brought before
  the competent court ("parnični ili vanparnični postupak kod nadležnog suda") -/
  courtProceeding : Bool
  /-- within 30 days of receipt of the decision ("u roku od 30 dana od dana prijema rješenja") -/
  within30Days : Bool
  /-- against the person whose rights the decision established (90/23) -/
  againstDecisionHolder : Bool
  /-- the person the decision named as holder of the right -/
  decisionHolder : Nat
  /-- the person registered in the public records of real rights ("лица које је уписано у јавним
  евиденцијама у којима се уписују стварна права на непокретностима") -/
  recordHolder : Nat
  deriving Repr, DecidableEq

/-- What the Commission enters in the temporary property sheet. -/
structure Entry where
  /-- the person in whose favour the right is entered -/
  holder : Nat
  /-- the proceeding is noted in sheet V -/
  noteInSheetV : Bool
  deriving Repr, DecidableEq

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- The case of law čl. 87 st. 3, to which both provisions apply. -/
def actionAfterDecision (c : Case) : Prop :=
  c.decision86 = true ∧ c.courtProceeding = true ∧ c.within30Days = true ∧
    c.againstDecisionHolder = true

/-- Law čl. 87 st. 4 with st. 3 and čl. 86. "U slučaju iz stava 3. ovog člana Komisija nastavlja
postupak osnivanja katastra nepokretnosti, s tim što će se u V list privremenog lista nepokretnosti
upisati zabilježba parničnog, odnosno vanparničnog postupka." Complying: the right stays entered for
the holder named in the čl. 86 decision, and the proceeding is noted. -/
def lawContinue : Norm Case Entry :=
  { source := zpk "čl. 87 st. 4"
    enacted := 20120203
    scope := actionAfterDecision
    deontic := .duty fun c e => e.holder = c.decisionHolder ∧ e.noteInSheetV = true }

/-- Bylaw čl. 51 st. 5. "Уколико се покрене судски поступак у складу са чланом 87. став 3. Закона,
Комисија ће прекинути поступак утврђивања права …, с тим што ће … у привремени лист непокретности
уписати право у корист лица које је уписано у јавним евиденцијама …, о чему се … врши забиљежба у В
листу". Complying: the right entered for the public-records holder, and the proceeding noted. -/
def bylawRecords : Norm Case Entry :=
  { source := pravilnik "čl. 51 st. 5"
    enacted := 20140301
    scope := actionAfterDecision
    deontic := .duty fun c e => e.holder = c.recordHolder ∧ e.noteInSheetV = true }

/-- The decision named person 1; the land register names person 2, who sues person 1 within 30 days. -/
def witness : Case :=
  { decision86 := true, courtProceeding := true, within30Days := true,
    againstDecisionHolder := true, decisionHolder := 1, recordHolder := 2 }

/-- Every case of law čl. 87 st. 3 where the decision's holder is not the registered one collides. -/
theorem collide_of (c : Case) (h : actionAfterDecision c) (hne : c.decisionHolder ≠ c.recordHolder) :
    Collide lawContinue bylawRecords c :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨⟨h1, _⟩, ⟨h2, _⟩⟩ => hne (h1.symm.trans h2)⟩

theorem collide : Collide lawContinue bylawRecords witness :=
  collide_of witness ⟨rfl, rfl, rfl, rfl⟩ (by decide)

/-- Where the decision named the registered person, the two entries coincide. -/
theorem no_collision_same_holder (c : Case) (h : c.decisionHolder = c.recordHolder) :
    ¬ Collide lawContinue bylawRecords c := by
  intro ⟨_, _, hc⟩
  exact hc { holder := c.decisionHolder, noteInSheetV := true } ⟨⟨rfl, rfl⟩, ⟨h, rfl⟩⟩

theorem unsettled : ¬ Settled lawContinue bylawRecords ∧ ¬ Settled bylawRecords lawContinue :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawContinue bylawRecords witness :=
  (superior_beats_posterior (a := lawContinue) (b := bylawRecords) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- The Commission's decision under čl. 86 named one person as holder of a right; the land register
names another, who within 30 days brings a court action on the right against the first (čl. 87 st. 3).
The law has the Commission continue establishing the cadastre with the litigation noted, the decision's
holder staying entered (čl. 87 st. 4); the bylaw has it suspend the determination of the right and
enter the registered person (čl. 51 st. 5). -/
theorem conflict : GenuineConflict bylawRecords lawContinue :=
  ⟨witness, ⟨collide.2.1, collide.1, fun e ⟨hb, ha⟩ => collide.2.2 e ⟨ha, hb⟩⟩,
    ⟨unsettled.2, unsettled.1⟩⟩

end BihLaw.Findings.Bih0227CrossCheck
