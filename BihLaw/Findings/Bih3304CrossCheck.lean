import BihLaw.Defeasible

/-!
# BIH-3304, cross-check (MH-2429)

Second formalization, made from the claim and the articles alone.

Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24), čl. 38 tač. f, takes a candidate for police director of Unsko-sanski kanton out
of the competition once proceedings are started and the indictment is confirmed, whatever the offence. The FBiH
Zakon o krivičnom postupku, čl. 19, second sentence, lets a restriction of rights that is prescribed as a consequence
of criminal proceedings begin, for offences punishable by prison of up to five years or a fine, only on the day of the
convicting judgment.
-/

namespace BihLaw.Findings.Bih3304CrossCheck

/-- Whose rules of criminal procedure the case is conducted under. The FBiH law binds the municipal and cantonal courts
and the Supreme Court of the Federation (čl. 1). -/
inductive Procedure where
  | fbih | state | rs | brcko | foreign
  deriving DecidableEq

/-- A person who applies for the post, and the criminal case against them. -/
structure Case where
  /-- A candidate for police director of Unsko-sanski kanton. -/
  candidate : Bool
  procedure : Procedure
  /-- 'pokrenut' criminal proceedings. -/
  proceedingsStarted : Bool
  /-- 'potvrđena optužnica'. -/
  indictmentConfirmed : Bool
  /-- The highest prison term laid down for the offence, in years (0: none). -/
  maxPrisonYears : Nat
  /-- A fine is laid down as the main penalty. -/
  fineAsMainPenalty : Bool
  /-- 'donesena osuđujuća presuda', final or not. -/
  convictingJudgment : Bool
  /-- A rule prescribes the restriction of a right as a consequence of the proceedings ('Kad je propisano da pokretanje
  krivičnog postupka ima za posljedicu ograničenje određenih prava'). -/
  restrictionPrescribed : Bool
  /-- The procedure law itself fixes another moment ('ako ovim zakonom nije drugačije određeno'). -/
  procedureLawProvidesOtherwise : Bool

/-- What the body that selects and appoints does with the case. -/
structure Handling where
  /-- It treats the pending proceedings as a ground that makes the candidate ineligible. -/
  ineligibleForProceedings : Bool

/-- 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom'. -/
def Case.LighterOffence (s : Case) : Prop :=
  (0 < s.maxPrisonYears ∧ s.maxPrisonYears ≤ 5) ∨ s.fineAsMainPenalty = true

/-- čl. 38 tač. f: "Za radno mjesto direktora Uprave policije kandidat mora ispunjavati sljedeće uvjete: …
f) da protiv njega nije pokrenut krivični postupak i potvrđena optužnica u skladu sa zakonima o krivičnom postupku u Bosni i Hercegovini".
Conditions: a candidate; proceedings started and ('i') the indictment confirmed; under one of the laws on criminal
procedure in Bosnia and Herzegovina. The offence and its penalty play no part.
The Independent Board lists only the candidates who meet the conditions (čl. 41 tač. c). So whoever selects has to treat such a candidate as ineligible.
The words on the procedure laws say how an indictment is confirmed; they are not read as giving way to those laws
(`no_conflict_if_timing_imported` is the other reading). -/
def cantonal : Norm Case Handling where
  source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .law
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24"
    article := "čl. 38 tač. f" }
  scope s := s.candidate = true ∧ s.proceedingsStarted = true ∧ s.indictmentConfirmed = true ∧
    s.procedure ≠ .foreign
  deontic := .duty fun _ c => c.ineligibleForProceedings = true

def zkpSource : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
  article := "čl. 19" }

/-- Čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove
posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima
s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je
donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."
Conditions of the second sentence: a restriction of rights prescribed as a consequence of proceedings; proceedings under
this law (čl. 1); a lighter offence; no convicting judgment yet. Until then the consequence has not begun, so nobody may
apply it (čl. 2 st. 2: before the final judgment the accused may be limited in 'drugim pravima, samo pod uvjetima koje
propisuje ovaj zakon'). The proviso of the first sentence is the exception. -/
def procedural : Norm Case Handling where
  source := zkpSource
  scope s := s.restrictionPrescribed = true ∧ s.procedure = .fbih ∧ s.proceedingsStarted = true ∧
    s.LighterOffence ∧ s.convictingJudgment = false
  exceptions := [{ source := zkpSource, holds := fun s => s.procedureLawProvidesOtherwise = true }]
  deontic := .duty fun _ c => c.ineligibleForProceedings = false

/-- A candidate against whom a municipal court in the Federation has confirmed an indictment for an offence punishable by
up to three years in prison; the trial is still running. -/
def witness : Case where
  candidate := true
  procedure := .fbih
  proceedingsStarted := true
  indictmentConfirmed := true
  maxPrisonYears := 3
  fineAsMainPenalty := false
  convictingJudgment := false
  restrictionPrescribed := true
  procedureLawProvidesOtherwise := false

/-- The witness is a candidate with a confirmed indictment, so čl. 38 tač. f makes them ineligible now. Tač. f is itself
the rule that prescribes a restriction (of the equal access to public posts, FBiH Constitution čl. II.A.2) because of the
proceedings, the offence carries at most three years and there is no judgment, so under čl. 19 that consequence has not
begun. The body cannot both apply it and not apply it. The laws are of two legal orders and neither gives way in its
words to the other, so no rule reconciles them. -/
theorem conflict : GenuineConflict cantonal procedural := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩
  · refine ⟨⟨rfl, rfl, rfl, Or.inl ⟨by decide, by decide⟩, rfl⟩, ?_⟩
    intro e he h
    cases List.mem_singleton.1 he
    cases h
  · intro c ⟨h1, h2⟩
    have h1 : c.ineligibleForProceedings = true := h1
    have h2 : c.ineligibleForProceedings = false := h2
    rw [h1] at h2
    cases h2
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: the two collide only for a lighter offence, before the convicting judgment, in proceedings under the FBiH
law. For graver offences both begin with the confirmed indictment. -/
theorem collision_only_if {s : Case} (h : Collide cantonal procedural s) :
    s.LighterOffence ∧ s.convictingJudgment = false ∧ s.procedure = .fbih :=
  ⟨h.2.1.1.2.2.2.1, h.2.1.1.2.2.2.2, h.2.1.1.2.1⟩

/-- Control: if tač. f were no restriction of a right in the sense of čl. 19 (only a condition of a post), nothing would
collide. -/
theorem no_collision_if_no_restriction {s : Case} (h : s.restrictionPrescribed = false) :
    ¬ Collide cantonal procedural s := by
  intro hc
  have h' : s.restrictionPrescribed = true := hc.2.1.1.1
  rw [h] at h'
  cases h'

/-- The reading not taken: the words on the laws on criminal procedure in tač. f also take over the moment of čl. 19. -/
def cantonalTimingImported : Norm Case Handling :=
  { cantonal with exceptions := [{ source := zkpSource, holds := fun s => procedural.applies s }] }

/-- Control: on that reading there is no conflict. It is not the text's: tač. f names its own moment, the confirmed
indictment, which would have no effect for lighter offences, and tač. e deals with convictions separately
("da mu nije pravomoćnom presudom izrečena krivično pravna sankcija"). -/
theorem no_conflict_if_timing_imported : ¬ GenuineConflict cantonalTimingImported procedural := by
  intro ⟨_, hc, _⟩
  exact hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1

end BihLaw.Findings.Bih3304CrossCheck
