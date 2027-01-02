import BihLaw.Defeasible

/-!
# BIH-4403, cross-check (MH-3953)

Second formalization, written without reading `BihLaw.Findings.Bih4403` or the finding's explanation (`docs/method/cross-check.md`).

* FBiH law on holders of war honours čl. 3 st. 1: "Lica iz člana 2. ovog Zakona imaju pravo na … 12. oslobađanje od plaćanja naknade za pogodnosti
  i naknade za uređenje građevinskog zemljišta …". Items 1, 4 and 13 refer to conditions or an extent in other rules; item 12 does not. Čl. 4:
  "Prava iz člana 3. tač. od 1. do 13. ovog Zakona propisat će kantoni prema posljednjem mjestu prebivališta korisnika prava". Čl. 17 st. 1: not
  in the cases of čl. 36 and 37 of the law on the rights of veterans.
* KS law on supplementary rights čl. 4 st. 2: "Jedan od uvjeta ostvarivanja prava po ovom zakonu za lica iz člana 1. … je da imaju prijavljeno
  prebivalište, odnosno boravište na području Kantona, najmanje deset godina neprekidno do 01.01. one godine u kojoj se predaje zahtjev … i odnosi
  se na prava iz čl. 27., 31., 32., …". Čl. 1 st. 1 names the holders of war honours; čl. 6 st. 1 tač. m), 31 and 32 are the exemption.
-/

namespace BihLaw.Findings.Bih4403CrossCheck

open BihLaw

/-- Someone who builds a house or business premises within the limits of čl. 31 and 32 of the cantonal law. -/
structure Case where
  /-- holder of a war honour, federal čl. 2 st. 1 (cantonal čl. 2 st. 3 takes the same definition) -/
  holder : Bool
  /-- a case of čl. 36 or 37 of the veterans' law -/
  excluded : Bool
  /-- the last residence is in Kanton Sarajevo (federal čl. 4) -/
  livesInCanton : Bool
  /-- unbroken years of residence up to 1 January of the year of the application -/
  years : Nat

/-- Whether the builder is freed from the fees, and by which law. -/
structure Outcome where
  freed : Bool
  /-- freed on the cantonal law (else directly on the federal one) -/
  byCantonalLaw : Bool

/-- čl. 3 st. 1 tač. 12 with čl. 4 and 17. -/
def right : Norm Case Outcome :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica",
                gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 3 st. 1 tač. 12, čl. 4" },
    enacted := 20051223,
    scope := fun s => s.holder = true ∧ s.excluded = false ∧ s.livesInCanton = true,
    deontic := .permission fun _ o => o.freed = true }

/-- čl. 4 st. 2: no exemption of čl. 31 or 32 without ten unbroken years. This law is the one by which the canton carries out čl. 4 of the
federal law, so nothing else frees the builder in the canton. -/
def tenYears : Norm Case Outcome :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine",
                gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article := "čl. 4 st. 2" },
    enacted := 20220812,
    scope := fun s => s.holder = true,
    deontic := .duty fun s o => o.freed = true → s.livesInCanton = true ∧ 10 ≤ s.years }

/-- A holder who moved to the canton three years ago. -/
def witness : Case := ⟨true, false, true, 3⟩

theorem collide (n : Nat) (h : n < 10) : Collide right tenYears ⟨true, false, true, n⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨true, true⟩, rfl, ?_⟩
  intro hd
  have h10 : 10 ≤ n := (hd rfl).2
  omega

/-- The holder has the right by the federal law and cannot have it by the cantonal one. Two legal orders, no clause that gives way. -/
theorem conflict : GenuineConflict right tenYears :=
  ⟨witness, collide 3 (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: two readings that remove the conflict -/

/-- If "propisat će kantoni" let the canton add conditions of its own to the right. -/
def rightOnCantonalConditions : Norm Case Outcome :=
  { right with scope := fun s => right.scope s ∧ 10 ≤ s.years }

theorem no_conflict_if_canton_sets_conditions : ¬ GenuineConflict rightOnCantonalConditions tenYears := by
  intro ⟨_, ⟨ha, _, _, _, hn⟩, _⟩
  exact hn fun _ => ⟨ha.1.1.2.2, ha.1.2⟩

/-- If the cantonal right were only an addition (čl. 1 st. 3: "kao dopunska uz prava koja su … utvrđena") and the federal right could be claimed
directly beside it. -/
def rightDirect : Norm Case Outcome :=
  { right with deontic := .permission fun _ o => o.freed = true ∧ o.byCantonalLaw = false }

def tenYearsOwnRight : Norm Case Outcome :=
  { tenYears with deontic := .duty fun s o => o.freed = true ∧ o.byCantonalLaw = true → s.livesInCanton = true ∧ 10 ≤ s.years }

theorem no_conflict_if_rights_are_separate : ¬ GenuineConflict rightDirect tenYearsOwnRight := by
  intro ⟨_, ⟨_, _, _, hp, hn⟩, _⟩
  exact hn fun h => Bool.noConfusion (hp.2.symm.trans h.2)

end BihLaw.Findings.Bih4403CrossCheck
