import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2436 (rejected): payment of the fee for the use of building land in Hercegovačko-neretvanski kanton, before the judgment U-64/17: the manner and conditions regulated by the Canton (Zakon o prostornom uređenju čl. 66 st. 6), the manner and time limits set in the municipal council's decision (FBiH Zakon o građevinskom zemljištu, 67/05, čl. 73 st. 3)

Formalized in MH-1835.

Zakon o prostornom uređenju (Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25), čl. 66 st. 6: 'Način i uvjete plaćanja troškova
uređenja zemljišta za gradnju i nadoknade za uporabu zemljišta za gradnju te organizaciju i djelatnost fonda uredit će Županija svojim propisom.'

FBiH Zakon o građevinskom zemljištu as in 67/05 (ZGZ; the excerpt kept for facts before the judgment U-64/17):
* čl. 73 st. 1: 'Odlukom općinskog vijeća kojom se uvodi obaveza plaćanja naknade za korišćenje gradskog građevinskog zemljišta (renta) određuju se
  osnovi i mjerila …'
* čl. 73 st. 3: 'Odlukom iz stava 1. ovog člana određuju se i način i rokovi plaćanja naknade za korišćenje gradskog građevinskog zemljišta.'

**Why both can be honoured.** Each provision asks for an act of one body; neither says that only that body may act, and neither forbids the act of the
other. The Canton's regulation covers the whole canton, two fees and the fund; the council's decision introduces the fee in one municipality. The
Canton can lay down how such fees may be paid (in instalments or not, the longest period), and the council then sets in its decision the manner and
the time limits for its own fee within that. The Canton has regulated the manner and conditions, and the decision contains the manner and
time limits (`compatible`). So was BIH-1585 decided.

**The difference from BIH-2437.** The law of Srednjobosanski kanton shares the same matter out: the council sets it, 'a za područja značajna za Kanton –
Vlada Kantona'. There the Government acts in the council's place. Čl. 66 st. 6 has no such words and does not mention the councils.

**The reading not taken**: the Canton alone lays down the terms. Then the provisions collide (`clash_if_exclusive`).

**Time.** Only facts from the publication of 67/05 (30. 11. 2005; its čl. 97 names an earlier day, not used here) to the day before the judgment
was published (94/18, 23. 11. 2018) are in the scope of the federal norm. A law found unconstitutional is not applied 'од дана објављивања
пресуде' (Zakon o postupku pred Ustavnim sudom FBiH, 6/95, 37/03, čl. 40 st. 1), so until then these provisions applied; whether the Court
kept them longer (čl. 40 st. 3, at most six months) is not known and not needed.

* Conduct: the Canton's regulation and the terms in the council's decision (`none`: no such rule).
-/

namespace BihLaw.Findings.Bih2436

open BihLaw

/-- The fee for the use of building land in a municipality of the canton. -/
structure Case where
  date : Date
  /-- the land is 'gradsko građevinsko zemljište' -/
  townLand : Bool
  /-- the council adopts the decision that introduces the fee -/
  introduced : Bool
  deriving Repr

/-- The Canton's regulation on payment. -/
structure CantonRules where
  instalmentsAllowed : Bool
  /-- the longest period for payment, in days -/
  longestPeriod : Nat
  deriving Repr

/-- The terms of payment in the council's decision. -/
structure CouncilTerms where
  instalments : Bool
  /-- the time limit, in days -/
  days : Nat
  deriving Repr

structure Acts where
  canton : Option CantonRules
  council : Option CouncilTerms
  deriving Repr

/-- The council's terms keep to the Canton's rules. -/
def Within (t : CouncilTerms) (r : CantonRules) : Prop :=
  t.days ≤ r.longestPeriod ∧ (t.instalments = true → r.instalmentsAllowed = true)

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

/-- Čl. 66 st. 6 (quoted above). Conditions encoded: a fee for the use of building land; the law is in force (16. 6. 2004). Compliant: the Canton
has regulated the manner and conditions of payment, and terms set by a council keep to them. -/
def cantonRegulates : Norm Case Acts :=
  { source := cantonSrc "čl. 66 st. 6"
    enacted := 20040616
    scope := fun s => s.introduced = true ∧ s.date ≥ ⟨2004, 6, 16⟩
    deontic := .duty fun _ a => ∃ r, a.canton = some r ∧ ∀ t, a.council = some t → Within t r }

/-- ZGZ čl. 73 st. 3 with st. 1 (quoted above). Conditions encoded: town building land; the council introduces the fee; the time described in the
header. Compliant: the council's decision sets the manner and time limits. -/
def councilSets : Norm Case Acts :=
  { source := fedSrc "čl. 73 st. 3"
    scope := fun s => s.townLand = true ∧ s.introduced = true ∧ s.date ≥ ⟨2005, 11, 30⟩ ∧ s.date < ⟨2018, 11, 23⟩
    deontic := .duty fun _ a => ∃ t, a.council = some t }

/-- Whatever the Canton lays down, the council can set terms of its own within it. -/
theorem compatible (r : CantonRules) :
    ∃ t : CouncilTerms, Within t r ∧
      (∃ r', (Acts.mk (some r) (some t)).canton = some r' ∧ ∀ t', (Acts.mk (some r) (some t)).council = some t' → Within t' r') ∧
      ∃ t', (Acts.mk (some r) (some t)).council = some t' := by
  have hw : Within ⟨false, r.longestPeriod⟩ r := ⟨Nat.le_refl _, fun h => Bool.noConfusion h⟩
  refine ⟨⟨false, r.longestPeriod⟩, hw, ⟨r, rfl, ?_⟩, _, rfl⟩
  intro t' h
  cases h
  exact hw

/-- The two provisions collide in no case. -/
theorem not_genuine : ¬ GenuineConflict cantonRegulates councilSets := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  obtain ⟨t, _, h1, h2⟩ := compatible ⟨true, 30⟩
  exact h ⟨some ⟨true, 30⟩, some t⟩ ⟨h1, h2⟩

/-- The reading not taken: the Canton alone lays down the terms. -/
def cantonAlone : Norm Case Acts :=
  { cantonRegulates with deontic := .duty fun _ a => a.council = none ∧ ∃ r, a.canton = some r }

/-- On that reading they collide wherever a council introduced the fee, as in March 2012. -/
theorem clash_if_exclusive : GenuineConflict cantonAlone councilSets :=
  ⟨{ date := ⟨2012, 3, 1⟩, townLand := true, introduced := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
      fun _ ⟨⟨h1, _⟩, _, h2⟩ => Option.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2436
