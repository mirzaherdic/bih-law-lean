import BihLaw.Defects

/-!
# BIH-1945: a resident of the Federation entered in the registers of Brčko chooses the citizenship of the Federation and must enclose a certificate of residence in Brčko (FBiH Zakon o državljanstvu čl. 34 st. 1)

Formalized in MH-1402. Zakon o državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16).

* Čl. 34 st. 1: 'Zahtjev za sticanje i promjenu državljanstva Federacije iz člana 28. st. (1), (2) i (5) ovog zakona podnosi se Federalnom ministarstvu
  putem nadležnog organa Brčko Distrikta BiH. Zahtjev sadrži izjavu o izboru državljanstva Federacije ili izjavu o promjeni entitetskog
  državljanstva … i prilaže se uvjerenje o državljanstvu Bosne i Hercegovine ili ovjerena kopija putne isprave Bosne i Hercegovine, ovjerena kopija
  lične karte **i potvrda o prebivalištu u Brčko Distriktu BiH**.'
* Čl. 28 st. 1: 'Državljanin Bosne i Hercegovine koji nema izjavljeno entitetsko državljanstvo a ima prebivalište u Brčko Distriktu …'; st. 2:
  'Državljanin Bosne i Hercegovine i Republike Srpske koji ima prebivalište u Brčko Distriktu BiH …'; st. 5: 'Lice koje ima prebivalište u Federaciji i
  kojem je činjenica državljanstva Bosne i Hercegovine upisana u matičnu knjigu rođenih ili matičnu knjigu državljana u Brčko Distriktu BiH, a nema
  izabrano entitetsko državljanstvo, stiče državljanstvo Federacije ako podnese zahtjev …'

**Why it cannot be met.** 'Državljani mogu prijaviti samo jedno prebivalište na teritoriji Bosne i Hercegovine' (state Zakon o prebivalištu i
boravištu državljana Bosne i Hercegovine, Službeni glasnik BiH 32/01, 56/08, 58/15, čl. 4 st. 4), a residence being the municipality or district where
the citizen settles to live permanently (čl. 3 tač. 7). Who falls under st. 5 has it in the Federation. The model still lets a certificate state a
**former** residence, the reading most favourable to the law; the witness never had one in Brčko.

**The reading.** The three groups are named together and one list, joined by 'i', follows for all. The list marks alternatives where it means them
('izjavu o izboru … ili izjavu o promjeni', 'uvjerenje … ili ovjerena kopija putne isprave') and has none for residence. Read as asking each group for proof
of the residence its own paragraph requires, the duty can be met (`meetable_if_distributed`). The rulebook (85/16, čl. 65 st. 2 tač. c) proceeds so and
asks for 'dokaz o prebivalištu u Federaciji', but a bylaw does not change what the law lists.
-/

namespace BihLaw.Findings.Bih1945

open BihLaw

/-- Where a citizen has the one registered residence. -/
inductive Place where
  | federation
  | brcko
  | republikaSrpska
  deriving DecidableEq, Repr

inductive EntityCitizenship where
  | none
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

/-- A citizen of Bosnia and Herzegovina who asks for the citizenship of the Federation. -/
structure Applicant where
  /-- one residence at a time (state residence law čl. 4 st. 4) -/
  residence : Place
  formerResidences : List Place
  entity : EntityCitizenship
  /-- the citizenship of Bosnia and Herzegovina is entered in a register kept in Brčko -/
  enteredInBrcko : Bool
  deriving Repr

/-- Čl. 28 st. 1. -/
def Par1 (a : Applicant) : Prop := a.entity = .none ∧ a.residence = .brcko
/-- Čl. 28 st. 2. -/
def Par2 (a : Applicant) : Prop := a.entity = .republikaSrpska ∧ a.residence = .brcko
/-- Čl. 28 st. 5. -/
def Par5 (a : Applicant) : Prop := a.residence = .federation ∧ a.enteredInBrcko = true ∧ a.entity = .none

/-- A certificate of residence, by the place it states. -/
structure Certificate where
  place : Place
  deriving Repr

/-- A certificate can be issued only on a residence the person has or had. -/
def Certificate.Issuable (a : Applicant) (c : Certificate) : Prop :=
  c.place = a.residence ∨ c.place ∈ a.formerResidences

/-- Čl. 34 st. 1 (quoted above). Conditions encoded: a request under čl. 28 st. 1, 2 or 5. Compliant: a certificate of residence in Brčko that can be
issued to the applicant is enclosed (the other enclosures raise no difficulty and are left out). -/
def enclosures : Norm Applicant Certificate :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 34 st. 1" }
    enacted := 20160505
    scope := fun a => Par1 a ∨ Par2 a ∨ Par5 a
    deontic := .duty fun a c => c.Issuable a ∧ c.place = .brcko }

/-- Nobody who applies under čl. 28 st. 5 and never lived in Brčko can comply. -/
theorem impossible_at {a : Applicant} (h : Par5 a) (hf : Place.brcko ∉ a.formerResidences) : ImpossibleDuty enclosures := by
  refine (impossibleDuty_iff (n := enclosures) rfl).2
    ⟨a, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr h)), fun c hc => ?_⟩
  obtain ⟨hi, hp⟩ := hc
  rcases hi with hi | hi
  · exact Place.noConfusion (hp.symm.trans (hi.trans h.1))
  · exact hf (hp ▸ hi)

/-- Born in the hospital in Brčko and entered there, living in Tuzla since birth, without an entity citizenship. -/
def tuzla : Applicant := { residence := .federation, formerResidences := [], entity := .none, enteredInBrcko := true }

/-- The witness in words: a woman born and entered in Brčko, whose residence has always been in Tuzla, asks for the citizenship of the Federation, which čl. 28
st. 5 gives her on request because she resides in the Federation. Čl. 34 st. 1 names her request and asks for a certificate of residence in Brčko, which
nobody can issue to her. -/
theorem defect : ImpossibleDuty enclosures :=
  impossible_at (a := tuzla) ⟨rfl, rfl, rfl⟩ (fun h => nomatch h)

/-- Control: the persons of st. 1 and 2, for whom the list was plainly written, can comply. -/
theorem residents_can_comply (a : Applicant) (h : Par1 a ∨ Par2 a) : ∃ c : Certificate, c.Issuable a ∧ c.place = .brcko :=
  ⟨⟨.brcko⟩, Or.inl (h.elim (fun h => h.2.symm) (fun h => h.2.symm)), rfl⟩

/-- Čl. 34 st. 1 under the reading **not** taken, that of the rulebook: each group proves the residence its own paragraph of čl. 28 requires. -/
def distributed : Norm Applicant Certificate :=
  { enclosures with
    deontic := .duty fun a c => c.Issuable a ∧ (Par1 a ∨ Par2 a → c.place = .brcko) ∧ (Par5 a → c.place = .federation) }

theorem meetable_if_distributed : ¬ ImpossibleDuty distributed :=
  not_impossibleDuty_of_meetable (n := distributed) rfl fun a _ =>
    ⟨⟨a.residence⟩, Or.inl rfl, fun h => h.elim (fun h => h.2) (fun h => h.2), fun h => h.1⟩

end BihLaw.Findings.Bih1945
