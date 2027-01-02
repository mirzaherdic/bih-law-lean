import BihLaw.Defeasible

/-!
# BIH-2422, cross-check (MH-2269): the coefficient of the next higher rank or of the officer's own

Decree of Bosansko-podrinjski kanton Goražde on police pay, čl. 7 st. 5, against čl. 31 st. 2 (with čl. 7 st. 1) of the
Federation's law on police pay, which reaches cantonal officers through its čl. 1 and 31.

**Reading of čl. 31 st. 2.** It names the rank 'koji ima policijski službenik', so the officer's own. The decree itself keeps
the two apart: 'neposredno viši čin u odnosu na čin koji mu je dodijeljen'. That reading is an inference; on the other one,
a rule on the table only, nothing collides (`compatible_if_table_only`).

**The cantonal law** (čl. 71 st. 5, 72 st. 3) keeps the officer's rank and pay and adds 'pravo na razliku plaće'. That can be
paid beside a salary built on the officer's own coefficient, so it does not need the decree's rule.
Written from the claim and the corpus text, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2422CrossCheck

open BihLaw

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
    article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10"
    article }

/-- The ranks of decree čl. 2 st. 2 by number: 0 policajac, 1 stariji policajac, … 9 generalni inspektor policije. -/
abbrev Cin := Fin 10

/-- Decree čl. 8, in hundredths; federal čl. 9 has the same figures for these ranks. -/
def coefficient : Cin → Nat := fun r =>
  match r.val with
  | 0 => 270 | 1 => 290 | 2 => 310 | 3 => 330 | 4 => 360 | 5 => 400 | 6 => 430 | 7 => 490 | 8 => 590 | _ => 695

/-- The next rank has a higher coefficient. -/
theorem coefficient_step : ∀ r q : Cin, q.val = r.val + 1 → coefficient r < coefficient q := by decide

/-- One officer in one month. -/
structure Case where
  month : Nat
  /-- police officer of the canton's ministry of the interior -/
  officer : Bool
  /-- 'čin koji mu je dodijeljen' -/
  rank : Cin
  /-- the rank needed for the post whose work the officer does -/
  postRank : Cin
  /-- by the commissioner's order (law čl. 72) or an internal transfer (law čl. 71) -/
  orderOrTransfer : Bool

/-- The coefficient, in hundredths, the basic salary is multiplied with. -/
abbrev Used := Nat

/-- Čl. 7 st. 5: 'Izuzetno od stava (1) ovog člana, osnovnu plaću policijskog službenika koji po osnovu naredbe policijskog
komesara … odnosno internog premještaja obavlja poslove radnog mjesta za koje je potreban neposredno viši čin u odnosu na
čin koji mu je dodijeljen, čini osnovica i bod … pomnožena sa vrijednosti koeficijenta platnog razreda u koji je razvrstan
neposredno viši čin.' 'Izuzetno' speaks of the decree's own st. 1 only. -/
def decree : Norm Case Used :=
  { source := decreeSource "čl. 7 st. 5", enacted := 20220716
    scope := fun s => s.officer = true ∧ 202206 ≤ s.month ∧ s.orderOrTransfer = true ∧ s.postRank.val = s.rank.val + 1
    deontic := .duty fun s c => c = coefficient s.postRank }

/-- Čl. 31 st. 2: 'Koeficijenti i platni razredi iz stava 1. ovog člana vezuju se za čin koji ima policijski službenik.' St. 1:
those of 'policijskih službenika u kantonalnim ministarstvima', set by a cantonal rule aligned with čl. 7, whose st. 1 says
'Plaća policijskog službenika veže se uz njegov čin.' No exception for the work of another post. -/
def federal : Norm Case Used :=
  { source := fbihSource "čl. 31 st. 2", enacted := 20100730
    scope := fun s => s.officer = true ∧ 201008 ≤ s.month
    deontic := .duty fun s c => c = coefficient s.rank }

theorem unsettled : ¬ Settled decree federal ∧ ¬ Settled federal decree :=
  unsettled_of_order_ne (by simp [decree, federal, decreeSource, fbihSource]) (fun h => h) (fun h => h)

/-- Every officer the decree's paragraph reaches. -/
theorem collide_of {s : Case} (h : decree.scope s) : Collide decree federal s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl ⟨h.1, Nat.le_trans (by decide) h.2.1⟩, ?_⟩
  intro (c : Nat) ⟨ha, hb⟩
  have ha : c = coefficient s.postRank := ha
  have hb : c = coefficient s.rank := hb
  have := coefficient_step _ _ h.2.2.2
  omega

/-- A narednik who by the commissioner's order does the work of an absent stariji narednik in September 2026. -/
def witness : Case := ⟨202609, true, 2, 3, true⟩

/-- **Conflict.** The decree multiplies with 3,30, the coefficient of the post's rank; the federal law ties the coefficient
to the rank the officer has, 3,10. -/
theorem conflict : GenuineConflict decree federal :=
  ⟨witness, collide_of ⟨rfl, by decide, rfl, rfl⟩, unsettled⟩

/-- Control: if čl. 31 st. 2 only ordered a table with one coefficient for each rank, the decree would keep it. -/
theorem compatible_if_table_only (s : Case) :
    ¬ Collide decree { federal with deontic := .duty fun _ c => ∃ r, c = coefficient r } s :=
  fun hc => hc.2.2 (coefficient s.postRank) ⟨rfl, s.postRank, rfl⟩

/-- Control: work of a post of the officer's own rank is outside the decree's paragraph. -/
theorem no_collision_same_rank {s : Case} (h : s.postRank = s.rank) : ¬ Collide decree federal s := by
  intro hc
  have h4 : s.postRank.val = s.rank.val + 1 := hc.1.1.2.2.2
  rw [h] at h4
  omega

end BihLaw.Findings.Bih2422CrossCheck
