import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1304: one post, two coefficients: the librarian (pedagogue, psychologist, secretary …) of a primary and of a secondary school (ŽZH Zakon o plaćama i naknadama korisnika Proračuna čl. 3 tač. a vs čl. 47 st. 1 and 48 st. 1)

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke
14/26; in force 18. 6. 2026, applied from 1. 6. 2026). Formalized in MH-990.

The texts.
* Čl. 3: 'Pri određivanju iznosa plaća i naknada za korisnike proračuna primjenjivat će se sljedeća načela: a) Jednaka
  plaća za isto radno mjesto: sukladno ovom načelu zaposleni u tijelima državne službe i osnovnim i srednjim školama
  Županije, koji obavljaju poslove istog radnog mjesta, odnosno iste ili slične poslove imaju pravu na istu osnovnu plaću
  po vrsti i stupnju stručne spreme'.
* Čl. 47 st. 1 (primary schools), columns 'Platni razred | Radno mjesto | Koeficijent': grade II 'Pomoćnik ravnatelja',
  VII/1, 4,40; grade IV 'Pedagog, psiholog, defektolog, edukacijski rehabilitator, logoped, socijalni radnik, knjižničar,
  tajnik', VII/1, 4,30; grade VII 'Knjižničar, tajnik', VI/1, 3,80.
* Čl. 48 st. 1 (secondary schools), the same columns: grade II 'Pomoćnik ravnatelja / voditelj smjene', VII/1, 4,60;
  grade IV 'Pedagog, psiholog, defektolog, socijalni radnik, edukacijski rehabilitator, koordinator praktične nastave,
  tajnik, knjižničar', VII/1, 4,40; grade VI 'Tajnik, knjižničar', VI/1, 3,80.
* Čl. 47 st. 2 and 48 st. 2: the basic salary follows čl. 6. Čl. 6 st. 1: base times point times the coefficient, raised
  by 0,5 % for each started year of service, at most 20 %. St. 3: where the product is below 70 % of the average net
  salary in the Federation, the salary is that 70 %.

Readings the proof rests on.
* **The same post.** The act's own tables have a column 'Radno mjesto', and in both it names the 'knjižničar' with the
  degree VII/1. Čl. 46 ties the pay of school staff to the post 'po vrsti i stupnju stručne spreme', not to the kind of
  school. Two employees whose post has one name and who have one kind and level of qualification are read as doing 'poslove istog
  radnog mjesta'. Čl. 2 st. 1 tač. e calls a post the position set by the rulebook on internal organisation; each school
  has its own, but čl. 3 tač. a compares staff across bodies and schools, so the comparison cannot stop at one rulebook.
  Whoever holds that a librarian's work differs with the kind of school does not reach the conflict: the finding's doubt.
* **'Ista osnovna plaća'** is the amount before the seniority increase, as decided for BIH-1305. The conflict does not depend
  on that: it is proved on the other reading too, for two employees of equal seniority (`conflict_with_seniority`).
* Čl. 3 tač. a also covers those who do the same or similar work under other names. That alternative is left out: it
  would only widen the principle, and nothing here needs it.

What does not decide it.
* One act and one date. The conditions cross: the principle also covers two inspectors of cantonal bodies, whom the two
  tables do not; the tables also cover a secretary and a librarian, whom the principle does not compare. Čl. 3 tač. a
  names primary and secondary schools itself, so the tables are not the special rule for a case it leaves general.
* No clause orders them; čl. 3 says the principles 'primjenjivat će se' when salaries are set.
* Unlike the seniority of BIH-1305, no reading of 'osnovna plaća' takes the difference out: the coefficient is the part of
  the basic salary that belongs to the post.

Modelling choices. The situation is a pair of full-time employees whose basic salaries are set for the same month (one base
and one point for all, čl. 5). One norm stands for the two tables, since the difference arises only from both together. The floor of
čl. 6 st. 3 is an exception to the tables. Coefficients are in hundredths.
-/

namespace BihLaw.Findings.Bih1304

open BihLaw

/-- Where the employee works. -/
inductive Workplace where
  /-- a body of the canton's civil service (čl. 2 st. 1 tač. d) -/
  | stateBody
  | primarySchool
  | secondarySchool
  deriving DecidableEq, Repr

/-- Posts by the names of the column 'Radno mjesto'. -/
inductive Post where
  | pedagogue
  | psychologist
  | defectologist
  | rehabilitator
  | socialWorker
  | librarian
  | secretary
  | deputyHead
  /-- 'Županijski inspektor' (čl. 23 st. 1, grade VII), a post of the cantonal bodies -/
  | inspector
  deriving DecidableEq, Repr

/-- Level of qualification. -/
inductive Degree where
  /-- VSS – VII/1, or the second cycle -/
  | vii1
  /-- VŠS – VI/1 -/
  | vi1
  deriving DecidableEq, Repr

structure Employee where
  workplace : Workplace
  post : Post
  degree : Degree
  /-- kind of qualification ('vrsta stručne spreme'), by a number (added in the cross-check, MH-1279) -/
  field : Nat
  /-- started years of service -/
  years : Nat
  deriving Repr

/-- Two full-time employees whose basic salaries are set for the same month. -/
structure Pair where
  first : Employee
  second : Employee
  /-- base times point (čl. 5, 6 st. 1), one for all -/
  base : Nat
  /-- 70 % of the average net salary in the Federation (čl. 6 st. 2, 3), in hundredths of the unit of `base` -/
  floor : Nat
  deriving Repr

/-- What the decisions of the heads (čl. 50 st. 2) set for the two. -/
structure Pay where
  /-- the amount before the seniority increase, in hundredths of the unit of `base` -/
  product₁ : Nat
  product₂ : Nat
  /-- the amount after it, in thousandths of the unit of the product -/
  total₁ : Nat
  total₂ : Nat

/-- What 'osnovna plaća' means in čl. 3 tač. a. -/
inductive Reading where
  /-- the amount that belongs to the post, before the seniority increase (taken; BIH-1305) -/
  | postAmount
  /-- the amount after the increase -/
  | withSeniority

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- Čl. 47 st. 1: coefficients of the primary schools, in hundredths, for the posts modelled. -/
def primary : Post → Degree → Option Nat
  | .deputyHead, .vii1 => some 440
  | .deputyHead, .vi1 => some 390
  | .librarian, .vi1 => some 380
  | .secretary, .vi1 => some 380
  | .inspector, _ => none
  | _, .vii1 => some 430
  | _, .vi1 => none

/-- Čl. 48 st. 1: coefficients of the secondary schools. -/
def secondary : Post → Degree → Option Nat
  | .deputyHead, .vii1 => some 460
  | .librarian, .vi1 => some 380
  | .secretary, .vi1 => some 380
  | .inspector, _ => none
  | _, .vii1 => some 440
  | _, .vi1 => none

/-- The increase in thousandths: 0,5 % for each started year, at most 20 % (čl. 6 st. 1). -/
def increase (years : Nat) : Nat := min (5 * years) 200

/-- Čl. 3 tač. a (quoted above).

Conditions encoded: employees of the cantonal bodies and of the primary and secondary schools (every `Workplace`); the same
post; the same kind and level of qualification ('po vrsti i stupnju stručne spreme'). Compliant: the same basic salary. -/
def equalPay (r : Reading) : Norm Pair Pay :=
  { source := src "čl. 3 tač. a"
    enacted := 20260618
    scope := fun s => s.first.post = s.second.post ∧ s.first.degree = s.second.degree ∧
      s.first.field = s.second.field
    deontic := .duty fun _ p => match r with
      | .postAmount => p.product₁ = p.product₂
      | .withSeniority => p.total₁ = p.total₂ }

/-- Čl. 6 st. 3: "Ako množenjem utvrđene osnovice i boda za obračun plaće i pripadajućeg koeficijenta platnog razreda osnovna
plaća iznosi manje od 70% prosječne neto plaće iz stavka (2) ovoga članka, korisniku proračuna će se isplatiti plaća u
navedenom postotku." -/
def belowFloor : Exception Pair :=
  { source := src "čl. 6 st. 3"
    holds := fun s => ∃ k₁ k₂, primary s.first.post s.first.degree = some k₁ ∧
      secondary s.second.post s.second.degree = some k₂ ∧ (s.base * k₁ < s.floor ∨ s.base * k₂ < s.floor) }

/-- Čl. 47 st. 1 and 48 st. 1 with čl. 6 st. 1 (quoted above).

Conditions encoded: the first employee works in a primary school on a post of its table, the second in a secondary school on
a post of its table. Exception: the floor. Compliant: each basic salary is base times point times the coefficient of the
employee's own table, raised for seniority. -/
def tables : Norm Pair Pay :=
  { source := src "čl. 47 st. 1, čl. 48 st. 1, čl. 6 st. 1"
    enacted := 20260618
    scope := fun s => s.first.workplace = .primarySchool ∧ s.second.workplace = .secondarySchool ∧
      (primary s.first.post s.first.degree).isSome = true ∧ (secondary s.second.post s.second.degree).isSome = true
    exceptions := [belowFloor]
    deontic := .duty fun s p =>
      some p.product₁ = (primary s.first.post s.first.degree).map (s.base * ·) ∧
      some p.product₂ = (secondary s.second.post s.second.degree).map (s.base * ·) ∧
      p.total₁ = p.product₁ * (1000 + increase s.first.years) ∧
      p.total₂ = p.product₂ * (1000 + increase s.second.years) }

/-- A librarian with a degree of level VII/1 in the first started year of service. -/
def librarianIn (w : Workplace) : Employee := { workplace := w, post := .librarian, degree := .vii1, field := 1, years := 1 }

/-- Witness: two such librarians, one in a primary and one in a secondary school. The base is the 680 of the 2026 budget
execution law; the floor is an example below both products. -/
def witness : Pair :=
  { first := librarianIn .primarySchool, second := librarianIn .secondarySchool, base := 680, floor := 120000 }

theorem collide (r : Reading) : Collide (equalPay r) tables witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [tables, List.mem_singleton] at he
    subst he
    rintro ⟨k₁, k₂, h₁, h₂, h⟩
    have e₁ : 430 = k₁ := Option.some.inj h₁
    have e₂ : 440 = k₂ := Option.some.inj h₂
    subst e₁ e₂
    revert h
    decide
  · intro p ⟨h, h₁, h₂, h₃, h₄⟩
    have h₁ : p.product₁ = 680 * 430 := Option.some.inj h₁
    have h₂ : p.product₂ = 680 * 440 := Option.some.inj h₂
    have h₃ : p.total₁ = p.product₁ * 1005 := h₃
    have h₄ : p.total₂ = p.product₂ * 1005 := h₄
    cases r with
    | postAmount =>
      have h : p.product₁ = p.product₂ := h
      omega
    | withSeniority =>
      have h : p.total₁ = p.total₂ := h
      omega

/-- Two inspectors of cantonal bodies: compared by čl. 3 tač. a, in neither school table. -/
def inspectors : Pair :=
  { witness with
    first := { workplace := .stateBody, post := .inspector, degree := .vii1, field := 1, years := 1 }
    second := { workplace := .stateBody, post := .inspector, degree := .vii1, field := 1, years := 1 } }

/-- A secretary of a primary and a librarian of a secondary school: in the tables, not compared by čl. 3 tač. a. -/
def differentPosts : Pair :=
  { witness with first := { librarianIn .primarySchool with post := .secretary } }

theorem unsettled (r : Reading) : ¬ Settled (equalPay r) tables ∧ ¬ Settled tables (equalPay r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := inspectors) ⟨rfl, rfl, rfl⟩ (fun h => nomatch h.1))
    (not_moreSpecific_of (t := differentPosts) ⟨rfl, rfl, rfl, rfl⟩ (fun h => nomatch h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: two librarians with the same degree work one in a primary, one in a secondary school. They have the
same post and kind and level of qualification, so čl. 3 tač. a gives them the same basic salary; čl. 47 multiplies the common base by
4,30 and čl. 48 by 4,40. No pair of decisions honours both, and no rule of priority decides. -/
theorem conflict : GenuineConflict (equalPay .postAmount) tables :=
  ⟨witness, collide _, unsettled _⟩

/-- The same if 'osnovna plaća' in čl. 3 tač. a is the amount after the seniority increase: the two have equal seniority. -/
theorem conflict_with_seniority : GenuineConflict (equalPay .withSeniority) tables :=
  ⟨witness, collide _, unsettled _⟩

/-- Control: for the posts at level VI/1 that both tables have, the coefficients are equal, and nothing collides. -/
theorem same_at_vi1 : primary .librarian .vi1 = secondary .librarian .vi1 ∧
    primary .secretary .vi1 = secondary .secretary .vi1 := ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1304
