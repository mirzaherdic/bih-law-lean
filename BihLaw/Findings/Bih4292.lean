import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4292: who sets the price of a day-care institution: the institution itself (USK čl. 74 st. 4) against its founder (FBiH 36/99 čl. 45 st. 1)

Formalized in MH-3738.

* Unsko-sanski kanton, Zakon o socijalnoj zaštiti … (9/26, 13/26) čl. 74 st. 4: 'Mjesečnu cijenu troškova ustanove za dnevni boravak utvrđuje sama ustanova, s tim da mjesečni iznos ne može biti veći od 50% cijene mjesečnog novčanog iznosa ustanove za
  zaštitu starih osoba.' Čl. 36, 40: an institution is founded by the canton, a municipality, or a private person or organisation.
* FBiH Zakon o osnovama socijalne zaštite … čl. 45 st. 1: 'Cijenu usluge koju pruža ustanova utvrđuje osnivač ustanove.' Čl. 41: 'Smještaj u ustanovu socijalne zaštite (u daljem tekstu: ustanova) …'. Čl. 48 st. 5: 'Ustanove se osnivaju … kao: … 5) ustanova za
  dnevni boravak korisnika socijalne zaštite.' Čl. 49 st. 1: 'Osnivanje i rad ustanova iz člana 48. ovog zakona uređuje se propisom kantona.'
* FBiH law on federal institutions of social protection čl. 70 st. 1: there the managing board sets the price. Written as an exception.

Readings.
* **'Ustanova' in čl. 45 is every institution of social protection**: čl. 41 makes the word the short name of 'ustanova socijalne zaštite', and čl. 48 st. 5 counts day care among them. If čl. 41 to 45 speak only of a placement with
  permanent care, nothing collides (`apart_if_placement_only`).
* **'Sama ustanova'** shuts the founder out; 'utvrđuje osnivač' needs the founder's decision. If 'sama' only said who proposes or computes, both could decide (`both_met_if_not_alone`).
* **Čl. 49 st. 1** leaves the 'rad' of institutions to the canton. If the price belongs to it, the federal rule gives way (`settled_if_price_is_work`). Against it: čl. 45 st. 1 itself regulates the price, and čl. 8 has the canton regulate 'u skladu sa … ovim
  zakonom'. No words decide.

Two legal orders, so the special or the later law does not settle the pair (`unsettled_of_order_ne`); the cantonal rule is the narrower one (`canton_narrower`) and would prevail within one order.
-/

namespace BihLaw.Findings.Bih4292

open BihLaw BihLaw.Patterns

/-- An institution of social protection in the canton. -/
structure Institution where
  /-- an 'ustanova za dnevni boravak' (36/99 čl. 48 st. 5 item 5, USK čl. 35 st. 2 item 5) -/
  dayCare : Bool
  /-- it places persons who need permanent care (36/99 čl. 41) -/
  placement : Bool
  /-- a federal institution of social protection, with its own law -/
  federal : Bool
  deriving DecidableEq, Repr

/-- Who decides on the price. -/
structure Decision where
  institution : Bool
  founder : Bool
  deriving DecidableEq, Repr

/-- USK čl. 74 st. 4. Condition: an institution for day care (one the canton's law governs). Compliant: the institution decides, and alone. -/
def byInstitution : Norm Institution Decision :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law
                act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
                gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := "čl. 74 st. 4" }
    scope := fun s => s.dayCare = true ∧ s.federal = false
    deontic := .duty fun _ c => c.institution = true ∧ c.founder = false }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := "čl. 45 st. 1" }

/-- FBiH 36/99 čl. 45 st. 1. Condition: an institution of social protection that gives a service. Exception: the federal institutions. Compliant: the founder decides. -/
def byFounder : Norm Institution Decision :=
  { source := federalSource
    scope := fun _ => True
    exceptions := [{ source := { federalSource with act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine", gazette := "Službene novine Federacije BiH 64/22", article := "čl. 70 st. 1" }
                     holds := fun s => s.federal = true }]
    deontic := .duty fun _ c => c.founder = true }

/-- A day-care institution for the elderly founded by a municipality. -/
def witness : Institution := { dayCare := true, placement := false, federal := false }

theorem byFounder_applies : byFounder.applies witness := by
  refine ⟨trivial, fun e he h => ?_⟩
  simp only [byFounder, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

theorem collide : Collide byInstitution byFounder witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, byFounder_applies, fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩

/-- The witness in words: a municipality has founded a day-care institution for the elderly. Under the cantonal law the institution alone sets its monthly price; under the federal law the founder does. A price set by one of them breaks the other rule. Two legal
orders and no clause by which one of the norms gives way. -/
theorem conflict : GenuineConflict byInstitution byFounder :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Čl. 45 read only for institutions that place persons with permanent care: the pure day-care institution is outside it. -/
def byFounderPlacement : Norm Institution Decision := { byFounder with scope := fun s => s.placement = true }

theorem apart_if_placement_only (s : Institution) (h : s.placement = false) : ¬ Collide byInstitution byFounderPlacement s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- 'Sama' read without shutting the founder out. -/
theorem both_met_if_not_alone (s : Institution) :
    ¬ Deontic.Clash (.duty fun (_ : Institution) (c : Decision) => c.institution = true) byFounder.deontic s :=
  fun h => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The price as part of the 'rad' that čl. 49 st. 1 leaves to cantonal rules. -/
def byFounderYielding : Norm Institution Decision :=
  { byFounder with yields := fun src => src.jurisdiction = .canton "Unsko-sanski" }

theorem settled_if_price_is_work : Settled byInstitution byFounderYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by decide : ¬ (Jurisdiction.fbih = .canton "Unsko-sanski"))
  | posterior => exact absurd h.1 (by decide : ¬ (Jurisdiction.fbih = .canton "Unsko-sanski"))
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.1 (by decide : ¬ (Jurisdiction.fbih = .canton "Unsko-sanski"))
    · exact absurd h.1 (by decide : ¬ (Jurisdiction.fbih = .state))
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- The cantonal rule is strictly narrower; *lex specialis* does not reach across legal orders. -/
theorem canton_narrower : MoreSpecific byInstitution byFounder :=
  ⟨fun _ _ => trivial, ⟨false, true, false⟩, trivial, fun h => Bool.noConfusion h.1⟩

end BihLaw.Findings.Bih4292
