import BihLaw.Defeasible

/-!
# BIH-4075: costs of an autopsy after a death within 24 hours of admission, asked for by the health worker who establishes the cause of death: the health institution vs the Department of Health (Brčko Zakon o zdravstvenoj zaštiti čl. 153 st. 3)

Formalized in MH-3550.

Čl. 153 st. 2: 'Obdukcija se obavezno obavlja: … b) kada je to potrebno radi zaštite zdravlja ljudi, odnosno kada to zahtijevaju epidemiološki i sanitarni i drugi stručni razlozi; c) kada je lice umrlo u zdravstvenoj ustanovi, a nije utvrđen uzrok smrti;
d) ako smrt nastupi u roku od 24 sata od prijema lica u zdravstvenu ustanovu; e) ako smrt nastupi tokom dijagnostičkog ili terapijskog zahvata; f) ako je lice učestvovalo u kliničkom ispitivanju lijeka …; i) na zahtjev zdravstvenog radnika koji utvrđuje uzrok smrti …'
St. 3: 'Troškove obdukcije iz stava 2 ovog člana, osim ako nije posebnim propisom drugačije utvrđeno, snosi: a) pod tačkama b) i i) Odjeljenje, b) pod tačkom c), d), e) i f) zdravstvena ustanova, c) pod tačkom a), h), g) i j) podnosilac zahtjeva za obdukciju.'

**Cases compared whole.** Each rule of st. 3 is taken with all the cases it names. They cross: a request can concern a death at home (čl. 151 st. 2), and a death within 24 hours needs no request. Taken case by case, d) against i), the result is the same (`conflict_case_by_case`).

**Why not as in BIH-0170** (RS law, rejected). There the overlap was 'cause not established', and the RS law obliges the doctor to ask for an autopsy whenever the cause is not established, which made that case part of the other. The Brčko čl. 150 to 153 lay down no such duty;
čl. 176 st. 1 tač. ii fines an institution that does not ask for an autopsy 'radi utvrđivanja tačnog uzroka smrti', and at most reaches case c). The witness is a death within 24 hours whose cause the examination has shown.

**The readings not taken**, which the text does not state: case i) only where no other case makes the autopsy mandatory (`no_collision_if_residual`), or only for deaths outside an institution, since inside one the worker is the institution's own (čl. 151 st. 1; `no_collision_if_outside_only`).

**Left out of both norms alike**: a) the payer of tač. c, who is a third one where cases a), g), h) or j) are met too.
-/

namespace BihLaw.Findings.Bih4075

open BihLaw

/-- An autopsy of st. 2, without the cases a), g), h) and j). -/
structure Autopsy where
  /-- b) public health, epidemiological, sanitary or other expert reasons -/
  publicHealth : Bool
  /-- the person died in a health institution -/
  inInstitution : Bool
  /-- c) the cause of death has not been established -/
  causeUnknown : Bool
  /-- full hours between admission and death -/
  hoursAfterAdmission : Nat
  /-- e) death during a diagnostic or therapeutic procedure -/
  duringProcedure : Bool
  /-- f) the person took part in a clinical or other scientific trial in the institution -/
  trialParticipant : Bool
  /-- i) asked for by the health worker who establishes the cause of death -/
  askedByCertifier : Bool
  /-- a special regulation lays down who pays (st. 3, opening words); none was found in `corpus/` -/
  specialRule : Bool
  deriving Repr

/-- Who bears the costs. -/
inductive Payer where
  | department
  | institution
  | other
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article }

/-- 'osim ako nije posebnim propisom drugačije utvrđeno' -/
def specialRegulation : Exception Autopsy :=
  { source := src "čl. 153 st. 3", holds := fun s => s.specialRule = true }

/-- Case d): 'ako smrt nastupi u roku od 24 sata od prijema lica u zdravstvenu ustanovu'. -/
def WithinDay (s : Autopsy) : Prop := s.inInstitution = true ∧ s.hoursAfterAdmission < 24

/-- St. 3 tač. a: 'pod tačkama b) i i) Odjeljenje'. Conditions: case b) or case i). -/
def departmentPays : Norm Autopsy Payer :=
  { source := src "čl. 153 st. 3 tač. a"
    scope := fun s => s.publicHealth = true ∨ s.askedByCertifier = true
    exceptions := [specialRegulation]
    deontic := .duty fun _ c => c = .department }

/-- St. 3 tač. b: 'pod tačkom c), d), e) i f) zdravstvena ustanova'. Conditions: one of these cases. -/
def institutionPays : Norm Autopsy Payer :=
  { source := src "čl. 153 st. 3 tač. b"
    scope := fun s => (s.inInstitution = true ∧ s.causeUnknown = true) ∨ WithinDay s ∨ s.duringProcedure = true ∨ s.trialParticipant = true
    exceptions := [specialRegulation]
    deontic := .duty fun _ c => c = .institution }

/-- A patient dies in hospital ten hours after admission, of a cause the examination shows; the health worker who establishes the cause asks for an autopsy. -/
def witness : Autopsy :=
  { publicHealth := false, inInstitution := true, causeUnknown := false, hoursAfterAdmission := 10, duringProcedure := false,
    trialParticipant := false, askedByCertifier := true, specialRule := false }

/-- The same request for a person who died at home. -/
def atHome : Autopsy := { witness with inInstitution := false }

/-- The same death without a request. -/
def unasked : Autopsy := { witness with askedByCertifier := false }

theorem not_special : ∀ e ∈ [specialRegulation], ¬ e.holds witness := by
  intro e he h
  simp only [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

theorem collide : Collide departmentPays institutionPays witness :=
  ⟨⟨Or.inr rfl, not_special⟩, ⟨Or.inr (Or.inl ⟨rfl, by decide⟩), not_special⟩, fun _ h => Payer.noConfusion (h.1.symm.trans h.2)⟩

theorem atHome_outside : ¬ institutionPays.scope atHome := by
  intro h
  rcases h with h | h | h | h
  · exact Bool.noConfusion h.1
  · exact Bool.noConfusion h.1
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h

theorem unasked_outside : ¬ departmentPays.scope unasked := by
  intro h
  rcases h with h | h <;> exact Bool.noConfusion h

/-- The witness died in hospital ten hours after admission and the health worker who establishes the cause of death asked for the autopsy. That is case d), whose costs the institution bears, and case i), whose costs the Department bears. -/
theorem conflict : GenuineConflict departmentPays institutionPays :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := atHome) (Or.inr rfl) atHome_outside)
    (not_moreSpecific_of (t := unasked) (Or.inr (Or.inl ⟨rfl, by decide⟩)) unasked_outside)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Case i) alone, and case d) alone. -/
def caseI : Norm Autopsy Payer := { departmentPays with scope := fun s => s.askedByCertifier = true }
def caseD : Norm Autopsy Payer := { institutionPays with scope := WithinDay }

theorem conflict_case_by_case : GenuineConflict caseI caseD :=
  ⟨witness, ⟨⟨rfl, not_special⟩, ⟨⟨rfl, by decide⟩, not_special⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := atHome) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := unasked) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: were case i) meant only for autopsies that none of the institution's cases makes mandatory, it would never meet them. -/
theorem no_collision_if_residual (s : Autopsy) :
    ¬ Collide { caseI with scope := fun s => s.askedByCertifier = true ∧ ¬ institutionPays.scope s } institutionPays s :=
  fun h => h.1.1.2 h.2.1.1

/-- Control: were case i) meant only for deaths outside an institution, it would not meet case d). -/
theorem no_collision_if_outside_only (s : Autopsy) :
    ¬ Collide { caseI with scope := fun s => s.askedByCertifier = true ∧ s.inInstitution = false } caseD s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.1)

end BihLaw.Findings.Bih4075
