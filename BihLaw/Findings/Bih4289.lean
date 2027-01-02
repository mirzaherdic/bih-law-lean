import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4289: late request for the allowance for a third child: from the month of the request (čl. 107 st. 2) against from the next month (čl. 101b st. 2)

Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (9/26 consolidated, 13/26 applied by the project). Formalized in MH-3738.

* Čl. 107 st. 1: 'Za ostvarivanje prava iz člana 93. i 100. do 103. ovog Zakona stranka podnosi zahtjev u roku od 60 dana od dana poroda.'
* St. 2: 'Ukoliko stranka podnese zahtjev po isteku ovog roka, pravo joj teče od prvog dana mjeseca u kojem je zahtjev podnesen.'
* St. 3: 'Izuzetno, ukoliko je podnosilac zahtjeva samohrana majka ili majka koja se porodila putem carskog reza, može joj se priznati pravo od dana poroda, samo ukoliko podnese zahtjev najkasnije u narednih 15 dana …'
* Čl. 101a st. 1: 'Pravo na novčanu naknadu za treće i svako sljedeće dijete u porodici ostvaruje se za svako dijete starosti do 6 godina.' St. 2: '… porodici koja ima prebivalište u Kantonu najmanje šest mjeseci prije podnošenja zahtjeva …'
* Čl. 101b st. 2: 'Pravo na dodatak za treće i svako sljedeće dijete u porodici korisniku pripada od prvog dana narednog mjeseca po podnošenju zahtjeva za ostvarivanje prava.'

Čl. 101a to 101d were inserted by 13/26 čl. 5, which put them after čl. 101, inside the range '100. do 103.', renamed the sub-title above čl. 107 and left the range as it was. They apply from 1 September 2026 (13/26 čl. 8).

**Does čl. 101b settle the pair?** Not by the rules on priority. Both articles are of one act, so the later amendment alone decides nothing. Čl. 107 st. 2 has late requests for several rights, čl. 101b every request for one right: the conditions
cross. The readings that remove the collision are proved as controls, and no words choose one:
* the range means only the articles that stood in it before 13/26 (`apart_if_old_range`);
* čl. 101b is the allowance's own, complete rule on the request and an exception of čl. 107 (`no_conflict_if_own_rule`). For it speak the 60 days 'od dana poroda', which fit a right that lasts six years badly;
* čl. 101b prevails as the later rule, were the amending law compared as an act of its own (`settled_if_later_act`);
* the other way, čl. 107 st. 2 compared for this right alone is the narrower rule and prevails (`settled_if_right_alone`).

Modelling choices. Conduct: the month from whose first day the right runs, on the count of the month of the request.
-/

namespace BihLaw.Findings.Bih4289

open BihLaw BihLaw.Patterns

/-- The rights of čl. 93 and 100 to 103 that are claimed by request. -/
inductive Right where
  | wage93 | stillbirth100 | thirdChild101a | equipment102 | food103
  deriving DecidableEq, Repr

structure Request where
  right : Right
  /-- the other conditions of the right claimed are met -/
  otherConditions : Bool
  /-- which child of the family it is -/
  childNumber : Nat
  /-- age of the child in completed years -/
  age : Nat
  /-- months of residence in the canton before the request -/
  residence : Nat
  /-- days from the birth to the request -/
  days : Nat
  /-- the month of the request, counted from any start -/
  month : Nat
  /-- 'samohrana majka ili majka koja se porodila putem carskog reza' (čl. 107 st. 3) -/
  singleOrCaesarean : Bool
  deriving DecidableEq, Repr

/-- The right claimed exists; for the allowance with the conditions of čl. 101a. -/
def Entitled (s : Request) : Prop :=
  s.otherConditions = true ∧ (s.right = .thirdChild101a → 3 ≤ s.childNumber ∧ s.age < 6 ∧ 6 ≤ s.residence)

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := article }

/-- Čl. 107 st. 3: a single mother, or one who gave birth by caesarean, who asks in the next 15 days. -/
def st3 : Exception Request := ⟨src "čl. 107 st. 3", fun s => s.singleOrCaesarean = true ∧ s.days ≤ 75⟩

/-- Čl. 107 st. 2. Conditions: a right of the range `inRange` (st. 1), and a request after the 60 days from the birth. Exception: st. 3. The right runs from the first day of the month of the request. -/
def late (inRange : Right → Prop) : Norm Request Nat :=
  { source := src "čl. 107 st. 2"
    scope := fun s => Entitled s ∧ inRange s.right ∧ 60 < s.days
    exceptions := [st3]
    deontic := .duty fun s c => c = s.month }

/-- 'iz člana 93. i 100. do 103.' as printed: every article between 100 and 103. -/
def printedRange : Right → Prop := fun _ => True

/-- Čl. 101b st. 2 (conditions of čl. 101a). The allowance runs from the first day of the month after the request. -/
def nextMonth : Norm Request Nat :=
  { source := src "čl. 101b st. 2"
    scope := fun s => Entitled s ∧ s.right = .thirdChild101a
    deontic := .duty fun s c => c = s.month + 1 }

/-- A third child born on 5 September 2026; the family, long resident in the canton, asks on 20 November 2026, 76 days later. Month 11. -/
def witness : Request :=
  { right := .thirdChild101a, otherConditions := true, childNumber := 3, age := 0, residence := 120, days := 76, month := 11
    singleOrCaesarean := false }

theorem witness_entitled : Entitled witness := ⟨rfl, fun _ => by decide⟩

theorem late_witness (r : Right → Prop) (h : r .thirdChild101a) : (late r).applies witness := by
  refine ⟨⟨witness_entitled, h, by decide⟩, ?_⟩
  intro e he hs
  simp only [late, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion hs.1

theorem clash (s : Request) : Deontic.Clash (late printedRange).deontic nextMonth.deontic s := by
  intro c ⟨h₁, h₂⟩
  have a : c = s.month := h₁
  have b : c = s.month + 1 := h₂
  omega

theorem collide : Collide (late printedRange) nextMonth witness :=
  ⟨late_witness _ trivial, Norm.applies_of_no_exceptions rfl ⟨witness_entitled, rfl⟩, clash _⟩

/-- The witness in words: the request for a third child comes 76 days after the birth. The allowance is a right of the range '100. do 103.' and the 60 days are over, so it runs from 1 November; čl. 101b has it run from 1 December. One act, conditions that
cross (late equipment aid only under čl. 107, a timely request for the allowance only under čl. 101b), no clause on priority. -/
theorem conflict : GenuineConflict (late printedRange) nextMonth :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with right := .equipment102 }) (t₂ := { witness with days := 30 })
    ⟨⟨rfl, fun h => by cases h⟩, trivial, by decide⟩ (fun h => by cases h.2)
    ⟨⟨rfl, fun _ => by decide⟩, rfl⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- A request within the 60 days: čl. 107 st. 2 says nothing. -/
theorem nothing_if_in_time (s : Request) (h : s.days ≤ 60) : ¬ Collide (late printedRange) nextMonth s := by
  intro hc
  have : 60 < s.days := hc.1.1.2.2
  omega

/-- The range read as the articles that stood in it before 13/26. -/
theorem apart_if_old_range : ¬ GenuineConflict (late (· ≠ .thirdChild101a)) nextMonth :=
  not_genuine_of_no_collide fun _ h => h.1.1.2.1 h.2.1.1.2

/-- Čl. 101b as the allowance's own rule, which takes it out of čl. 107. -/
def lateBesideOwnRule : Norm Request Nat :=
  { late printedRange with exceptions := [st3, ⟨src "čl. 101b", fun s => s.right = .thirdChild101a⟩] }

theorem no_conflict_if_own_rule : ¬ GenuineConflict lateBesideOwnRule nextMonth :=
  not_genuine_of_no_collide fun _ h =>
    h.1.2 ⟨src "čl. 101b", fun s => s.right = .thirdChild101a⟩ (List.Mem.tail _ (List.Mem.head _)) h.2.1.1.2

/-- Čl. 107 st. 2 compared for the allowance alone: late requests are some of the requests, so it is the narrower rule and prevails. -/
theorem settled_if_right_alone : Settled (late (· = .thirdChild101a)) nextMonth :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { witness with days := 30 }, ⟨⟨rfl, fun _ => by decide⟩, rfl⟩, fun h => absurd h.2.2 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 101b st. 2 dated and named as a rule of the amending law (in force 30 May 2026), against čl. 107 dated no later than the last earlier amendment (15/25, 20 June 2025). The method does not order one act's articles so. -/
def ofAmendingLaw : Norm Request Nat :=
  { nextMonth with source := { src "čl. 5" with act := "Zakon o izmjenama i dopunama, 13/26" }, enacted := 20260530 }

def lateDated : Norm Request Nat := { late printedRange with enacted := 20250620 }

theorem settled_if_later_act : Settled ofAmendingLaw lateDated := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := lateDated) (b := ofAmendingLaw) (t := { witness with right := .equipment102 })
      ⟨⟨rfl, fun h => by cases h⟩, trivial, by decide⟩ (fun h => by cases h.2) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih4289
