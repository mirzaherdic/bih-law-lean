import BihLaw.Patterns.Numeric

/-!
# BIH-4294: pay compensation after a stillbirth or the death of the child, Unsko-sanski kanton

Formalized in MH-3739.

FBiH Zakon o radu (ZR; 26/16 to 39/24):
* čl. 66: 'Ako žena rodi mrtvo dijete ili ako dijete umre prije isteka porođajnog odsustva, ima pravo da produži porođajno odsustvo za onoliko vremena …, a najmanje 45
  dana od porođaja odnosno od smrti djeteta, za koje vrijeme joj pripadaju sva prava po osnovu porođajnog odsustva.'
* čl. 68 st. 1: 'Za vrijeme korištenja porođajnog odsustva, radnik ima pravo na naknadu plaće, u skladu sa posebnim zakonom.'

Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (USK; 9/26, 13/26):
* čl. 92 st. 1, 2: the compensation of a mother in employment, 'u skladu sa Zakonom o radu'; she is in employment if insured for pension and health.
* čl. 93 st. 1: 'u iznosu od 50% njene prosječne plaće ostvarene u periodu od šest mjeseci prije porođaja, valorizirane po osnovu rasta plaća na području Kantona u tom
  periodu'; st. 2: not less than '50% prosječne mjesečne plaće ostvarene na području Kantona u prethodnoj godini'; st. 3: that floor where she had no pay.
* čl. 100 st. 1: the mother whose child is stillborn or dies on the leave 'ima pravo na naknadu plaće u skladu sa propisima o radu'; st. 2: 'Visina naknade ostvaruje se u iznosu
  od 50% zadnje objavljene prosječne plaće na području Kantona.'

**Readings taken.**
* 'Sva prava po osnovu porođajnog odsustva' takes in the compensation in the amount it has on maternity leave. If the words gave only some compensation, nothing collides
  (`no_collision_if_only_some_compensation`).
* 'U skladu sa posebnim zakonom' leaves the amount for maternity leave to the special law, but not a lower one for the leave that čl. 66 puts on a level with it. If čl. 68 st. 1, or
  čl. 1 ('ako drugim zakonom … nije drugačije određeno'), let the canton set this amount too, the pair is settled for the canton (`settled_if_canton_may_set_amount`).

No words decide either. Čl. 100 st. 1 itself refers to the labour rules, which speaks for the first; that the special law is the only source of any amount speaks against the second.

**52/22 čl. 46** (the FBiH law on material support to families) had the compensation of a mother in employment paid 'u skladu s kantonalnim propisima' for three years at most from its entry into
force, until 9 July 2025 (the date as in BIH-4331). Until then it is written as an exception of the federal duty; the witness is of October 2026.

The federal duty is written as a floor: nothing is claimed against a higher payment. The difference an employer may add (USK čl. 95, ZR čl. 68 st. 2) is no part of this compensation.
-/

namespace BihLaw.Findings.Bih4294

open BihLaw BihLaw.Patterns

/-- A woman in the canton who gave birth. Amounts per month, in fening. -/
structure Mother where
  /-- in employment, insured for pension and health (USK čl. 92 st. 2) -/
  employed : Bool
  /-- the child was stillborn or died before the end of the maternity leave -/
  childLost : Bool
  /-- uses the leave of ZR čl. 66 -/
  onLeave : Bool
  /-- her own average pay in the six months before the birth, adjusted (USK čl. 93 st. 1); 0 where she had none (st. 3) -/
  ownPay : Nat
  /-- the canton's average pay of the previous year (USK čl. 93 st. 2) -/
  averageLastYear : Nat
  /-- the canton's average pay last published (USK čl. 100 st. 2) -/
  averageLatest : Nat
  /-- the day the compensation is for, `YYYYMMDD` -/
  day : Nat
  deriving Repr

def labourSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := "čl. 66, čl. 68 st. 1" }

def cantonSrc : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := "čl. 100 st. 2" }

/-- Twice the compensation on maternity leave (USK čl. 93): her own average pay, at least the canton's average. Doubled, so that no half is rounded. -/
def twiceOnMaternityLeave (m : Mother) : Nat := max m.ownPay m.averageLastYear

/-- ZR čl. 66 with čl. 68 st. 1 and, for the amount, USK čl. 93 (quoted above). Conditions encoded: employed, the child lost, on the leave. Compliant: the compensation is not below
the one of maternity leave. -/
def allRights : Norm Mother (Qty .fening) :=
  { source := labourSrc
    scope := fun m => m.employed = true ∧ m.childLost = true ∧ m.onLeave = true
    exceptions :=
      [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
                     gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 46" }
         holds := fun m => m.day ≤ 20250709 }]
    deontic := .duty fun m c => twiceOnMaternityLeave m ≤ 2 * c.val }

/-- USK čl. 100 (quoted above). The same conditions. Compliant: the compensation is half of the average pay last published. -/
def halfOfAverage : Norm Mother (Qty .fening) :=
  { source := cantonSrc
    scope := fun m => m.employed = true ∧ m.childLost = true ∧ m.onLeave = true
    deontic := .duty fun m c => 2 * c.val = m.averageLatest }

/-- The two collide where the average last published is below her own pay or below the average of last year. -/
theorem collide_of_lower (m : Mother) (h : m.employed = true ∧ m.childLost = true ∧ m.onLeave = true)
    (hd : 20250709 < m.day)
    (hl : m.averageLatest < twiceOnMaternityLeave m) : Collide allRights halfOfAverage m := by
  refine ⟨⟨h, fun e he => by rw [List.mem_singleton.1 he]; exact Nat.not_le.2 hd⟩, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h₁, h₂⟩
  have a : twiceOnMaternityLeave m ≤ 2 * c.val := h₁
  have b : 2 * c.val = m.averageLatest := h₂
  omega

/-- A mother who earned twice the canton's average. The average, `a`, is not in the corpus, so the witness holds for any. -/
def mother (a : Nat) : Mother :=
  { employed := true, childLost := true, onLeave := true, ownPay := 2 * a, averageLastYear := a, averageLatest := a, day := 20261001 }

theorem collides_whatever_the_average (a : Nat) (ha : 0 < a) : Collide allRights halfOfAverage (mother a) := by
  refine collide_of_lower (mother a) ⟨rfl, rfl, rfl⟩ (by show 20250709 < 20261001; decide) ?_
  show a < max (2 * a) a
  omega

/-- The witness in words: an employed woman who earned 3000 KM, twice an average of 1500 KM (figures chosen for the example), gives birth to a stillborn child and uses the leave of 45
days. With all the rights of maternity leave she has 1500 KM a month; čl. 100 st. 2 gives her 750 KM. -/
theorem conflict : GenuineConflict allRights halfOfAverage :=
  ⟨mother 150000, collides_whatever_the_average 150000 (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Where her pay and last year's average are not above the average last published, half of that average honours both. -/
theorem no_collision_if_not_lower (m : Mother) (k : Nat) (hk : m.averageLatest = 2 * k) (h : twiceOnMaternityLeave m ≤ m.averageLatest) :
    ¬ Collide allRights halfOfAverage m :=
  fun hc => hc.2.2 ⟨k⟩ ⟨by show twiceOnMaternityLeave m ≤ 2 * k; omega, by show 2 * k = m.averageLatest; omega⟩

/-- While 52/22 čl. 46 had the compensation paid by the cantonal rules, nothing collides. -/
theorem no_collision_until_july_2025 (m : Mother) (h : m.day ≤ 20250709) : ¬ Collide allRights halfOfAverage m :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The reading not taken: 'sva prava' asks for a compensation, whatever its amount. -/
theorem no_collision_if_only_some_compensation (m : Mother) (k : Nat) (hk : m.averageLatest = 2 * k) (hpos : 0 < k) :
    ¬ Collide { allRights with deontic := .duty fun _ c => 0 < c.val } halfOfAverage m :=
  fun hc => hc.2.2 ⟨k⟩ ⟨hpos, hk.symm⟩

/-- The reading not taken: the labour law gives way to the canton's law on this amount too (čl. 68 st. 1, or čl. 1). -/
theorem settled_if_canton_may_set_amount :
    Settled halfOfAverage { allRights with yields := fun src => src = cantonSrc } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4294
