import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3573: smuggling of persons by a member of a group for organised crime: three to 15 years (state Krivični zakon čl. 189 st. 3) vs at least five (čl. 189a st. 3 with čl. 250 st. 2)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2452.

Modelling choices.
* What čl. 189a st. 3 refers to. It applies 'odredbe iz člana 250.' to the organiser of a group 'koji su počinili djela iz stava (1) ovog člana', that is, of a group organised to smuggle persons, 'i njihove
  pripadnike'. Read here: the members are punished for what they do in the group as čl. 250 says, so also for the smuggling itself (st. 2). If the reference covered organising and joining only,
  it would give members nothing: joining is at least one year in čl. 189a st. 2 and in čl. 250 st. 4 alike. An inference. On the other reading čl. 250 st. 2 stands alone against čl. 189 st. 3, which is then the
  special rule and prevails: `settled_if_organising_only`.
* Specialty, with the reference. The conditions cross. Čl. 189 st. 3 also has the smuggling done in a group for organised crime that was not organised for smuggling persons; čl. 250 st. 2 has
  every offence of such a member that is punishable by five years ('krivično djelo propisano zakonom Bosne i Hercegovine', a class, compared whole). Compared for the smuggling alone, the reference would make čl. 250 the narrower
  rule, and at least five years would prevail: `settled_if_smuggling_only`.
* The clause of čl. 250 st. 2, 'ako za pojedino krivično djelo nije propisana teža kazna', is an exception. Three to 15 years is not heavier than five to 20, neither by floor nor by ceiling.
* One offence: both provisions grade the same smuggling by the same circumstance, the group. Čl. 53 on several offences has nothing to join.
* Whether čl. 189a st. 3 asks for a group for organised crime (čl. 1 st. 22), as čl. 250 st. 2 does, or reaches every organised group does not matter: `conflict_if_any_group`.
* Čl. 48 st. 1 lets the court choose within the band (permission) and binds it to the band (duty). Mitigation (čl. 50 st. 1 tač. b) lowers both floors to one year; the witness has no ground for it. An adult offender.
-/

namespace BihLaw.Findings.Bih3573

/-- The group in which the offence is committed. -/
inductive Group where
  | none
  /-- 'organizirana grupa' (čl. 1 st. 21), not lasting or not for gain -/
  | organised
  /-- 'grupa za organizirani kriminal' (čl. 1 st. 22) -/
  | organisedCrime
  deriving DecidableEq, Repr

/-- What the person commits. -/
inductive Offence where
  /-- 'nedozvoljeno prevede … preko državne granice' for a benefit (čl. 189 st. 1: one to ten years) -/
  | smuggle
  /-- 'omogući boravak krijumčarenih lica' (čl. 189 st. 2: six months to five years) -/
  | stay
  /-- Another offence of the laws of BiH punishable by five years or more, with no heavier penalty than čl. 250 st. 2. -/
  | otherFive
  /-- Another one with a heavier penalty (such as čl. 186 st. 2: at least ten years). -/
  | otherHeavier
  /-- Another one punishable by less than five years. -/
  | otherLighter
  deriving DecidableEq, Repr

/-- The offences of čl. 189 st. 1 and 2. -/
def Offence.smuggling : Offence → Bool
  | .smuggle | .stay => true
  | _ => false

/-- 'za koje se može izreći kazna zatvora pet godina ili teža kazna' (čl. 250 st. 2). -/
def Offence.fiveYears : Offence → Bool
  | .otherLighter => false
  | _ => true

structure Case where
  offence : Offence
  /-- The group in which the person acts as a member. -/
  group : Group
  /-- The group was organised to commit the offence of čl. 189 (čl. 189a st. 1). -/
  groupForSmuggling : Bool
  /-- Another graver circumstance of čl. 189 st. 3: abuse of office, danger to the persons, exploitation or inhuman treatment. -/
  otherGraverForm : Bool
  /-- A smuggled person died (čl. 189 st. 5). -/
  death : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The sentence of prison, in months. -/
abbrev Sentence := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23",
    article }

/-- Čl. 189 st. 3: "Ako je djelo iz stavova (1) i (2) ovog člana počinjeno u sastavu organizirane grupe ili grupe za organizirani kriminal, zloupotrebom službenog položaja ili na način
kojim se ugrožava život, zdravlje ili sigurnost krijumčarenih lica ili je prema njima postupano u svrhu iskorištavanja ili na drugi nečovječan ili ponižavajući način, počinilac će se kazniti
kaznom zatvora od tri do petnaest godina."

Conditions encoded: an offence of st. 1 or 2; the group or one of the other circumstances. St. 5 (death, at least five years) is an exception. -/
def smugglingInGroup : Norm Case Sentence :=
  { source := kzSource "čl. 189 st. 1, 2, 3"
    scope := fun s => s.offence.smuggling = true ∧ (s.group ≠ .none ∨ s.otherGraverForm = true)
    exceptions := [{ source := kzSource "čl. 189 st. 5", holds := fun s => s.death = true }]
    deontic := .permission fun s c => (if s.mitigated then 12 else 36) ≤ c ∧ c ≤ 180 }

/-- 'ako za pojedino krivično djelo nije propisana teža kazna' (čl. 250 st. 2). -/
def heavierPenalty : Exception Case :=
  { source := kzSource "čl. 250 st. 2", holds := fun s => s.offence = .otherHeavier }

/-- Čl. 189a st. 3: "Na organizatora ili vođu organizirane grupe ili drugog udruženja koji su počinili djela iz stava (1) ovog člana i njihove pripadnike primjenjuju se odredbe iz člana 250.
(Organizirani kriminal) ovog zakona." Čl. 250 st. 2: "Ko kao pripadnik grupe za organizirani kriminal učini krivično djelo propisano zakonom Bosne i Hercegovine za koje se može izreći kazna zatvora pet
godina ili teža kazna, ako za pojedino krivično djelo nije propisana teža kazna, kaznit će se kaznom zatvora najmanje pet godina."

Conditions encoded: a member of a group for organised crime; the group organised to smuggle persons (čl. 189a st. 1); an offence punishable by five years or more; the clause as an exception.
Compliant: five to 20 years. -/
def memberByReference : Norm Case Sentence :=
  { source := kzSource "čl. 189a st. 3, čl. 250 st. 2"
    scope := fun s => s.group = .organisedCrime ∧ s.groupForSmuggling = true ∧ s.offence.fiveYears = true
    exceptions := [heavierPenalty]
    deontic := .duty fun s c => (if s.mitigated then 12 else 60) ≤ c ∧ c ≤ 240 }

/-- Witness: a member of a lasting group that lives from taking migrants over the border takes two of them over it for money. -/
def witness : Case :=
  { offence := .smuggle, group := .organisedCrime, groupForSmuggling := true, otherGraverForm := false, death := false, mitigated := false }

/-- Under čl. 189 st. 3 only: the same by a member of a group organised to sell drugs. -/
def drugGroup : Case := { witness with groupForSmuggling := false }

/-- Under the reference only: a member of the smuggling group commits another offence punishable by five years. -/
def otherOffence : Case := { witness with offence := .otherFive }

theorem collide : Collide smugglingInGroup memberByReference witness := by
  refine ⟨⟨by simp [smugglingInGroup, witness, Offence.smuggling], ?_⟩, ⟨by simp [memberByReference, witness, Offence.fiveYears], ?_⟩,
    48, by simp [witness], by simp [witness]⟩
  · intro e he
    simp only [smugglingInGroup, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [witness]
  · intro e he
    simp only [memberByReference, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he; simp [heavierPenalty, witness]

/-- The witness in words: a member of a lasting group of smugglers that acts for gain takes two migrants over the border for money; nobody is endangered and there is no ground for mitigation. The
smuggling was done 'u sastavu … grupe za organizirani kriminal' (čl. 189 st. 3), and the member of a group organised for smuggling is sent to čl. 250 (čl. 189a st. 3), whose st. 2 starts at five years. Four
years are allowed by the first and below the floor of the second. One act, each norm has cases the other lacks, and the clause of čl. 250 st. 2 does not give way. -/
theorem conflict : GenuineConflict smugglingInGroup memberByReference :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := drugGroup) (by simp [smugglingInGroup, drugGroup, witness, Offence.smuggling]) (by simp [memberByReference, drugGroup]))
      (not_moreSpecific_of (t := otherOffence) (by simp [memberByReference, otherOffence, witness, Offence.fiveYears])
        (by simp [smugglingInGroup, otherOffence, Offence.smuggling]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other readings -/

/-- The reference read for every organised group, not only one for organised crime. -/
def memberOfAnyGroup : Norm Case Sentence :=
  { memberByReference with scope := fun s => s.group ≠ .none ∧ s.groupForSmuggling = true ∧ s.offence.fiveYears = true }

/-- The conflict stays. -/
theorem conflict_if_any_group : GenuineConflict smugglingInGroup memberOfAnyGroup :=
  ⟨witness, ⟨collide.1, ⟨by simp [memberOfAnyGroup, witness, Offence.fiveYears], collide.2.1.2⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := drugGroup) (by simp [smugglingInGroup, drugGroup, witness, Offence.smuggling]) (by simp [memberOfAnyGroup, drugGroup]))
      (not_moreSpecific_of (t := otherOffence) (by simp [memberOfAnyGroup, otherOffence, witness, Offence.fiveYears])
        (by simp [smugglingInGroup, otherOffence, Offence.smuggling]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Sentence) : Norm S Sentence :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Čl. 250 st. 2 alone, without the reference of čl. 189a st. 3. -/
def memberAlone : Norm Case Sentence :=
  { memberByReference with
    source := kzSource "čl. 250 st. 2"
    scope := fun s => s.group = .organisedCrime ∧ s.offence.fiveYears = true }

/-- Offences committed by a member of a group for organised crime. -/
def byMember (o : Offence) : Case := { witness with offence := o }

/-- Reading not taken: čl. 189a st. 3 is about organising and joining only. Čl. 250 st. 2 then has every offence of a member, čl. 189 st. 3 only the smuggling; it is narrower and prevails. -/
theorem settled_if_organising_only : Settled (onPart byMember smugglingInGroup) (onPart byMember memberAlone) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro o h
      have h : o.smuggling = true ∧ _ := h
      cases o <;> simp [onPart, memberAlone, byMember, witness, Offence.fiveYears] <;> simp [Offence.smuggling] at h,
      .otherFive, by simp [onPart, memberAlone, byMember, witness, Offence.fiveYears], by simp [onPart, smugglingInGroup, byMember, Offence.smuggling]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Smuggling by a member of a group for organised crime, by what the group was organised for. -/
def smugglingBy (g : Bool) : Case := { witness with groupForSmuggling := g }

/-- Reading not taken: only the smuggling of persons is compared. The reference is then the narrower rule by the group's aim, and at least five years prevail. -/
theorem settled_if_smuggling_only : Settled (onPart smugglingBy memberByReference) (onPart smugglingBy smugglingInGroup) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => by simp [onPart, smugglingInGroup, smugglingBy, witness, Offence.smuggling],
      false, by simp [onPart, smugglingInGroup, smugglingBy, witness, Offence.smuggling], by simp [onPart, memberByReference, smugglingBy]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3573
