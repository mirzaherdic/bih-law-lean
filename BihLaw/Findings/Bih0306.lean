import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0306: form of records: the record of practical training with an employer and the work diaries may be kept on paper or electronically (RS Pravilnik o sadržaju i načinu vođenja dokumentacije i evidencije i obrascima javnih isprava u srednjoj školi čl. 3a; the school chronicle, čl. 12 st. 3) vs all pedagogical documentation and records kept both in writing and electronically through eDnevnik (Zakon o srednjem obrazovanju i vaspitanju čl. 150 st. 6)

Zakon o srednjem obrazovanju i vaspitanju (Republika Srpska; Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied by hand in `corpus/`, not an official consolidated text; čl. 150 st. 1 and st. 6 as
worded by 55/23 čl. 40) and the Minister's Правилник о садржају и начину вођења документације и евиденције и обрасцима
јавних исправа у средњој школи (Službeni glasnik Republike Srpske 71/19, 58/24; the Ministry's own copies; čl. 2 and
čl. 3a as worded by 58/24 čl. 1 and 3), adopted under čl. 151 of the law. Formalized in MH-486.

Law čl. 150 st. 1: 'Evidencija i pedagoška dokumentacija koju vodi škola: … 4) evidencija o praktičnoj nastavi kod
poslodavca, … 6) ljetopis škole, … 10) dnevnik rada: … 6. praktične nastave kod poslodavca, …'
Law čl. 150 st. 6: 'Pedagoška dokumentacija i evidencija u školi vodi se u pisanom i elektronskom obliku kroz
Jedinstveni informacioni sistem Ministarstva (eDnevnik).'
Rulebook čl. 1: it governs records in the gymnasium, art schools, four-year technical and three-year vocational schools.
Rulebook čl. 2: 'У школи се води сљедећа евиденција: … 7) љетопис школе, … 11) евиденција о практичној настави код
послодавца, 12) дневник рада: 1. слободних (ваннаставних) активности ученика, 2. допунске, 3. додатне, 4. факултативне,
5. припремне наставе, 6. практичне наставе код послодавца, …'
Rulebook čl. 3a: 'Педагошка документација и евиденција у школи води се у штампаном и електронском облику кроз Јединствени
информациони систем Министарства (еДневник), осим евиденције из члана 2. т. 11) и 12) овог правилника, које се воде у
електронском облику или штампаном облику.'
Rulebook čl. 12 st. 3: 'Подаци за љетопис школе воде се на Обрасцу број 6 – Љетопис школе, у тврдо повезаној свесци
величине 210 mm ∙ 297 mm или у електронској форми.'

Modelling choices.
* Situation: one record a secondary school of the kinds of rulebook čl. 1 keeps, by its kind (the restriction to those
  schools is in the type, for both norms alike). The records of rulebook čl. 2 tač. 11 and 12 are those of law čl. 150
  st. 1 tač. 4 and 10 (same words); the chronicle is tač. 6 of the law, tač. 7 of the rulebook.
* Conduct: the forms in which the school keeps it, on paper ('u pisanom', 'у штампаном', 'у тврдо повезаној свесци')
  and electronically through eDnevnik.
* Law čl. 150 st. 6 is a duty for every record of st. 1: both forms ('u pisanom i elektronskom obliku'), no exception.
* Reading of rulebook čl. 3a: the clause 'осим …, које се воде у електронском облику или штампаном облику' sets the
  listed records apart from the main clause's 'у штампаном и електронском облику'; read against that 'и', its 'или'
  allows either form alone, so it is a permission to keep them on paper only (or electronically only). Read as a duty
  to keep at least one form, it would not collide (both forms meet it); that reading would leave the exception with no
  effect, which the 'осим' rules out.
* Bylaw against law, no clause makes either yield (čl. 3a repeats the law's rule and departs from it for the listed
  records): `unsettled_of_rank_ne`. The law's st. 6 (55/23) and the rulebook's čl. 3a (58/24) govern together since
  58/24 entered into force.
-/

namespace BihLaw.Findings.Bih0306

/-- Kinds of record (law čl. 150 st. 1; rulebook čl. 2). -/
inductive Record where
  /-- The record of practical training with an employer (law tač. 4; rulebook tač. 11). -/
  | practicalTrainingRecord
  /-- A work diary (law tač. 10; rulebook tač. 12). -/
  | workDiary
  /-- The school chronicle (law tač. 6; rulebook tač. 7). -/
  | chronicle
  /-- Any other record of law čl. 150 st. 1. -/
  | other
  deriving DecidableEq, Repr

/-- One record kept by a secondary school of the kinds of rulebook čl. 1. -/
structure Keeping where
  record : Record
  deriving Repr

/-- The forms in which the record is kept. -/
structure Form where
  /-- On paper ('u pisanom obliku', 'у штампаном облику'). -/
  paper : Bool
  /-- Electronically, through eDnevnik. -/
  electronic : Bool
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 150 st. 6" }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о садржају и начину вођења документације и евиденције и обрасцима јавних исправа у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 71/19, 58/24", article }

/-- Law čl. 150 st. 6: "Pedagoška dokumentacija i evidencija u školi vodi se u pisanom i elektronskom obliku kroz
Jedinstveni informacioni sistem Ministarstva (eDnevnik)."

Conditions encoded: a record of čl. 150 st. 1 (every kind of the type). Compliant: kept on paper and electronically. -/
def bothForms : Norm Keeping Form :=
  { source := lawSrc
    scope := fun _ => True
    deontic := .duty fun _ f => f.paper = true ∧ f.electronic = true }

/-- Rulebook čl. 3a: "… осим евиденције из члана 2. т. 11) и 12) овог правилника, које се воде у електронском облику
или штампаном облику."

Conditions encoded: the record of practical training with an employer or a work diary. Allows: either form, alone or
both. -/
def eitherForm : Norm Keeping Form :=
  { source := rulebookSrc "čl. 3a"
    scope := fun k => k.record = .practicalTrainingRecord ∨ k.record = .workDiary
    deontic := .permission fun _ f => f.paper = true ∨ f.electronic = true }

/-- Rulebook čl. 12 st. 3: "Подаци за љетопис школе воде се на Обрасцу број 6 – Љетопис школе, у тврдо повезаној
свесци величине 210 mm ∙ 297 mm или у електронској форми."

Conditions encoded: the school chronicle. Allows: a hard-bound notebook or electronic form. -/
def chronicleEitherForm : Norm Keeping Form :=
  { source := rulebookSrc "čl. 12 st. 3"
    scope := fun k => k.record = .chronicle
    deontic := .permission fun _ f => f.paper = true ∨ f.electronic = true }

/-- Witness: a three-year vocational school keeps the work diary of its pupils' practical training with an employer. -/
def witness : Keeping := { record := .workDiary }

/-- The conduct: the diary is kept on paper only, not in eDnevnik. -/
def paperOnly : Form := { paper := true, electronic := false }

theorem collide : Collide eitherForm bothForms witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl trivial,
    paperOnly, Or.inl rfl, fun h => Bool.noConfusion h.2⟩

/-- The witness in words: a three-year vocational school keeps the work diary of practical training with an employer
(law čl. 150 st. 1 tač. 10 point 6; rulebook čl. 2 tač. 12 point 6) on paper only and does not enter it in eDnevnik.
Rulebook čl. 3a allows it (such diaries 'воде се у електронском облику или штампаном облику'); law čl. 150 st. 6
requires every record of st. 1 to be kept both in writing and electronically through eDnevnik. One provision allows what
the other forbids. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex
superior* names the law: the rulebook is unlawful where it collides). -/
theorem conflict : GenuineConflict eitherForm bothForms :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The school chronicle kept only in a hard-bound notebook: allowed by rulebook čl. 12 st. 3, forbidden by law čl. 150
st. 6 (st. 1 tač. 6). -/
theorem conflict_chronicle : GenuineConflict chronicleEitherForm bothForms :=
  ⟨{ record := .chronicle },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      paperOnly, Or.inl rfl, fun h => Bool.noConfusion h.2⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Read as a duty to keep at least one form, čl. 3a would not collide: both forms meet both norms. -/
theorem no_clash_as_duty :
    ∃ f : Form, (f.paper = true ∨ f.electronic = true) ∧ (f.paper = true ∧ f.electronic = true) :=
  ⟨{ paper := true, electronic := true }, Or.inl rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0306
