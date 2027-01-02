import BihLaw.Defeasible

/-!
# BIH-3037 (rejected): the content of the Central Register of drivers and vehicles (state Zakon o osnovama sigurnosti saobraćaja na putevima čl. 10 st. 3) and of the registers of driving licences and registered vehicles (state Pravilnik o sadržaju i načinu vođenja evidencija čl. 27, 33)

Decided in MH-2863.

Zakon o osnovama sigurnosti saobraćaja na putevima u BiH, ZOBS (Službeni glasnik BiH 6/06 … 35/26):
* Čl. 9 tač. 9: 'Centralni registar je evidencija o svim vozačima i vozilima'.
* Čl. 10 st. 1: 'državne institucije nadležne za vođenje centralnih evidencija uspostavit će Centralni registar.'
* Čl. 10 st. 2: 'Organi koji vode evidenciju dužni su redovno dostavljati odgovarajuće podatke Centralnom registru.'
* Čl. 10 st. 3 (48/10; also čl. 252a st. 1): 'Bliže odredbe o sadržaju i načinu vođenja Centralnog registra pravilnikom propisuje Agencija za identifikacione dokumente, evidenciju i
  razmjenu podataka Bosne i Hercegovine.'
* Čl. 187 st. 3: the 'način vođenja evidencije o vozačkim dozvolama' is laid down in rulebooks of the minister.
* Čl. 207 st. 1: registered vehicles, 'o čemu se vodi evidencija, u skladu s odgovarajućim zakonom o centralnoj evidenciji i razmjeni podataka.'

Pravilnik o sadržaju i načinu vođenja evidencija, of the Council of Ministers (Službeni glasnik BiH 55/15), under čl. 21 and 23 of the law on the Agency (56/08):
* Čl. 27: 'Evidencija vozačkih dozvola sadrži sljedeće podatke …'; čl. 33: 'Evidencija o registrovanim vozilima i dokumentima za registaciju vozila sadrži sljedeće podatke …'.

**Another register** (`Reading.apart`, taken). ZOBS itself keeps them apart: the institutions that already keep central records are to set up the Central Register, and those who keep
the records send it data (čl. 10 st. 1, 2); the record of driving licences and that of registered vehicles have rules of their own (čl. 187 st. 3, 207 st. 1), the second under the law on
central records, which the law on the Agency replaced. The rulebook regulates the two records and does not name the Central Register. So the rules have different subjects. This is an
inference from the words, no clause. If the Central Register were those two records, the bylaw would collide with the law (`conflict_if_one_register`).
-/

namespace BihLaw.Findings.Bih3037

open BihLaw

inductive Register where
  /-- the Central Register of ZOBS čl. 9 tač. 9 and 10 -/
  | central
  /-- the record of driving licences (law on the Agency čl. 20 st. 1 tač. e) -/
  | drivingLicences
  /-- the record of registered vehicles and their documents (the same, tač. f) -/
  | registeredVehicles
  deriving DecidableEq, Repr

inductive Body where
  | agency
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- The rulebook on the content and keeping of a register. -/
structure Rulebook where
  contentBy : Body
  deriving DecidableEq, Repr

inductive Reading where
  /-- the Central Register is a register of its own, fed by the others -/
  | apart
  /-- the Central Register is the two records taken together -/
  | oneRegister
  deriving DecidableEq, Repr

/-- ZOBS čl. 10 st. 3 (quoted above). Condition encoded: the Central Register, on the reading `r`. Compliant: the Agency prescribes the content. -/
def byAgency (r : Reading) : Norm Register Rulebook :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26",
        article := "čl. 10 st. 3" }
    scope := fun s => s = .central ∨ r = .oneRegister
    deontic := .duty fun _ c => c.contentBy = .agency }

/-- Pravilnik 55/15 čl. 27 and 33 (quoted above). Condition encoded: the record of driving licences or that of registered vehicles. Compliant: the content is the one the Council fixed. -/
def byCouncil : Norm Register Rulebook :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o sadržaju i načinu vođenja evidencija",
        gazette := "Službeni glasnik BiH 55/15", article := "čl. 27, 33" }
    scope := fun s => s = .drivingLicences ∨ s = .registeredVehicles
    deontic := .duty fun _ c => c.contentBy = .councilOfMinisters }

/-- No register falls under both rules. -/
theorem no_collision (s : Register) : ¬ Collide (byAgency .apart) byCouncil s := by
  rintro ⟨⟨h₁, _⟩, ⟨h₂, _⟩, _⟩
  rcases h₁ with h₁ | h₁
  · rcases h₂ with h₂ | h₂ <;> exact Register.noConfusion (h₁.symm.trans h₂)
  · exact Reading.noConfusion h₁

theorem not_genuine : ¬ GenuineConflict (byAgency .apart) byCouncil :=
  fun ⟨s, hg⟩ => no_collision s hg.1

/-- Control, the reading not taken: were the Central Register the two records, the Council's rulebook would regulate what the law gives to the Agency. -/
theorem conflict_if_one_register : GenuineConflict (byAgency .oneRegister) byCouncil :=
  ⟨.drivingLicences,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ ⟨h₁, h₂⟩ => Body.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3037
