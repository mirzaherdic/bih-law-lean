import BihLaw.Defeasible

/-!
# BIH-1689, cross-check (MH-1510)

Written from the claim and the corpus text, before the first module was opened.

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini, čl. 186:

* st. 3: 'Vozačka dozvola izdaje se licu i produžava s rokom važenja od deset godina, a licima starijim od 65 godina s
  rokom važenja od tri godine.'
* st. 6: 'Licima koja u vrijeme izdavanja vozačke dozvole imaju više od 55 godina izdaje se vozačka dozvola čiji ji rok
  važenja do navršenih 65 godina, s tim da taj rok ne može biti kraći od tri godine.'
* st. 7: 'Izuzetno od odredbe stava (3), vozačka dozvola može se izdati ili se njeno važenje može ograničiti i na rokove
  kraće od utvrđenih na osnovu nalaza i mišljenja zdravstvene ustanove datim u uvjerenju o zdravstvenoj sposobnosti
  lica, ali ne na rok kraći od dvije godine.'

**Reach of st. 7.** Its exception names st. 3 only. Its permission is for 'rokove kraće od utvrđenih', without
limiting which. Read here: any licence, those of st. 6 included. Otherwise a holder of 56 in poor health would have to
get a licence for nine years, although čl. 195 tač. 4 knows drivers with a licence for a shorter term 'zbog nepovoljnog
zdravstvenog stanja' beside those who have reached 65. No clause orders st. 6 and 7.

**The narrow reading** (st. 7 shortens only terms st. 3 itself fixes) removes the holders of 55 to 65. A holder over 65,
whose three years are fixed by st. 3, still falls under st. 6 as written (`conflict_over65_narrow`). Only if st. 6 is also
read as ending at 65 do the two never meet (`no_collision_if_both_narrow`).
-/

namespace BihLaw.Findings.Bih1689CrossCheck

open BihLaw

/-- A person who meets the conditions for a licence (čl. 186 st. 1 and 5), when it is issued. -/
structure Case where
  /-- Age in completed months: 55 years is 660, 65 years is 780. -/
  age : Nat
  /-- The health institution's opinion in the certificate supports a shorter term. -/
  healthSupportsShorter : Bool
  deriving DecidableEq, Repr

/-- The term laid down, in months: st. 3 (ten years; three over 65) and st. 6 (until 65, at least three years). -/
def established (c : Case) : Nat :=
  if 780 < c.age then 36 else if 660 < c.age then max (780 - c.age) 36 else 120

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article }

/-- Čl. 186 st. 6, its floor: over 55 at issue, a term not shorter than three years. Conduct is the term in months. -/
def floor : Norm Case Nat :=
  { source := src "čl. 186 st. 6", scope := fun c => 660 < c.age
    deontic := .duty fun _ t => 36 ≤ t }

/-- Čl. 186 st. 7: on the health opinion, a term shorter than the one laid down, not under two years. -/
def shorter : Norm Case Nat :=
  { source := src "čl. 186 st. 7", scope := fun c => c.healthSupportsShorter = true
    deontic := .permission fun c t => 24 ≤ t ∧ t < established c }

/-- A person of 60 whose certificate supports two years: st. 7 allows a licence for two years, st. 6 forbids a term under
three. St. 6 also covers the healthy over 55, st. 7 also the ill under 55, so neither is the special rule. -/
theorem conflict : GenuineConflict floor shorter :=
  ⟨⟨720, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl (by show 660 < 720; decide), Norm.applies_of_no_exceptions rfl rfl,
      24, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨720, false⟩) (by show 660 < 720; decide) (fun h => Bool.false_ne_true h))
      (not_moreSpecific_of (t := ⟨480, true⟩) rfl (by show ¬ 660 < 480; decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 7 limited to the terms st. 3 itself fixes: up to 55, and over 65. -/
def shorterNarrow : Norm Case Nat :=
  { shorter with scope := fun c => c.healthSupportsShorter = true ∧ ¬ (660 < c.age ∧ c.age ≤ 780) }

/-- On the narrow reading of st. 7 a holder of 66 is still caught by st. 6 as written. -/
theorem conflict_over65_narrow : GenuineConflict floor shorterNarrow :=
  ⟨⟨792, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl (by show 660 < 792; decide),
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      24, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨720, false⟩) (by show 660 < 720; decide) (fun h => Bool.false_ne_true h.1))
      (not_moreSpecific_of (t := ⟨480, true⟩) ⟨rfl, by decide⟩ (by show ¬ 660 < 480; decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 6 read as ending at 65. -/
def floorTo65 : Norm Case Nat :=
  { floor with scope := fun c => 660 < c.age ∧ c.age ≤ 780 }

/-- Control: with both narrow readings the two never govern one person. -/
theorem no_collision_if_both_narrow (c : Case) : ¬ Collide floorTo65 shorterNarrow c :=
  fun h => h.2.1.1.2 h.1.1

end BihLaw.Findings.Bih1689CrossCheck
