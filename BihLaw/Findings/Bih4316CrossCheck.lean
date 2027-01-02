import BihLaw.Defeasible

/-!
# BIH-4316, cross-check (MH-3959)

Second formalization, written without reading `BihLaw.Findings.Bih4316` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/`.

KZ = Zakon o zaštiti obitelji s djecom (Županija Posavska, 9/26); ZR = Zakon o radu (FBiH).

* KZ čl. 24 st. 1: a woman in an employment relationship whose child is stillborn or dies "prije isteka porodiljnog dopusta" has maternity leave for the
  time she needs to recover on a doctor's finding; st. 2: the right "ne može trajati kraće od 45 dana od dana poroda, odnosno od dana smrti
  djeteta, niti dulje od jedne godine od dana poroda"; st. 3: pay for that time.
* ZR čl. 66: in the same cases she may prolong the leave for as long as the doctor finds necessary, "a najmanje 45 dana od porođaja odnosno od smrti
  djeteta, za koje vrijeme joj pripadaju sva prava po osnovu porođajnog odsustva". No maximum.
* ZR čl. 62 st. 1, 2: the leave lasts one year without a break and may begin 28 days before the expected birth.

**Who gives way?**
* KZ čl. 20 st. 3 ("trajanje porodiljnog dopusta, određuje se u skladu s propisima o radu") would leave the maximum of čl. 24 st. 2 no case, since ZR
  čl. 66 governs all of its cases. It is therefore not read as taking čl. 24 st. 2 out (`docs/method/conflicts.md`, "A law that refers a matter to
  another law").
* ZR čl. 1 gives way where "drugim zakonom … nije drugačije određeno". Whether a cantonal law on families is such a law is not written. ZR says "propis kantona"
  where it means the cantons' rules (čl. 63 st. 1), and KZ čl. 24 st. 2 itself orders the 45 days, so it does not clearly determine them otherwise. The pair
  is proved without the clause; `settled_if_labour_law_yields` is the other reading.
* The finding does not hang on that: `conflict_within_sentence` proves that the two halves of KZ čl. 24 st. 2 collide in the same case,
  with no other act involved.
-/

namespace BihLaw.Findings.Bih4316CrossCheck

open BihLaw

/-- Loss of a child by a woman in employment. Days are counted from the birth (day 0); the year after it ends on day 365. -/
structure Loss where
  /-- in an employment relationship governed by ZR -/
  employed : Bool
  /-- a director: ZR čl. 27 st. 4 keeps chapters IV to VII, čl. 66 among them, from directors -/
  director : Bool
  /-- KZ čl. 19, 20: residence, citizenship, six months of work and insurance in the canton -/
  cantonalBeneficiary : Bool
  stillborn : Bool
  /-- the day of death; 0 for a stillborn child -/
  deathDay : Nat
  /-- the last day of the ordinary leave -/
  leaveEnd : Nat
  /-- days of recovery the doctor finds necessary, from the birth or the death -/
  recovery : Nat

/-- "rodi mrtvo dijete ili … dijete umre prije isteka porodiljnog dopusta" -/
def Lost (l : Loss) : Prop := (l.stillborn = true ∧ l.deathDay = 0) ∨ (l.stillborn = false ∧ l.deathDay < l.leaveEnd)

def canton (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Posavske 9/26", article }

def labour (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- KZ čl. 24 st. 2, second half: the leave (conduct: its last day) ends one year after the birth at the latest. -/
def ceiling : Norm Loss Nat :=
  { source := canton "čl. 24 st. 2",
    enacted := 20260723,
    scope := fun l => l.employed = true ∧ l.cantonalBeneficiary = true ∧ Lost l,
    deontic := .duty fun _ last => last ≤ 365 }

/-- KZ čl. 24 st. 1 and st. 2, first half: as long as the doctor finds, and at least 45 days from the birth or the death. -/
def cantonalFloor : Norm Loss Nat :=
  { source := canton "čl. 24 st. 1, 2",
    enacted := 20260723,
    scope := fun l => l.employed = true ∧ l.cantonalBeneficiary = true ∧ Lost l,
    deontic := .duty fun l last => l.deathDay + l.recovery ≤ last ∧ l.deathDay + 45 ≤ last }

/-- ZR čl. 66: the employer has to let her stay on leave for the time found necessary and at least 45 days. -/
def labourFloor : Norm Loss Nat :=
  { source := labour "čl. 66",
    enacted := 20160414,
    scope := fun l => l.employed = true ∧ l.director = false ∧ Lost l,
    deontic := .duty fun l last => l.deathDay + l.recovery ≤ last ∧ l.deathDay + 45 ≤ last }

/-- A child born on 15 August 2026 dies on 10 July 2027 (day 329), before the leave of one year ends; the doctor finds 30 days necessary, so only the
minimum of 45 days matters: it runs to day 374. -/
def witness : Loss := ⟨true, false, true, false, 329, 365, 30⟩

theorem lost : Lost witness := Or.inr ⟨rfl, by decide⟩

theorem collide : Collide ceiling labourFloor witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, lost⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, lost⟩, ?_⟩
  intro last ⟨h1, _, h2⟩
  simp only [witness] at h2
  omega

/-- No last day of leave keeps both: at most day 365, at least day 374. Two legal orders; no clause read as giving way. -/
theorem conflict : GenuineConflict ceiling labourFloor :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The two halves of KZ čl. 24 st. 2 collide in the same case; same conditions, one sentence, no word on which prevails. -/
theorem conflict_within_sentence : GenuineConflict ceiling cantonalFloor := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, lost⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, lost⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro last ⟨h1, _, h2⟩
  simp only [witness] at h2
  omega

/-! ## Controls -/

/-- A death with at least 45 days left in the year, and a recovery that fits: nothing collides. -/
theorem no_collision_if_early (l : Loss) (h : l.deathDay + 45 ≤ 365) (hr : l.deathDay + l.recovery ≤ 365) :
    ¬ Collide ceiling labourFloor l := by
  intro ⟨_, _, hc⟩
  exact hc 365 ⟨Nat.le_refl _, hr, h⟩

/-- ZR čl. 66 if čl. 1 made it give way to a cantonal law on families. -/
def labourFloorYielding : Norm Loss Nat :=
  { labourFloor with yields := fun src => src.act = "Zakon o zaštiti obitelji s djecom" }

/-- On that reading the cantonal maximum is settled over ZR; `conflict_within_sentence` stays. -/
theorem settled_if_labour_law_yields : Settled ceiling labourFloorYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, labourFloorYielding, labourFloor, ceiling, labour, canton])
  | posterior => exact absurd hp.1 (by simp [SameOrder, labourFloorYielding, labourFloor, ceiling, labour, canton])
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, labourFloorYielding, labourFloor, ceiling, labour, canton])
    · exact absurd h.1 (by simp [labourFloorYielding, labourFloor, labour])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4316CrossCheck
