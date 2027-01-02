import BihLaw.Defeasible

/-!
# BIH-2834 (rejected): the Red list revised every fifth year (čl. 239 st. 2) or every ten years, after five only if needed (čl. 108 st. 3), FBiH Zakon o zaštiti prirode

Formalized in MH-2006 from Službene novine Federacije BiH 66/13, 10/25 (amendments applied in corpus/). One amending law wrote both rules (10/25 čl. 25, 79), so neither is later.

**The pair is settled by *lex specialis*.** Čl. 239 st. 2 speaks of every Red list the minister adopts: 'Crvene liste će donijeti Federalni ministar'. The law has two kinds. Čl. 64 st. 4: 'Crvenu listu staništa donosi Federalni ministar',
which the next sentence calls just 'Crvena lista'; and the lists of species of čl. 108 st. 2. Čl. 108 st. 3 speaks of species alone ('statusi ugroženosti pojedinih vrsta', 'status vrsta na Crvenoj listi'). So its rule is the narrower one
(`settled`), and čl. 239 st. 2 keeps the list of habitats, for which the law has no other period. The same follows if single cases are compared: čl. 108 st. 3 has a sentence of its own on what is done after five years (analyse, and
revise if needed), the very moment of 'svake pete godine'.

As two duties nothing collides at all: a minister who revises every fifth year also revises every tenth (`both_as_duties`). Only the freedom to leave the list alone in the fifth year collides.

An inference from the words, no clause. The reading not taken (`genuine_if_species_only`): 'Crvene liste' in čl. 239 means the lists of species only (čl. 8 defines 'Crvena lista-popis ugroženih vrsta/podvrsta', and čl. 108 st. 2 has the
plural too), and the two rules are compared whole. Then the scopes are equal and the conflict would be genuine.
-/

namespace BihLaw.Findings.Bih2834

open BihLaw

inductive Kind where
  /-- 'Crvena lista ugroženih biljnih vrsta, vrsta gljiva i životinjskih vrsta/podvrsta' (čl. 108) -/
  | species
  /-- 'Crvena lista staništa Federacije BiH' (čl. 64) -/
  | habitats
  deriving DecidableEq, Repr

/-- A Red list in force, at the end of a year. -/
structure RedList where
  kind : Kind
  /-- full years since the list was adopted, at least one -/
  year : Nat
  /-- the expert analysis shows that a revision is needed ('po potrebi') -/
  needed : Bool
  deriving Repr

inductive Conduct where
  | revise
  | leave
  deriving DecidableEq, Repr

def zzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article }

/-- Čl. 239 st. 2: 'Crvene liste će donijeti Federalni ministar u roku od jedne godine od dana stupanja na snagu ovoga Zakona s tim da se svake pete godine, a po potrebi i ranije, vrši njeno revidiranje.' Every Red list in force. -/
def fifth : Norm RedList Conduct :=
  { source := zzp "čl. 239 st. 2"
    scope := fun s => 0 < s.year
    deontic := .duty fun s c => (s.year % 5 = 0 ∨ s.needed = true) → c = .revise }

/-- Čl. 108 st. 3: 'Crvena lista se revidira svakih 10 godina, a statusi ugroženosti pojedinih vrsta mogu se revidirati po potrebi, na osnovu stručnog elaborata. Nakon isteka perioda od pet godina, analizira se status vrsta na Crvenoj
listi, te se, po potrebi, obavlja njihova revizija …'. The list of species; outside the tenth year it may stay as it is when nothing calls for a change. -/
def tenth : Norm RedList Conduct :=
  { source := zzp "čl. 108 st. 3"
    scope := fun s => 0 < s.year ∧ s.kind = .species
    deontic := .permission fun s c => c = .revise ∨ (s.year % 10 ≠ 0 ∧ s.needed = false) }

/-- Five years after the list of species was adopted its status is analysed, and no change is needed. -/
def yearFive : RedList := { kind := .species, year := 5, needed := false }

/-- Word against word the two collide in the fifth year. -/
theorem collide : Collide tenth fifth yearFive :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl (by decide : 0 < 5),
    .leave, Or.inr ⟨by decide, rfl⟩, fun h => Conduct.noConfusion (h (Or.inl rfl))⟩

theorem narrower : MoreSpecific tenth fifth :=
  ⟨fun _ h => h.1, { yearFive with kind := .habitats }, (by decide : 0 < 5), fun h => Kind.noConfusion h.2⟩

/-- **Why it is rejected**: the rule on the list of species is the narrower one and prevails. -/
theorem settled : Settled tenth fifth :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict tenth fifth :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- Čl. 108 st. 3 as a duty only: revise in every tenth year, and when needed. -/
def tenthDuty : Norm RedList Conduct :=
  { tenth with deontic := .duty fun s c => (s.year % 10 = 0 ∨ s.needed = true) → c = .revise }

/-- As duties both are met by revising. -/
theorem both_as_duties : ¬ GenuineConflict tenthDuty fifth :=
  fun ⟨_, h⟩ => h.1.2.2 .revise ⟨fun _ => rfl, fun _ => rfl⟩

/-- The reading not taken: čl. 239 st. 2 on the list of species only. -/
def fifthSpecies : Norm RedList Conduct :=
  { fifth with scope := fun s => 0 < s.year ∧ s.kind = .species }

theorem genuine_if_species_only : GenuineConflict tenth fifthSpecies :=
  ⟨yearFive, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
      .leave, Or.inr ⟨by decide, rfl⟩, fun h => Conduct.noConfusion (h (Or.inl rfl))⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2834
