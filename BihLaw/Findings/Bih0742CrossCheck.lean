import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0742, cross-check (MH-1125)

Second formalization, written without reading `BihLaw.Findings.Bih0742` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the text in
`corpus/canton-bosansko-podrinjski/zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde/`.

**Text.** čl. 112 st. 1: "Policijski službenik ima pravo na najmanje 20, a najviše 36 radnih dana plaćenog godišnjeg
odmora." St. 2: the length "utvrđuje se na način da se polazni osnov godišnjeg odmora (najmanji broj radnih dana) iz
stava 1.ovog člana uvećava prema sljedećim osovama i mjerilima": a) to d) education (4, 3, 2, 1 days), "e) za
ostvareni radni staž od 3 do 5 godina 2 radna dana", "f) za ostvareni radni staž od 5 do 7 godina 4 radna dana", g) to
l) the later bands, m) to o) three days each for RVI and work invalids, holders of the highest war decorations and
mothers of children up to seven.

**Readings.**

* "od 3 do 5 godina" contains both ends, and so does "od 5 do 7 godina": nothing in the article leaves one out. If "do"
  excluded its number there would be no overlap; the article does not say so.
* Service is counted exactly, in whole years and the days beyond them, so the upper end "do 5 godina" holds only on the
  day five years are complete. This is the narrowest overlap. If only completed years counted, it would last a year
  (`completed_years_collide`).
* e) to l) are steps of one criterion, as a) to d) are: an officer gets one of them, not the sum of two.
* The conduct is the total leave fixed for the year (st. 6), so the ceiling of st. 1 is part of both duties: a
  difference the ceiling swallowed would be no conflict. For five years it never does (`collide_of`).
* čl. 108 brings in the labour law only where this law does not provide otherwise; čl. 112 does.

**Priority.** One act, no clause on priority, and the bands cross: no rule decides.
-/

namespace BihLaw.Findings.Bih0742CrossCheck

open BihLaw

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
    article }

/-- čl. 112 st. 2 tač. a–d. -/
inductive Education where
  | vss
  | vsOrVkv
  | sssOrKv
  | other
  deriving Repr, DecidableEq

def Education.days : Education → Nat
  | .vss => 4
  | .vsOrVkv => 3
  | .sssOrKv => 2
  | .other => 1

/-- A police officer (čl. 2) whose annual leave is being fixed. -/
structure Officer where
  /-- completed years of service -/
  years : Nat
  /-- days of service beyond them -/
  extraDays : Nat
  education : Education
  /-- tač. m -/
  invalid : Bool
  /-- tač. n -/
  decorated : Bool
  /-- tač. o -/
  motherOfChildUpTo7 : Bool
  deriving Repr, DecidableEq

/-- "od `lo` do `hi` godina", both ends included, service counted to the day. -/
def InBand (lo hi : Nat) (o : Officer) : Prop :=
  lo ≤ o.years ∧ (o.years < hi ∨ (o.years = hi ∧ o.extraDays = 0))

/-- The increases of st. 2 other than the one for service. -/
def otherDays (o : Officer) : Nat :=
  o.education.days + (if o.invalid then 3 else 0) + (if o.decorated then 3 else 0) +
    (if o.motherOfChildUpTo7 then 3 else 0)

/-- st. 1, 2: the base of 20 working days, increased, at most 36. -/
def leave (o : Officer) (forService : Nat) : Nat :=
  min 36 (20 + otherDays o + forService)

/-- One item of st. 2 on service: in its band, the leave is the base with that item's increase. -/
def serviceItem (article : String) (lo hi increase : Nat) : Norm Officer Nat :=
  { source := src article,
    scope := InBand lo hi,
    deontic := .duty fun o total => total = leave o increase }

/-- "e) za ostvareni radni staž od 3 do 5 godina 2 radna dana". -/
def itemE : Norm Officer Nat := serviceItem "čl. 112 st. 2 tač. e" 3 5 2

/-- "f) za ostvareni radni staž od 5 do 7 godina 4 radna dana". -/
def itemF : Norm Officer Nat := serviceItem "čl. 112 st. 2 tač. f" 5 7 4

theorem otherDays_le (o : Officer) : otherDays o ≤ 13 := by
  have h : o.education.days ≤ 4 := by cases o.education <;> decide
  unfold otherDays
  split <;> split <;> split <;> omega

/-- Every officer with exactly five years, whatever the other increases: the ceiling of 36 days never hides the
difference. -/
theorem collide_of (o : Officer) (hy : o.years = 5) (hd : o.extraDays = 0) : Collide itemE itemF o := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by omega, Or.inr ⟨hy, hd⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨by omega, Or.inl (by omega)⟩, ?_⟩
  intro c hc
  have h1 : c = min 36 (20 + otherDays o + 2) := hc.1
  have h2 : c = min 36 (20 + otherDays o + 4) := hc.2
  have := otherDays_le o
  omega

/-- An officer with secondary education and none of the grounds of tač. m to o. -/
def officer (years : Nat) : Officer :=
  { years, extraDays := 0, education := .sssOrKv, invalid := false, decorated := false, motherOfChildUpTo7 := false }

theorem unsettled : ¬ Settled itemE itemF ∧ ¬ Settled itemF itemE :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := officer 4) ⟨by decide, Or.inl (by decide)⟩ (fun h => absurd h.1 (by decide)))
    (not_moreSpecific_of (t := officer 6) ⟨by decide, Or.inl (by decide)⟩
      (fun h => h.2.elim (fun h => absurd h (by decide)) (fun h => absurd h.1 (by decide))))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An officer with secondary education who has exactly five years of service when the leave is fixed: tač. e makes it
20 + 2 + 2 = 24 working days, tač. f 20 + 2 + 4 = 26. -/
theorem conflict : GenuineConflict itemE itemF :=
  ⟨officer 5, collide_of _ rfl rfl, unsettled⟩

/-- The other shared ends, tač. f to k: the same officer with exactly 7, 10, 12, 15 or 20 years. -/
theorem other_ends_collide :
    Collide itemF (serviceItem "čl. 112 st. 2 tač. g" 7 10 5) (officer 7) ∧
    Collide (serviceItem "čl. 112 st. 2 tač. g" 7 10 5) (serviceItem "čl. 112 st. 2 tač. h" 10 12 6) (officer 10) ∧
    Collide (serviceItem "čl. 112 st. 2 tač. h" 10 12 6) (serviceItem "čl. 112 st. 2 tač. i" 12 15 7) (officer 12) ∧
    Collide (serviceItem "čl. 112 st. 2 tač. i" 12 15 7) (serviceItem "čl. 112 st. 2 tač. j" 15 20 9) (officer 15) ∧
    Collide (serviceItem "čl. 112 st. 2 tač. j" 15 20 9) (serviceItem "čl. 112 st. 2 tač. k" 20 25 11) (officer 20) := by
  have key : ∀ (x y : String) (lo mid hi v w : Nat), lo ≤ mid → mid < hi →
      leave (officer mid) v ≠ leave (officer mid) w →
      Collide (serviceItem x lo mid v) (serviceItem y mid hi w) (officer mid) :=
    fun _ _ _ _ _ _ _ h1 h2 hne =>
      ⟨Norm.applies_of_no_exceptions rfl ⟨h1, Or.inr ⟨rfl, rfl⟩⟩,
        Norm.applies_of_no_exceptions rfl ⟨Nat.le_refl _, Or.inl h2⟩, fun _ hc => hne (hc.1.symm.trans hc.2)⟩
  exact ⟨key _ _ _ _ _ _ _ (by decide) (by decide) (by decide), key _ _ _ _ _ _ _ (by decide) (by decide) (by decide),
    key _ _ _ _ _ _ _ (by decide) (by decide) (by decide), key _ _ _ _ _ _ _ (by decide) (by decide) (by decide),
    key _ _ _ _ _ _ _ (by decide) (by decide) (by decide)⟩

/-- If only completed years counted ("od 3 do 5" as 3, 4 or 5 completed years), the two items would collide for every
officer throughout the sixth year of service. -/
theorem completed_years_collide (o : Officer) (hy : o.years = 5) :
    Collide { itemE with scope := fun o => 3 ≤ o.years ∧ o.years ≤ 5 }
      { itemF with scope := fun o => 5 ≤ o.years ∧ o.years ≤ 7 } o :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by omega, by omega⟩, Norm.applies_of_no_exceptions rfl ⟨by omega, by omega⟩,
    (collide_of { o with extraDays := 0 } hy rfl).2.2⟩

end BihLaw.Findings.Bih0742CrossCheck
