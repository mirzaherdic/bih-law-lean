import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3475: making or obtaining instructions or means for entering a computer system: a fine or up to two years (čl. 360 st. 3) vs a fine or up to six months (čl. 411 st. 4)

Krivični zakonik Republike Srpske (64/17 to 78/26; the text composed in corpus/ from the gazettes, no official consolidated text). Formalized in MH-2467.

The law: 'Kaznom iz stava 2. ovog člana kazniće se ko izradi, pribavi, proda ili da na korištenje uputstvo ili sredstvo koje je namijenjeno za ulaženje u kompjuterski sistem.'
(čl. 360 st. 3; st. 2: 'novčanom kaznom ili kaznom zatvora do dvije godine'). 'Kaznom iz stava 1. ovog člana kazniće se i ko izradi, pribavi, proda ili da na korištenje uputstvo
ili sredstvo koje je namijenjeno za ulaženje u kompjuterski sistem.' (čl. 411 st. 4; st. 1: 'novčanom kaznom ili kaznom zatvora do šest mjeseci').

Modelling choices.
* The two paragraphs name the same acts and the same object in the same words, so their conditions are equal and specialis has nothing to order.
* The heading of čl. 360 speaks of means 'namijenjenih za izvršenje krivičnih djela', and its st. 1 and 2 ask that the offender knows of that purpose. St. 3 does not repeat it. Were
  it read into st. 3, čl. 360 st. 3 would be the narrower rule and prevail: `settled_if_criminal_purpose`. Not taken: st. 3 describes the purpose itself ('za ulaženje u kompjuterski sistem').
* One offence: the same person, act and thing, and the same danger, a system entered; neither paragraph names a harm that the other leaves out. The chapters differ (public order;
  computer data), which decides nothing alone.
* Mitigation (čl. 53, 54) lowers floors only; the sentence of the witness is above a ceiling.
* Conduct: the punishment determined for the act. A band is read as a permission for the court to choose within it and a duty to stay within it (čl. 52 st. 1:
  'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* One offence described twice, or two (čl. 56 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two,
  each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two, and neither article names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3475

/-- Conduct: the main punishment determined for the act (one only, čl. 44 st. 4). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- What the offender does with the instruction or the means (both paragraphs). -/
inductive Act where
  /-- 'izradi' -/
  | makes
  /-- 'pribavi' -/
  | obtains
  /-- 'proda' -/
  | sells
  /-- 'da na korištenje' -/
  | givesForUse
  | other
  deriving DecidableEq, Repr

/-- A person deals with an instruction or a means, with intent (čl. 28 st. 2: negligence is punished only where the law says so). -/
structure Case where
  act : Act
  /-- 'uputstvo ili sredstvo koje je namijenjeno za ulaženje u kompjuterski sistem' (both paragraphs). -/
  meantForEntering : Bool
  /-- The offender knows that it is meant for committing an offence (čl. 360 heading, st. 1 and 2; not in st. 3). -/
  knownCriminalPurpose : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 360 st. 3, word for word those of čl. 411 st. 4. -/
def EntryMeans (s : Case) : Prop := s.act ≠ .other ∧ s.meantForEntering = true

/-- Čl. 360 st. 3, quoted above. The court may impose the penalty of st. 2: a fine or up to two years. -/
def means360 : Norm Case Punishment :=
  { source := kzSource "čl. 360 st. 3, st. 2"
    scope := EntryMeans
    deontic := .permission fun _ p => fineOrPrisonTo 24 p }

/-- Čl. 411 st. 4, quoted above. The court must stay within the penalty of st. 1: a fine or up to six months. -/
def means411 : Norm Case Punishment :=
  { source := kzSource "čl. 411 st. 4, st. 1"
    scope := EntryMeans
    deontic := .duty fun _ p => fineOrPrisonTo 6 p }

/-- Witness: a person sells a program made for entering other people's computer systems, knowing what it is for. -/
def witness : Case := { act := .sells, meantForEntering := true, knownCriminalPurpose := true }

theorem witness_entryMeans : EntryMeans witness := ⟨by decide, rfl⟩

theorem collide : Collide means360 means411 witness :=
  ⟨Norm.applies_of_no_exceptions rfl witness_entryMeans, Norm.applies_of_no_exceptions rfl witness_entryMeans,
    .prison 12, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a person sells a program made for entering computer systems. Čl. 360 st. 3 and čl. 411 st. 4 both describe exactly that sale. One year of prison is allowed
by the first and above the ceiling of the second. The conditions are the same, so neither paragraph is the special one. -/
theorem conflict : GenuineConflict means360 means411 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading that would order the two paragraphs -/

/-- Čl. 360 st. 3 with the known criminal purpose of its heading and of st. 1 and 2 read into it. -/
def means360Purpose : Norm Case Punishment :=
  { means360 with scope := fun s => EntryMeans s ∧ s.knownCriminalPurpose = true }

/-- Not taken: on that reading čl. 360 st. 3 is the special rule and prevails. -/
theorem settled_if_criminal_purpose : Settled means360Purpose means411 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with knownCriminalPurpose := false }, ⟨by decide, rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za
svako od tih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `means360`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `means360`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := means360.source
    scope := means360.scope
    exceptions := means360.exceptions
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 24 f.punishment }

/-- `means411`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := means411.source
    scope := means411.scope
    exceptions := means411.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 6 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3475
