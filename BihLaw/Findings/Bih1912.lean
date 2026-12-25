import BihLaw.Defeasible

/-!
# BIH-1912 (rejected): files on citizenship: classification code 10 (FBiH Pravilnik o kancelarijskom poslovanju čl. 9 st. 3) and the example of a subgroup '03-1- Državljanstvo' (čl. 9 st. 7)

Rejected in MH-1396. Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 96/19, 91/23).

* Čl. 9 st. 3, group 10: 'U ovu grupu spadaju sve vrste predmeta i akata koji se odnose na rođenje, osobna imena, …, državljanstvo, …'.
* Čl. 9 st. 4: 'Razvrstavanje … vrši se prema sadržini materije koja se u predmetu ili aktu obrađuje.' St. 5: a file on matter of two or more codes goes,
  'po pravilu, u onu klasifikacionu oznaku na čiju se sadržinu odnosi pretežni dio pitanja, odnosno materije'.
* Čl. 9 st. 6: a body may, 'u okviru klasifikacione oznake grupe predmeta i akata iz svoje nadležnosti, odrediti podgrupe'.
* Čl. 9 st. 7: 'Podgrupe se određuju za predmete i akte koji, u okviru klasifikacione oznake grupe, čine istu vrstu predmeta i akata (posebna cjelina),
  kao na primjer: za klasifikacionu oznaku grupe 03-Unutrašnji poslovi - podgrupe bi mogle biti: 03-1- Državljanstvo; …'.

**Reading followed.** A subgroup divides the files that are already in its group; it moves none in from another. Which group a file is in follows from its
content (st. 3 to 5). So a file on citizenship has code 10, and a subgroup 03-1 can hold only internal-affairs files that touch citizenship (st. 5). The
example is worded as a possibility ('bi mogle biti') and shows how the numbers are written; it is ill chosen, but it orders nothing (`not_genuine`).

**Reading not followed.** The example itself lets a body file every citizenship case under 03-1: a genuine conflict (`genuine_if_example_reclassifies`).

The definitions are written for any pair of codes; BIH-1913 uses them for the rulebook of Zapadnohercegovački kanton.
-/

namespace BihLaw.Findings.Bih1912

open BihLaw

/-- What the larger part of the file is about (čl. 9 st. 4, 5). -/
inductive Matter where
  | citizenship
  | internalAffairs
  deriving DecidableEq, Repr

structure File where
  predominant : Matter
  /-- the file also raises a question of citizenship -/
  touchesCitizenship : Bool
  deriving DecidableEq, Repr

/-- The code written on the file. -/
structure Code where
  group : Nat
  subgroup : Option Nat
  deriving DecidableEq, Repr

/-- The codes of the two groups in a rulebook. -/
structure Codes where
  civilStatus : Nat
  internalAffairs : Nat

/-- The group a file falls in by its content. -/
def Codes.groupOf (k : Codes) (f : File) : Nat :=
  match f.predominant with
  | .citizenship => k.civilStatus
  | .internalAffairs => k.internalAffairs

/-- The list of groups: files on citizenship get the code of civil status. -/
def listed (src : Source) (k : Codes) : Norm File Code :=
  { source := src
    scope := fun f => f.predominant = .citizenship
    deontic := .duty fun _ c => c.group = k.civilStatus }

/-- The subgroup 'Državljanstvo' of internal affairs: open for files 'u okviru klasifikacione oznake grupe' that touch citizenship. -/
def subgroup (src : Source) (k : Codes) : Norm File Code :=
  { source := src
    scope := fun f => k.groupOf f = k.internalAffairs ∧ f.touchesCitizenship = true
    deontic := .permission fun _ c => c = ⟨k.internalAffairs, some 1⟩ }

/-- The example read as a rule that lets every file on citizenship be put there (not followed). -/
def reclassifying (src : Source) (k : Codes) : Norm File Code :=
  { source := src
    scope := fun f => f.predominant = .citizenship
    deontic := .permission fun _ c => c = ⟨k.internalAffairs, some 1⟩ }

theorem not_genuine_of (s₁ s₂ : Source) (k : Codes) (hk : k.civilStatus ≠ k.internalAffairs) :
    ¬ GenuineConflict (listed s₁ k) (subgroup s₂ k) := by
  intro ⟨f, ⟨h₁, h₂, _⟩, _⟩
  have hc : f.predominant = .citizenship := h₁.1
  have hg : k.groupOf f = k.internalAffairs := h₂.1.1
  simp only [Codes.groupOf, hc] at hg
  exact hk hg

theorem genuine_of (s₁ s₂ : Source) (k : Codes) (hk : k.civilStatus ≠ k.internalAffairs)
    (hj : s₁.jurisdiction = s₂.jurisdiction) (ha : s₁.act = s₂.act) :
    GenuineConflict (listed s₁ k) (reclassifying s₂ k) :=
  ⟨⟨.citizenship, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      ⟨k.internalAffairs, some 1⟩, rfl, fun h => hk h.symm⟩,
    unsettled_within_act hj ha (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The subgroup is not empty on the reading followed: an internal-affairs file that also raises a question of citizenship. -/
theorem subgroup_has_cases (s : Source) (k : Codes) : (subgroup s k).applies ⟨.internalAffairs, true⟩ :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

/-- Čl. 9 st. 3: 10 for civil status, 03 for internal affairs. -/
def codes : Codes := ⟨10, 3⟩

/-- **BIH-1912 is no conflict**: no file is both a citizenship file of group 10 and a file within group 03. -/
theorem not_genuine : ¬ GenuineConflict (listed (src "čl. 9 st. 3") codes) (subgroup (src "čl. 9 st. 7") codes) :=
  not_genuine_of _ _ _ (by decide)

/-- What the other reading gives. Witness: a request for release from citizenship. -/
theorem genuine_if_example_reclassifies :
    GenuineConflict (listed (src "čl. 9 st. 3") codes) (reclassifying (src "čl. 9 st. 7") codes) :=
  genuine_of _ _ _ (by decide) rfl rfl

end BihLaw.Findings.Bih1912
