import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2265: hate speech in a medium that incites ethnic hatred and endangers public order: a fine or up to three years (čl. 363 st. 2) vs three months to three years (čl. 163 st. 1). Rejected: two offences

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1622.

The law: 'Ko grubo kršeći standarde profesionalnog ponašanja medija i novinara, koristi huškački ili govor mržnje ili govor koji očito poziva ili potiče na nasilje, narodnosne ili
etničke sukobe i time dovede do ugrožavanja javnog reda ili mira, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 363 st. 2). 'Ko javno izaziva ili raspaljuje
narodnosnu, rasnu ili vjersku mržnju, razdor ili netrpeljivost među konstitutivnim narodima i ostalima koji žive u Federaciji,kaznit će se kaznom zatvora od tri mjeseca do tri
godine.' (čl. 163 st. 1).

Modelling choices.
* One offence described twice, or two? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act": two, where each description takes in a harm
  present in the act that the other leaves out. Here each does.
  - Čl. 363 st. 2 needs a result, public order or peace endangered. Čl. 163 st. 1 is complete without it; čl. 163 st. 4 names disorder as something further, with a graver band.
  - Čl. 163 st. 1 takes in the hatred among the constituent peoples and the others, a harm to the constitutional order. Čl. 363 st. 2 names hate speech and calls for ethnic
    conflict as ways of speaking, on any ground and against anyone; the harm it asks for is the endangered order, not the hatred raised.
  The law attaches something to that interest: a prison sentence up to one year for an offence 'protiv ustavnog poretka Federacije' is not replaced by a fine (čl. 43a st. 4).
* So čl. 54 st. 1 has a sentence determined for each offence within its own band: `not_genuine`.
* Were they one offence, the conditions would cross as the articles are worded and the bands collide on a fine: `conflict_if_one`. If the words of čl. 363 st. 2 were then compared
  one by one, a medium's call for conflict among the peoples of the Federation would be the narrower case and čl. 363 would prevail: `settled_if_one_and_call_compared`.
  Neither reading is taken.
* Mitigation (čl. 51 st. 1 tač. e) lowers the floor of čl. 163 st. 1 to 30 days of prison, never to a fine; the floor is written so.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide. Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence.
-/

namespace BihLaw.Findings.Bih2265

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A person speaks to the public. -/
structure Case where
  /-- In gross breach of the professional standards of media and journalists (čl. 363 st. 2). -/
  grossBreachOfMediaStandards : Bool
  /-- Inflammatory or hate speech, on whatever ground (čl. 363 st. 2). -/
  hateSpeech : Bool
  /-- Speech that plainly calls for or encourages violence, national or ethnic conflict (čl. 363 st. 2). -/
  callsForViolenceOrConflict : Bool
  /-- Public order or peace is endangered by it (čl. 363 st. 2). -/
  endangersPublicOrder : Bool
  /-- It publicly incites national, racial or religious hatred among the constituent peoples and others in the Federation (čl. 163 st. 1). -/
  incitesHatredAmongPeoples : Bool
  deriving Repr

/-- Čl. 363 st. 2, quoted above. The court may impose a fine or up to three years. -/
def mediaSpeech : Norm Case Punishment :=
  { source := kzSource "čl. 363 st. 2"
    scope := fun s => s.grossBreachOfMediaStandards = true ∧ (s.hateSpeech = true ∨ s.callsForViolenceOrConflict = true) ∧
      s.endangersPublicOrder = true
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 163 st. 1, quoted above. The court must stay with prison up to three years (floor as lowered by mitigation). -/
def incitement : Norm Case Punishment :=
  { source := kzSource "čl. 163 st. 1"
    scope := fun s => s.incitesHatredAmongPeoples = true
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-! ## Two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 363 st. 2. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 363 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := mediaSpeech.source
    scope := mediaSpeech.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The band of čl. 163 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := incitement.source
    scope := incitement.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 1 36 f.punishment }

/-- Two offences: each band bounds the sentence for its own, so nothing collides in any case. -/
theorem no_collision (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

/-- So the two bands are no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict firstIfTwo secondIfTwo :=
  fun ⟨s, h, _⟩ => no_collision s h

/-! ## Were they one offence -/

/-- The case of the finding: a broadcaster spreads ethnic hatred in a programme, and public order is endangered. -/
def witness : Case :=
  { grossBreachOfMediaStandards := true, hateSpeech := true, callsForViolenceOrConflict := true, endangersPublicOrder := true,
    incitesHatredAmongPeoples := true }

/-- A speaker at a rally does it: čl. 163 only. -/
def rally : Case := { witness with grossBreachOfMediaStandards := false }

/-- The programme stirs up hatred of homosexual people: čl. 363 only. -/
def otherGround : Case := { witness with incitesHatredAmongPeoples := false }

/-- Not taken: with one sentence for the act, a fine is allowed by čl. 363 st. 2 and forbidden by čl. 163 st. 1, and nothing orders the two. -/
theorem conflict_if_one : GenuineConflict mediaSpeech incitement :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherGround) ⟨rfl, Or.inl rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := rally) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 363 st. 2, only a call for conflict that raises hatred among the peoples of the Federation. -/
def mediaCall : Norm Case Punishment :=
  { mediaSpeech with
    scope := fun s => s.grossBreachOfMediaStandards = true ∧ s.callsForViolenceOrConflict = true ∧
      s.incitesHatredAmongPeoples = true ∧ s.endangersPublicOrder = true }

/-- Not taken either: compared by that case alone, čl. 363 st. 2 is strictly narrower and prevails. -/
theorem settled_if_one_and_call_compared : Settled mediaCall incitement :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2.1, rally, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2265
