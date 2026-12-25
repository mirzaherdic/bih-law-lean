import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1809: term of the deputies of the Assembly of Hercegovačko-neretvanski kanton: two years (Ustav HNK čl. 24) vs four years (Ustav Federacije BiH čl. V.5 st. 2; Izborni zakon BiH čl. 1.3a st. 2, 13.11)

Formalized in MH-1334.

* Ustav HNK čl. 24: 'Poslanici u Skupštini imaju dvogodišnji mandat.'
* Ustav FBiH čl. V.5 st. 2: 'Poslanici u zakonodavnom tijelu kantona imaju mandat četiri godine.'
* Izborni zakon BiH čl. 1.3a st. 2: 'Mandat članova predstavničkih tijela izabranih na redovnim izborima traje četiri godine i teče od dana
  objavljivanja rezultata izbora u Službenom glasniku BiH.' Čl. 13.11: 'Mandat … kantonalne skupštine traje četiri (4) godine.'

Text of the cantonal Constitution: the Assembly's retyped copy with the amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a deputy at a given number of months from the publication of the results. Conduct: whether the deputy sits as one.
* A term is read both ways: the deputy holds the seat while it runs and no longer by it once it has run out.
* **Start.** Only the state law names it. Neither Constitution does; both terms are counted here from the publication. The Assembly meets
  within ten days of it (HNK čl. 28, FBiH čl. V.5 st. 6), so another start moves the end by days, not by the two years between them.
* **Early end** (resignation and the other grounds of Izborni zakon čl. 1.10; dissolution, Ustav HNK čl. 38 st. 4, 5) is an exception to all
  three norms: each fixes the time for which a deputy is elected, which such an event cuts short.
* Early elections (Izborni zakon čl. 14.3 st. 4: the rest of the current term) are outside the state norm, which speaks of regular ones.
* Orders differ and no text yields (`unsettled_of_order_ne`); that cantonal constitutions must accord with the federal one (čl. V.4) names
  the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih1809

/-- A deputy of the canton's Assembly on a given day. -/
structure Seat where
  /-- Elected at regular elections ('izabranih na redovnim izborima'). -/
  regular : Bool
  /-- Whole months since the results were published. -/
  months : Nat
  /-- One of the grounds of Izborni zakon čl. 1.10 has ended the mandate. -/
  endedEarly : Bool
  /-- The Assembly has been dissolved (Ustav HNK čl. 38 st. 4, 5). -/
  dissolved : Bool
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04", article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- Izborni zakon čl. 1.10: 'prestaje mandat prije isteka vremena na koje je izabran'. -/
def earlyEnd : Exception Seat :=
  { source := election "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

/-- Ustav HNK čl. 38 st. 4, 5: the governor dissolves the Assembly. -/
def dissolution : Exception Seat :=
  { source := cantonal "čl. 38 st. 4", holds := fun s => s.dissolved = true }

/-- The deputy sits exactly while a term of `n` months runs. -/
def term (n : Nat) : Deontic Seat Bool :=
  .duty fun s sits => (sits = true ↔ s.months < n)

/-- Ustav HNK čl. 24 (quoted above). No condition beyond being a deputy of the Assembly. Compliant: the seat is held for 24 months. -/
def twoYears : Norm Seat Bool :=
  { source := cantonal "čl. 24"
    scope := fun _ => True
    exceptions := [earlyEnd, dissolution]
    deontic := term 24 }

/-- Ustav FBiH čl. V.5 st. 2 (quoted above). No condition beyond being a deputy of a canton's legislature. Compliant: 48 months. -/
def fourYears : Norm Seat Bool :=
  { source := federal "čl. V.5 st. 2"
    scope := fun _ => True
    exceptions := [earlyEnd, dissolution]
    deontic := term 48 }

/-- Izborni zakon čl. 1.3a st. 2 with čl. 13.11 (quoted above). Condition encoded: regular elections. Compliant: 48 months. -/
def fourYearsState : Norm Seat Bool :=
  { source := election "čl. 1.3a st. 2"
    scope := fun s => s.regular = true
    exceptions := [earlyEnd, dissolution]
    deontic := term 48 }

theorem applies_of {n : Norm Seat Bool} {s : Seat} (hx : n.exceptions = [earlyEnd, dissolution]) (h : n.scope s)
    (he : s.endedEarly = false) (hd : s.dissolved = false) : n.applies s := by
  refine ⟨h, ?_⟩
  rw [hx]
  intro x hm
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl
  · simp [earlyEnd, he]
  · simp [dissolution, hd]

/-- The two terms clash in every month of the third and fourth year. -/
theorem terms_clash (s : Seat) (h1 : 24 ≤ s.months) (h2 : s.months < 48) : Deontic.Clash (term 24) (term 48) s :=
  fun _ ⟨ha, hb⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (ha.1 (hb.2 h2)) h1)

/-- Witness: a deputy elected at regular elections, three years after the results; nothing has ended the mandate early. -/
def thirdYear : Seat := { regular := true, months := 36, endedEarly := false, dissolved := false }

/-- Under čl. 24 the term ran out a year ago; under čl. V.5 st. 2 it runs for another year. -/
theorem conflict : GenuineConflict twoYears fourYears :=
  ⟨thirdYear, ⟨applies_of rfl trivial rfl rfl, applies_of rfl trivial rfl rfl, terms_clash _ (by decide) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same deputy under the state election law. -/
theorem conflict_state : GenuineConflict twoYears fourYearsState :=
  ⟨thirdYear, ⟨applies_of rfl trivial rfl rfl, applies_of rfl rfl rfl rfl, terms_clash _ (by decide) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in the first two years nothing collides. -/
theorem no_collision_first_two_years (s : Seat) (h : s.months < 24) : ¬ Collide twoYears fourYears s :=
  fun ⟨_, _, hc⟩ => hc true ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => Nat.lt_trans h (by decide), fun _ => rfl⟩⟩

/-- Control: nor for a deputy whose mandate has ended early. -/
theorem no_collision_ended_early (s : Seat) (h : s.endedEarly = true) : ¬ Collide twoYears fourYears s :=
  not_collide_of_defeated_left ⟨earlyEnd, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1809
