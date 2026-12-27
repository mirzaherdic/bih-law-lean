import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3574: the organiser of a group for drug trafficking (at least five years, state Krivični zakon čl. 195 st. 2) or for smuggling goods (at least three, čl. 215 st. 1) vs the organiser of a group for organised crime that acted (at least ten years or long-term prison, čl. 250 st. 3)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2452.

Modelling choices.
* Conduct: the punishment the court fixes for the organiser. Čl. 48 st. 1 lets it choose within the band (permission) and binds it to the band (duty). Prison is at most 20 years (čl. 42 st. 1), long-term prison 21 to 45
  years (čl. 42b st. 1). Mitigation (čl. 49, 50) lowers the floors; the witness has no ground for it.
* One offence or two: one person organises one group. Čl. 250 st. 3 adds that the group lasts, acts for gain and has committed or tried an offence; čl. 195 st. 2 and 215 st. 1 name nothing in that act that čl. 250 leaves out. The
  offence the group committed is punished on its own. The other reading is `no_collision_if_two`.
* Specialty. The conditions cross: čl. 195 st. 2 needs the aim of drug trafficking and has also the group that is not lasting or has done nothing yet; čl. 250 st. 3 needs a lasting group that acted, but has any offence ('krivično djelo propisano zakonom Bosne i
  Hercegovine', a class, compared whole). If only groups for drugs are compared, čl. 250 st. 3 is the graver stage and prevails (`settled_if_graver_stage`); if only groups for organised crime that acted, čl. 195 st. 2 is the special rule for drugs
  and prevails (`settled_if_drugs_special`). The text states neither.
* Clauses. St. 1, 2 and 4 of čl. 250 give way where a heavier penalty is laid down; st. 3 has no clause. Where the law wants čl. 250 to take over from a special rule on organising, it says so (čl. 189a st. 3, smuggling of persons);
  čl. 195 and 215 have no such reference.
* An adult offender of at least 21 (čl. 42 st. 3, 42b st. 3).
-/

namespace BihLaw.Findings.Bih3574

/-- What the group was organised for. -/
inductive Aim where
  /-- The offence of čl. 195 st. 1, international traffic in drugs (at least three years). -/
  | drugs
  /-- Organised smuggling of goods past the customs (čl. 214, 215). -/
  | goods
  /-- Another offence of the laws of BiH. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The person organised the group. -/
  organises : Bool
  /-- The person leads it in some way ('bilo kako rukovodi', čl. 250 st. 3). -/
  leads : Bool
  aim : Aim
  /-- At least three persons linked to commit offences (čl. 1 st. 20, 'grupa ljudi'). -/
  groupOfPeople : Bool
  /-- 'grupa za organizirani kriminal' (čl. 1 st. 22): three or more, lasting, by agreement, for offences punishable by over three years, for gain. -/
  organisedCrime : Bool
  /-- The group 'zajedničkim djelovanjem učini ili pokuša krivično djelo propisano zakonom Bosne i Hercegovine' (čl. 250 st. 3). -/
  acted : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The punishment fixed for the organiser. -/
inductive Sentence where
  | prison (months : Nat)
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- 'kaznom zatvora najmanje …': from `lo` months to 20 years. -/
def prisonFrom (lo : Nat) : Sentence → Prop
  | .prison m => lo ≤ m ∧ m ≤ 240
  | .longTerm _ => False

/-- The same, or 'dugotrajnim zatvorom', 21 to 45 years. -/
def prisonFromOrLong (lo : Nat) : Sentence → Prop
  | .prison m => lo ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23",
    article }

/-- The band of čl. 195 st. 2: at least five years; one with mitigation (čl. 50 st. 1 tač. b). -/
def bandDrugs (s : Case) (c : Sentence) : Prop := prisonFrom (if s.mitigated then 12 else 60) c

/-- The band of čl. 215 st. 1: at least three years; one with mitigation. -/
def bandGoods (s : Case) (c : Sentence) : Prop := prisonFrom (if s.mitigated then 12 else 36) c

/-- The band of čl. 250 st. 3: at least ten years or long-term prison; five years with mitigation (čl. 50 st. 1 tač. a). -/
def bandOrganised (s : Case) (c : Sentence) : Prop := prisonFromOrLong (if s.mitigated then 60 else 120) c

/-- Čl. 195 st. 2: "Ko organizira grupu ljudi radi učinjenja krivičnog djela iz stava 1. ovog člana, ili ko postane članom takve organizirane grupe ljudi, kaznit će se kaznom zatvora
najmanje pet godina." Its first alternative, the organiser: a group of people (čl. 1 st. 20) for the offence of st. 1. Nothing is asked about what the group did. -/
def drugOrganiser : Norm Case Sentence :=
  { source := kzSource "čl. 195 st. 2"
    scope := fun s => s.organises = true ∧ s.groupOfPeople = true ∧ s.aim = .drugs
    deontic := .permission bandDrugs }

/-- Čl. 215 st. 1: "Ko organizira grupu ljudi ili drugo udruženje za organizirano krijumčarenje, ili mrežu preprodavača ili posrednika za prodaju ili za rasturanje neocarinjene robe, kaznit će
se kaznom zatvora najmanje tri godine." Encoded: a group of people for smuggling; the network of dealers, a further alternative, is left out; it would only add cases outside čl. 250. -/
def goodsOrganiser : Norm Case Sentence :=
  { source := kzSource "čl. 215 st. 1"
    scope := fun s => s.organises = true ∧ s.groupOfPeople = true ∧ s.aim = .goods
    deontic := .permission bandGoods }

/-- Čl. 250 st. 3: "Ko organizira ili bilo kako rukovodi grupom za organizirani kriminal koja zajedničkim djelovanjem učini ili pokuša krivično djelo propisano zakonom Bosne i Hercegovine, kaznit će se
kaznom zatvora najmanje deset godina ili dugotrajnim zatvorom." All its conditions are encoded; every group for organised crime is a group of people (čl. 1 st. 20, 22). -/
def crimeOrganiser : Norm Case Sentence :=
  { source := kzSource "čl. 250 st. 3"
    scope := fun s => (s.organises = true ∨ s.leads = true) ∧ s.groupOfPeople = true ∧ s.organisedCrime = true ∧ s.acted = true
    deontic := .duty bandOrganised }

/-- Witness: the organiser of a lasting group of four that acts for gain and has sold drugs abroad. -/
def witness : Case :=
  { organises := true, leads := true, aim := .drugs, groupOfPeople := true, organisedCrime := true, acted := true, mitigated := false }

/-- The same for a group that has carried goods whose import needs a permit past the customs (čl. 214 st. 2: up to five years). -/
def goodsWitness : Case := { witness with aim := .goods }

theorem collide : Collide drugOrganiser crimeOrganiser witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [drugOrganiser, witness]), Norm.applies_of_no_exceptions rfl (by simp [crimeOrganiser, witness]),
    .prison 84, by simp [bandDrugs, prisonFrom, witness], by simp [bandOrganised, prisonFromOrLong, witness]⟩

/-- The witness in words: someone organises and leads a group of four that has lasted for a year, lives from international drug sales and has carried several out. There is no ground for mitigation. They organised a group of
people for the offence of čl. 195 st. 1 (čl. 195 st. 2: at least five years) and a group for organised crime that committed an offence of the laws of BiH (čl. 250 st. 3: at least ten). Seven years are allowed by the first and below the
floor of the second. Neither provision names the other or gives way. -/
theorem conflict : GenuineConflict drugOrganiser crimeOrganiser :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with acted := false }) (by simp [drugOrganiser, witness]) (by simp [crimeOrganiser]))
      (not_moreSpecific_of (t := { witness with aim := .other }) (by simp [crimeOrganiser, witness]) (by simp [drugOrganiser]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same with čl. 215 st. 1: the organiser of a lasting group that has smuggled restricted goods. Seven years again. -/
theorem conflict_goods : GenuineConflict goodsOrganiser crimeOrganiser :=
  ⟨goodsWitness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [goodsOrganiser, goodsWitness, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [crimeOrganiser, goodsWitness, witness]),
      .prison 84, by simp [bandGoods, prisonFrom, goodsWitness, witness], by simp [bandOrganised, prisonFromOrLong, goodsWitness, witness]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { goodsWitness with acted := false }) (by simp [goodsOrganiser, goodsWitness, witness]) (by simp [crimeOrganiser]))
      (not_moreSpecific_of (t := { witness with aim := .other }) (by simp [crimeOrganiser, witness]) (by simp [goodsOrganiser]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Readings not taken -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Sentence) : Norm S Sentence :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Organisers of groups for drug trafficking, by whether the group is one for organised crime that acted. -/
def drugGroup (a : Bool) : Case := { witness with organisedCrime := a, acted := a }

/-- Only groups for drugs compared: čl. 250 st. 3 is the graver stage and prevails. -/
theorem settled_if_graver_stage : Settled (onPart drugGroup crimeOrganiser) (onPart drugGroup drugOrganiser) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => by simp [onPart, drugOrganiser, drugGroup, witness], false, by simp [onPart, drugOrganiser, drugGroup, witness],
      by simp [onPart, crimeOrganiser, drugGroup]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Organisers of groups for organised crime that acted, by the aim. -/
def actedGroup (a : Aim) : Case := { witness with aim := a }

/-- Only groups for organised crime that acted compared: čl. 195 st. 2 is the special rule for drugs and prevails. -/
theorem settled_if_drugs_special : Settled (onPart actedGroup drugOrganiser) (onPart actedGroup crimeOrganiser) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => by simp [onPart, crimeOrganiser, actedGroup, witness], .other, by simp [onPart, crimeOrganiser, actedGroup, witness],
      by simp [onPart, drugOrganiser, actedGroup]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence fixed for one of two offences: `first` tells whether it is the one for čl. 195 st. 2. -/
structure Fixing where
  first : Bool
  sentence : Sentence

/-- The band of čl. 195 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := drugOrganiser.source, scope := drugOrganiser.scope
    deontic := .permission fun s f => f.first = true ∧ bandDrugs s f.sentence }

/-- The band of čl. 250 st. 3, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := crimeOrganiser.source, scope := crimeOrganiser.scope
    deontic := .duty fun s f => f.first = false → bandOrganised s f.sentence }

/-- On the reading not taken (two offences) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3574
