import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0306, cross-check (MH-492)

Second formalization, written without reading `BihLaw.Findings.Bih0306` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand; čl. 150 st. 6 as 55/23 čl. 40 replaced it) and
`corpus/rs/pravilnik-o-sadrzaju-i-nacinu-vodjenja-dokumentacije-i-evidencije-i-obrascima-javnih-isprava-u-srednjoj-skoli/`
(71/19 with 58/24 applied by hand; čl. 3a inserted by 58/24 čl. 3).

**The law.** Zakon o srednjem obrazovanju i vaspitanju, čl. 150:

* st. 1: "Evidencija i pedagoška dokumentacija koju vodi škola: … 4) evidencija o praktičnoj nastavi
  kod poslodavca, … 6) ljetopis škole, … 10) dnevnik rada: 1. slobodnih (vannastavnih) aktivnosti
  učenika, 2. dopunske, 3. dodatne, 4. fakultativne, 5. pripremne nastave, 6. praktične nastave kod
  poslodavca, …".
* st. 6: "Pedagoška dokumentacija i evidencija u školi vodi se u pisanom i elektronskom obliku kroz
  Jedinstveni informacioni sistem Ministarstva (eDnevnik)." No condition, no exception, no
  transitional clause (čl. 171a–176a read); the 92/20 version's limitation to schools that had eDnevnik
  was dropped by 55/23.
* čl. 1: "škola" is the secondary school.

**The bylaw.** Правилник о садржају и начину вођења документације и евиденције и обрасцима јавних
исправа у средњој школи (71/19, 58/24), adopted under čl. 151 of the law:

* čl. 1: it governs documentation and records "у гимназији, умјетничким школама, стручној техничкој
  школи у четворогодишњем трајању и стручној школи у трогодишњем трајању (у даљем тексту: школа)".
* čl. 2: the records kept, among them "7) љетопис школе", "11) евиденција о практичној настави код
  послодавца", "12) дневник рада: 1. слободних (ваннаставних) активности ученика, 2. допунске,
  3. додатне, 4. факултативне, 5. припремне наставе, 6. практичне наставе код послодавца".
* čl. 3a: "Педагошка документација и евиденција у школи води се у штампаном и електронском облику
  кроз Јединствени информациони систем Министарства (еДневник), осим евиденције из члана 2. т. 11) и
  12) овог правилника, које се воде у електронском облику или штампаном облику."
* čl. 12 st. 3: "Подаци за љетопис школе воде се на Обрасцу број 6 – Љетопис школе, у тврдо повезаној
  свесци величине 210 mm ∙ 297 mm или у електронској форми."

**The collision.** A gymnasium (or another school of the bylaw's čl. 1) keeps its record of practical
training with an employer, or one of its work diaries, on paper only. The bylaw's čl. 3a allows it
("у електронском облику или штампаном облику"); the law's čl. 150 st. 6 requires that record to be kept
both in writing and electronically through eDnevnik. The same holds for the school chronicle under
čl. 12 st. 3 (`conflict_chronicle`). A bylaw against its law, neither yielding to the other: genuine
(`unsettled_of_rank_ne`).

**Readings.**

* "u pisanom i elektronskom obliku" requires both forms ('i' joins them; the bylaw's own čl. 3a uses
  the same words for its rule and "или" for its exception, which confirms the reading).
* "u elektronskom obliku ili štampanom obliku" and "у тврдо повезаној свесци … или у електронској форми"
  allow each form alone. The witness conduct is paper only, so whether the bylaw's "electronic form" is
  eDnevnik does not matter.
* The records of the bylaw's čl. 2 t. 7, 11 and 12 are the law's čl. 150 st. 1 t. 6, 4 and 10, so they
  are "pedagoška dokumentacija i evidencija u školi" in the sense of st. 6.
* The bylaw's čl. 3a itself requires both forms for the chronicle (čl. 2 t. 7 is not among its
  exceptions), while its čl. 12 st. 3 allows either: a tension inside the bylaw, not part of this claim.
-/

namespace BihLaw.Findings.Bih0306CrossCheck

open BihLaw

/-- The records the claim names, and every other record of čl. 150 st. 1. -/
inductive Record where
  /-- evidencija o praktičnoj nastavi kod poslodavca (law čl. 150 st. 1 t. 4; bylaw čl. 2 t. 11) -/
  | practicalTraining
  /-- a dnevnik rada (law čl. 150 st. 1 t. 10; bylaw čl. 2 t. 12) -/
  | workDiary
  /-- ljetopis škole (law čl. 150 st. 1 t. 6; bylaw čl. 2 t. 7) -/
  | chronicle
  /-- any other record or pedagogical document of čl. 150 st. 1 -/
  | other
  deriving Repr, DecidableEq

/-- A secondary school keeping one of its records. -/
structure Situation where
  /-- the school is a gymnasium, an art school, a four-year technical or a three-year vocational school
  (bylaw čl. 1) -/
  bylawSchool : Bool
  record : Record
  deriving Repr, DecidableEq

/-- In which forms the school keeps the record. -/
structure Conduct where
  /-- in writing (printed, a bound notebook) -/
  paper : Bool
  /-- electronically, through eDnevnik -/
  electronic : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о садржају и начину вођења документације и евиденције и обрасцима јавних исправа у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 71/19, 58/24", article }

/-- Law čl. 150 st. 6: "Pedagoška dokumentacija i evidencija u školi vodi se u pisanom i elektronskom
obliku kroz Jedinstveni informacioni sistem Ministarstva (eDnevnik)." Condition: a record or
pedagogical document of a secondary school (every record of st. 1, every `Situation`). Duty: both
forms. -/
def bothForms : Norm Situation Conduct :=
  { source := lawSrc "čl. 150 st. 6",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.paper = true ∧ c.electronic = true }

/-- Bylaw čl. 3a, its exception: "осим евиденције из члана 2. т. 11) и 12) овог правилника, које се
воде у електронском облику или штампаном облику." Condition: a school of čl. 1, the record of practical
training with an employer or a work diary. Permission: either form. -/
def eitherFormRecords : Norm Situation Conduct :=
  { source := bylawSrc "čl. 3a",
    scope := fun s => s.bylawSchool = true ∧
      (s.record = .practicalTraining ∨ s.record = .workDiary),
    deontic := .permission fun _ c => c.paper = true ∨ c.electronic = true }

/-- Bylaw čl. 12 st. 3: "Подаци за љетопис школе воде се … у тврдо повезаној свесци … или у
електронској форми." Condition: a school of čl. 1, its chronicle. Permission: either form. -/
def eitherFormChronicle : Norm Situation Conduct :=
  { source := bylawSrc "čl. 12 st. 3",
    scope := fun s => s.bylawSchool = true ∧ s.record = .chronicle,
    deontic := .permission fun _ c => c.paper = true ∨ c.electronic = true }

/-- A gymnasium's record of practical training with an employer. -/
def witness : Situation := { bylawSchool := true, record := .practicalTraining }

/-- A gymnasium's work diary (e.g. of supplementary teaching). -/
def witnessDiary : Situation := { bylawSchool := true, record := .workDiary }

/-- A gymnasium's chronicle. -/
def witnessChronicle : Situation := { bylawSchool := true, record := .chronicle }

/-- Kept on paper only. -/
def paperOnly : Conduct := { paper := true, electronic := false }

theorem collide : Collide eitherFormRecords bothForms witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    paperOnly, Or.inl rfl, by simp [paperOnly]⟩

/-- A gymnasium keeps its record of practical training with an employer on paper only: the bylaw's
čl. 3a allows it (either form), the law's čl. 150 st. 6 requires writing and eDnevnik both. A bylaw
against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict eitherFormRecords bothForms :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a work diary. -/
theorem conflict_diary : GenuineConflict eitherFormRecords bothForms :=
  ⟨witnessDiary, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial, paperOnly, Or.inl rfl, by simp [paperOnly]⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A gymnasium keeps its chronicle in a bound notebook only: the bylaw's čl. 12 st. 3 allows it, the
law's čl. 150 st. 6 requires eDnevnik too. -/
theorem conflict_chronicle : GenuineConflict eitherFormChronicle bothForms :=
  ⟨witnessChronicle, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial, paperOnly, Or.inl rfl, by simp [paperOnly]⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails bothForms eitherFormRecords witness :=
  (superior_beats_posterior (a := bothForms) (b := eitherFormRecords) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

end BihLaw.Findings.Bih0306CrossCheck
