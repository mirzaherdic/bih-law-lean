import BihLaw.Defeasible

/-!
# BIH-3579, blind cross-check (MH-2537)

Independent second formalization, from the claim and the corpus text only. Čl. 241 st. 2 and čl. 241a both punish the person who by
force or a threat of immediate force stops a judge, prosecutor or police officer of BiH from an official act in criminal proceedings. The
court must keep to the range of the offence (čl. 48 st. 1). The sentences used lie above a ceiling, so mitigation (čl. 49, 50) does not
matter.
-/

namespace BihLaw.Findings.Bih3579CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The main punishment for the one offence (čl. 40, čl. 41 st. 3). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison without a fine in its place, in months. Where the article names no maximum it is the general one of čl. 42 st. 1,
twenty years: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

inductive Means where
  /-- 'sila', 'fizička sila' -/
  | force
  /-- 'prijetnja da će neposredno upotrijebiti silu' -/
  | threatOfImmediateForce
  /-- another threat, or 'zastrašivanje' -/
  | otherThreatOrIntimidation
  deriving DecidableEq

structure Situation where
  /-- the victim is a 'službeno lice u institucijama Bosne i Hercegovine' (čl. 1 st. 3) -/
  officialOfBiH : Bool
  /-- the victim is a 'sudija, tužilac ili službena osoba organa za provođenje zakona' -/
  judgeProsecutorOrPolice : Bool
  /-- the duty is 'u vezi s krivičnim postupkom koji se vodi po zakonu Bosne i Hercegovine' -/
  criminalProceedings : Bool
  means : Means
  /-- the aim is to stop the official act ('kako bi spriječio') -/
  aimPrevent : Bool
  /-- the official is in fact stopped from an act taken within their powers ('spriječi') -/
  prevented : Bool
  /-- the official is in fact made to do an official act ('prisili na vršenje službene radnje') -/
  forcedToAct : Bool
  /-- st. 2: ill-treatment, light bodily injury or a threat to use a weapon -/
  aggravated : Bool
  /-- st. 3: done while the official carries out tasks of the security of BiH, an arrest of an offender or the guarding of a detainee -/
  arrestGuardOrSecurity : Bool

/-- Čl. 241 st. 2: 'Ko koristi fizičku silu, prijetnju ili zastrašivanje kako bi spriječio sudiju, tužioca ili službenu osobu organa za
provođenje zakona da vrše službenu dužnost u vezi s krivičnim postupkom koji se vodi po zakonu Bosne i Hercegovine, kaznit će se kaznom
zatvora najmanje tri godine.' No result is asked for. -/
def obstruction : Norm Situation Penalty where
  source := kz "čl. 241 st. 2, čl. 48 st. 1, čl. 42 st. 1"
  scope s := s.judgeProsecutorOrPolice = true ∧ s.criminalProceedings = true ∧ s.aimPrevent = true
  deontic := .permission fun _ p => Prison 36 240 p

/-- The ranges of čl. 241a: st. 3 'od jedne do deset godina' (also for the forms of st. 2), st. 2 'od šest mjeseci do pet godina', st. 1
'od tri mjeseca do tri godine'. -/
def ResistanceRange (s : Situation) : Penalty → Prop :=
  if s.arrestGuardOrSecurity = true then Prison 12 120 else if s.aggravated = true then Prison 6 60 else Prison 3 36

/-- Čl. 241a st. 1: 'Ko silom ili prijetnjom da će neposredno upotrijebiti silu da spriječi službeno lice u institucijama Bosne i
Hercegovine u vršenju službene radnje koju je preduzelo u okviru svojih ovlaštenja ili ga na isti način prisili na vršenje službene
radnje'. St. 4 lets the court release a provoked offender from punishment; it moves no ceiling. -/
def resistance : Norm Situation Penalty where
  source := kz "čl. 241a st. 1, 2 i 3, čl. 48 st. 1"
  scope s := s.officialOfBiH = true ∧ s.means ≠ .otherThreatOrIntimidation ∧ (s.prevented = true ∨ s.forcedToAct = true)
  deontic := .duty fun s p => ResistanceRange s p

/-- In the courtroom of the Court of BiH a man holds the prosecutor back by force, and the prosecutor cannot present the evidence. No one
is ill-treated or hurt, no weapon is named. -/
def witness : Situation :=
  { officialOfBiH := true, judgeProsecutorOrPolice := true, criminalProceedings := true, means := .force, aimPrevent := true
    prevented := true, forcedToAct := false, aggravated := false, arrestGuardOrSecurity := false }

/-- By force a man stops officers of a police body of BiH who arrest the accused on an order of the court in pending criminal proceedings. -/
def witnessArrest : Situation := { witness with arrestGuardOrSecurity := true }

/-- Only čl. 241a: a customs officer is stopped by force from an inspection. -/
def customsInspection : Situation := { witness with judgeProsecutorOrPolice := false, criminalProceedings := false }

/-- Only čl. 241: the force is used and the prosecutor goes on all the same. -/
def forceFails : Situation := { witness with prevented := false }

/-- The conditions cross, and no clause gives one article priority. `forceFails` differs from `witness` in the result alone, so the
conditions cross also when force, threat and intimidation, or the kinds of victim, are compared one by one. -/
theorem unsettled : ¬ Settled obstruction resistance ∧ ¬ Settled resistance obstruction :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := forceFails)
      (by simp [obstruction, forceFails, witness]) (by simp [resistance, forceFails, witness]))
    (not_moreSpecific_of (t := customsInspection)
      (by simp [resistance, customsInspection, witness]) (by simp [obstruction, customsInspection, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The prosecutor is an official of BiH stopped by force (čl. 241a st. 1) and a prosecutor kept by force from a duty in criminal
proceedings (čl. 241 st. 2). Seven years lie in the range of čl. 241 st. 2 and above the three years of čl. 241a st. 1. -/
theorem conflict : GenuineConflict obstruction resistance := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 84, ?_, ?_⟩, unsettled⟩
  · simp [obstruction, witness]
  · simp [resistance, witness]
  · simp [Prison]
  · simp [ResistanceRange, witness, Prison]

/-- The second pair of the claim: at an arrest twelve years lie in the range of čl. 241 st. 2 and above the ten of čl. 241a st. 3. -/
theorem conflict_arrest : GenuineConflictAt obstruction resistance witnessArrest := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 144, ?_, ?_⟩, unsettled⟩
  · simp [obstruction, witnessArrest, witness]
  · simp [resistance, witnessArrest, witness]
  · simp [Prison]
  · simp [ResistanceRange, witnessArrest, witness, Prison]

/-- Čl. 241 st. 2 confined to force, or a threat of it, that does stop an official of BiH. -/
def obstructionByResult : Norm Situation Penalty :=
  { obstruction with
    scope := fun s => obstruction.scope s ∧ s.officialOfBiH = true ∧ s.means ≠ .otherThreatOrIntimidation ∧ s.prevented = true }

/-- Control, the main objection: if only the cases with a result were compared, čl. 241 st. 2 would be strictly narrower and prevail.
The article does not ask for a result, so this reading is not taken. -/
theorem settled_if_result_required : Settled obstructionByResult resistance :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.2.2.1, Or.inl h.2.2.2⟩, customsInspection,
      by simp [resistance, customsInspection, witness],
      by simp [obstructionByResult, obstruction, customsInspection, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 53 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
force against the same official and the same official act stopped. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 36 240 a ∧ ResistanceRange witness b :=
  ⟨.prison 84, .prison 36, by simp [Prison], by simp [ResistanceRange, witness, Prison]⟩

end BihLaw.Findings.Bih3579CrossCheck
