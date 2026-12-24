import BihLaw.Defeasible

/-!
# BIH-1736 (rejected): death in a traffic accident, burial outside the Federation: register of the place of burial (FBiH Zakon o matičnim knjigama čl. 27 st. 4) vs register of the place of death (čl. 27 st. 5)

Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14; 80/14 applied in the corpus). Formalized in MH-1271.

* Čl. 27 st. 4: 'Činjenica smrti koja je nastupila u saobraćajnom sredstvu u toku prijevoza kao i smrt koja je nastupila zbog saobraćajne
  nezgode, upisuje se u matičnu knjigu umrlih koja se vodi za mjesto gdje se umrli sahranjuje.'
* Čl. 27 st. 5: 'Ako se lice koje je umrlo na teritoriji Federacije sahranjuje u inozemstvu ili u drugom entitetu ili Brčko Distriku
  činjenica smrti prijavljuje se matičaru matičnog područja u kojem je smrt nastupila i upisuje se u matičnu knjigu umrlih koja se vodi za
  to mjesto.'

**Why it is no defect.** The register st. 4 names is one kept under this law, and those exist only for places in the Federation:
* čl. 1: the law regulates 'pitanja koja se odnose na matične knjige u Federaciji Bosne i Hercegovine';
* čl. 7 st. 1: the registers are kept by 'jedinice lokalne samouprave (grad i općina)'; čl. 8 st. 1, 2: they are kept 'za svako naseljeno
  mjesto' in the seat of a register area, which the city or municipal council sets.
So st. 4 presupposes a burial place for which such a register is kept. Where the burial is abroad, in the other entity or in Brčko, there is
none, and st. 5 says which register takes the entry then. The ministry's instruction (51/13, tač. 113a st. 2) says the same of the municipality
in both cases: 'u matičnu knjigu umrlih općine ili grada'. The two paragraphs share no case (`no_collision`).

**The reading not taken** (`conflict_if_literal`): with st. 4 read as covering a burial anywhere, it would order an entry in a register the law
does not know, and would clash with st. 5. That st. 2 alone adds 'u Federaciji' to the place of burial speaks for that reading; those words came
with 80/14, which did not touch st. 4.

Modelling choices. A situation is a death in the Federation. The conduct is the place whose register takes the entry: a person is entered
once (čl. 51 annuls a second entry).
-/

namespace BihLaw.Findings.Bih1736

open BihLaw

/-- A settlement in the Federation, or a place abroad, in the other entity or in Brčko. -/
inductive Place where
  | federation (settlement : Nat)
  | outside (place : Nat)
  deriving DecidableEq, Repr

/-- A register under this law is kept for the place (čl. 1, 7, 8). -/
def Place.hasRegister : Place → Prop
  | .federation _ => True
  | .outside _ => False

/-- A death in the Federation. -/
structure Death where
  /-- in a means of transport during the journey -/
  inTransport : Bool
  /-- because of a traffic accident -/
  ofAccident : Bool
  /-- the settlement in the Federation where death came -/
  diedAt : Nat
  buriedAt : Place
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Čl. 27 st. 4 (quoted above). Conditions encoded: death in a means of transport on the way, or because of a traffic accident; a register is
kept for the place of burial. Compliant: the entry in that register. -/
def burialRegister : Norm Death Place :=
  { source := src "čl. 27 st. 4"
    scope := fun d => (d.inTransport = true ∨ d.ofAccident = true) ∧ d.buriedAt.hasRegister
    deontic := .duty fun d c => c = d.buriedAt }

/-- Čl. 27 st. 5 (quoted above). Conditions encoded: death in the Federation (every situation); burial abroad, in the other entity or in Brčko.
Compliant: the entry in the register of the place of death. -/
def deathRegister : Norm Death Place :=
  { source := src "čl. 27 st. 5"
    scope := fun d => ∃ p, d.buriedAt = .outside p
    deontic := .duty fun d c => c = .federation d.diedAt }

/-- The two paragraphs share no case. -/
theorem no_collision (d : Death) : ¬ Collide burialRegister deathRegister d := by
  intro ⟨ha, hb, _⟩
  obtain ⟨p, hp⟩ := hb.1
  have h := ha.1.2
  rw [hp] at h
  exact h

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict burialRegister deathRegister :=
  fun ⟨d, h⟩ => no_collision d h.1

/-- Čl. 27 st. 4 under the reading **not** taken: a burial anywhere. -/
def burialRegisterLiteral : Norm Death Place :=
  { burialRegister with scope := fun d => d.inTransport = true ∨ d.ofAccident = true }

/-- A traffic death near Jablanica, burial in Banja Luka. -/
def buriedOutside : Death := { inTransport := false, ofAccident := true, diedAt := 1, buriedAt := .outside 1 }

/-- Under that reading the paragraphs would clash and cross, so the rejection rests on which registers the law speaks of. -/
theorem conflict_if_literal : GenuineConflict burialRegisterLiteral deathRegister :=
  ⟨buriedOutside,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl ⟨1, rfl⟩,
      fun _ h => Place.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (fun h => (h.1 { buriedOutside with buriedAt := .federation 2 } (Or.inr rfl)).elim fun _ hp => Place.noConfusion hp)
      (fun h => (h.1 { buriedOutside with ofAccident := false } ⟨1, rfl⟩).elim (fun e => Bool.noConfusion e) (fun e => Bool.noConfusion e))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1736
