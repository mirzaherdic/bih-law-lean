import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4252, cross-check (MH-3948)

Second formalization, written without reading `BihLaw.Findings.Bih4252` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal decree** (Službene novine Kantona Sarajevo 25/19, 19/22) čl. 31 st. 3: "Kada je prekršajni nalog uručen putem pošte,
smatrat će se da je dostavljanje izvršeno po isteku pet radnih dana nakon što ga je Ured predao na poštu."

**Federal law.**

* Zakon o prekršajima (63/14, 19/25) čl. 56 st. 2: the order is served in person or by post; the article no longer says when it
  counts as served. Until 22. 3. 2025 its st. 3 had the same presumption, which the Constitutional Court of BiH held not in
  conformity with the Constitution (U-18/22; corpus notes on the act). Čl. 18 st. 2: unless this law provides otherwise,
  "Glava XIV. pod nazivom 'Dostavljanje pismena'" of the Zakon o krivičnom postupku applies. Čl. 55 st. 1 tač. 12: the eight days
  run "od dana uručenja". Čl. 113 st. 2: this law applies where others are contrary to it.
* Zakon o krivičnom postupku čl. 184 st. 1: writings are delivered in person; if the addressee is not found, they may be handed to
  an adult of the household, a neighbour who agrees, or a colleague. Čl. 186 st. 1: "Potvrdu o izvršenom dostavljanju
  (dostavnicu) potpisuju primatelj i dostavljač. Primatelj će na dostavnici sam naznačiti dan prijema." Čl. 187: a refused writing
  is left at the flat or workplace, "Time je dostavljanje izvršeno."

*Readings.*

* Čl. 31 st. 3 is a presumption that can be disproved: written as an exception, so the norms meet only where the later day is not
  proved (the claim's case). If nothing could disprove it, they would meet more often: `collide_if_irrebuttable`.
* Under the federal rules delivery is the handing over, and the body has to show it by the receipt. That the addressee has not
  proved a later day makes no earlier day one of delivery.
* Zakon o prekršajima čl. 3 tač. 8 says how a writing is posted (registered, to the registered address), not when it is delivered.
* Čl. 93 st. 2 (the accused proves that the order was not served) is about restoring a missed time limit, no rule on the day of
  delivery.
* Decree čl. 26 has the Office proceed under the Zakon o prekršajima. Read as setting aside čl. 31 st. 3 it would empty that
  paragraph, so it is not read so; `no_collision_if_reference` is the other reading.

*After the comparison with the first module (MH-3948).* One condition was added here that the blind version (the commit before) did not
have: none of the chapter's own presumptions for a letter that could not be handed over (ZKP čl. 183, 185 st. 3, 4) applies. It does not
change the result.
-/

namespace BihLaw.Findings.Bih4252CrossCheck

open BihLaw

/-- Days are counted in working days from a common start. -/
structure Situation where
  /-- a misdemeanour order of the Office for a breach of the cantonal law -/
  orderOfOffice : Bool
  /-- sent by registered post to the address in the register -/
  byPost : Bool
  /-- the calendar day of posting, `YYYYMMDD` (the federal text of 19/25 applies from 22. 3. 2025) -/
  calendarDay : Nat
  posted : Nat
  /-- the day on which the Office asks whether the order is delivered -/
  asked : Nat
  /-- the day it was handed over as čl. 184 allows, or left after a refusal (čl. 187); `none`: not yet -/
  handedOver : Option Nat
  /-- a presumption of the chapter itself applies: a notice left (čl. 183), the notice board (čl. 185 st. 3, 4) -/
  chapterPresumption : Bool
  /-- the accused has proved that it came on another day than the presumed one, or not at all -/
  disproved : Bool
  deriving Repr, DecidableEq

/-- The day the Office takes as the day of delivery, from which the eight days run; `none`: not delivered. -/
abbrev Conduct := Option Nat

def decree (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca \
      javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 25/19, 19/22", article := article }

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- The presumption can be disproved. -/
def disproof : Exception Situation :=
  { source := decree "čl. 31 st. 3 (\"smatrat će se\")", holds := fun s => s.disproved = true }

/-- "smatrat će se da je dostavljanje izvršeno po isteku pet radnih dana nakon što ga je Ured predao na poštu". -/
def deemed : Norm Situation Conduct :=
  { source := decree "čl. 31 st. 3",
    enacted := 20190628,
    scope := fun s => s.orderOfOffice = true ∧ s.byPost = true ∧ 20190628 ≤ s.calendarDay ∧ s.posted + 5 ≤ s.asked,
    exceptions := [disproof],
    deontic := .duty fun s c => c = some (s.posted + 5) }

/-- Delivery is the handing over, on the day written on the receipt (ZKP čl. 184 st. 1, 186 st. 1, 187, through čl. 18 st. 2). -/
def handing : Norm Situation Conduct :=
  { source := zp "čl. 18 st. 2, čl. 55 st. 1 tač. 12, čl. 113 st. 2, with Zakon o krivičnom postupku čl. 184 st. 1, 186 st. 1",
    enacted := 20250322,
    scope := fun s => s.orderOfOffice = true ∧ s.byPost = true ∧ 20250322 ≤ s.calendarDay ∧ s.chapterPresumption = false,
    overrides := fun src => src.rank = .law,
    deontic := .duty fun s c => c = s.handedOver }

theorem collide_of (s : Situation) (ho : s.orderOfOffice = true) (hp : s.byPost = true)
    (hc : 20250322 ≤ s.calendarDay) (ha : s.posted + 5 ≤ s.asked) (hd : s.disproved = false)
    (hn : s.chapterPresumption = false)
    (hh : s.handedOver ≠ some (s.posted + 5)) : Collide deemed handing s := by
  refine ⟨⟨⟨ho, hp, by omega, ha⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hp, hc, hn⟩, ?_⟩
  · intro e he
    simp only [deemed, List.mem_singleton] at he
    subst he
    simp [disproof, hd]
  · intro c ⟨h1, h2⟩
    have h1' : c = some (s.posted + 5) := h1
    have h2' : c = s.handedOver := h2
    exact hh (h2'.symm.trans h1')

theorem unsettled : ¬ Settled deemed handing ∧ ¬ Settled handing deemed :=
  unsettled_of_order_ne (by simp [deemed, handing, decree, zp]) (fun h => h) (fun h => h)

/-- Posted on working day 0, handed over on working day 9, looked at on working day 15. -/
def witness : Situation :=
  { orderOfOffice := true, byPost := true, calendarDay := 20260302, posted := 0, asked := 15,
    handedOver := some 9, chapterPresumption := false, disproved := false }

/-- The witness: the Office posts an order on 2 March 2026; the official gets it on the ninth working day and has not proved that.
Under the decree it counts as delivered on the fifth working day, and the eight days run from then; under the federal law it is
delivered on the ninth. -/
theorem conflict : GenuineConflict deemed handing :=
  ⟨witness, collide_of witness rfl rfl (by decide) (by decide) rfl rfl (by decide), unsettled⟩

/-- So also where the order has not been handed over at all. -/
theorem collide_never_received : Collide deemed handing { witness with handedOver := none } :=
  collide_of _ rfl rfl (by decide) (by decide) rfl rfl (by decide)

/-- Control: once the day is proved, nothing collides. -/
theorem no_collision_if_disproved (s : Situation) (h : s.disproved = true) : ¬ Collide deemed handing s :=
  fun hc => hc.1.2 disproof (List.mem_singleton.2 rfl) h

/-- Control: nor before 22. 3. 2025. -/
theorem no_collision_before (s : Situation) (h : s.calendarDay < 20250322) : ¬ Collide deemed handing s := by
  intro hc
  have : 20250322 ≤ s.calendarDay := hc.2.1.1.2.2.1
  omega

/-- Control: the presumption as a fixed rule that no proof removes. -/
def deemedFixed : Norm Situation Conduct := { deemed with exceptions := [] }

theorem collide_if_irrebuttable : Collide deemedFixed handing { witness with disproved := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show true = true ∧ true = true ∧ 20190628 ≤ 20260302 ∧ 0 + 5 ≤ 15
    decide
  · show true = true ∧ true = true ∧ 20250322 ≤ 20260302 ∧ false = false
    decide
  · intro c ⟨h1, h2⟩
    have h1' : c = some (0 + 5) := h1
    have h2' : c = some 9 := h2
    rw [h1'] at h2'
    exact absurd h2' (by decide)

/-- Control: decree čl. 26 read as putting the federal rules in the place of čl. 31 st. 3. -/
def deemedWithReference : Norm Situation Conduct :=
  { deemed with exceptions := [{ source := decree "čl. 26", holds := fun s => handing.applies s }] }

theorem no_collision_if_reference (s : Situation) : ¬ Collide deemedWithReference handing s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1

end BihLaw.Findings.Bih4252CrossCheck
