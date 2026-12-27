import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3491: helping a person who has killed a highest representative of Republika Srpska to hide: one to five years (čl. 295 st. 1) vs one to eight years (čl. 333 st. 3). Rejected: čl. 295 is special

Krivični zakonik Republike Srpske (64/17 to 78/26; the text composed in corpus/ from the gazettes, no official consolidated text). Formalized in MH-2467.

The law: 'Ko učinioca krivičnog djela iz čl. 278. do 294. ovog zakonika krije, daje mu sklonište, hranu, materijal, novac ili druga sredstva, ili mu na drugi način pomaže da bi spriječio ili
otežao njegovo otkrivanje ili hvatanje, kazniće se kaznom zatvora od jedne do pet godina.' (čl. 295 st. 1). 'Ko krije učinioca krivičnog djela koje se goni po službenoj dužnosti ili mu
prikrivanjem oruđa, tragova ili na drugi način pomaže da ne bude otkriven, …' a fine or up to one year (čl. 333 st. 1); 'Ko pruži pomoć učiniocu krivičnog djela za koje je propisana kazna
zatvora preko pet godina …' a fine or up to three years (st. 2); 'Ko pruži pomoć učiniocu krivičnog djela za koje je propisana kazna doživotnog zatvora, kazniće se kaznom zatvora od jedne
do osam godina.' (st. 3).

Modelling choices.
* Čl. 333 is one offence, help to an offender after the offence. St. 1 says what the help is; st. 2 and 3 say only 'pomoć' and grade it by the penalty of the offence helped. They do not say
  'djelo iz stava 1', so this is an inference; without st. 1 'pomoć' would have no content, and st. 5 treats the three as forms of one offence.
* Every case of čl. 295 is a case of čl. 333: čl. 278 to 294 are prosecuted ex officio (none of them asks for a motion, as čl. 413 st. 2 does), and who hides the offender or helps them against
  discovery or capture helps them not to be found ('na drugi način pomaže da ne bude otkriven'). Help against capture is read into that: a second inference.
* The code itself marks čl. 295 as the special offence: the headings are the same but for 'protiv ustavnog uređenja Republike Srpske', and st. 1 lists čl. 278 to 294. Čl. 281 is the only one of
  them with life imprisonment, so čl. 333 st. 3 could meet čl. 295 in no other case; were it to prevail there, naming čl. 281 in the list would mean nothing.
* Not taken: st. 3 compared alone. Then the conditions would cross: `conflict_if_st3_alone`.
* The result, a lower ceiling for hiding this killer than for hiding another, is a matter for the legislator.
* Relatives are exempt under both (čl. 295 st. 2, čl. 333 st. 5): an exception of each.
* Conduct: the punishment determined for the act. A band is read as a permission for the court to choose within it and a duty to stay within it (čl. 52 st. 1:
  'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* One offence described twice, or two (čl. 56 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two,
  each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two, and neither article names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3491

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

/-- The offence whose perpetrator is helped. -/
structure Offence where
  /-- One of čl. 278 to 294. -/
  constitutional : Bool
  /-- Prosecuted on a motion or a private action only; none of čl. 278 to 294 is. -/
  onMotion : Bool
  /-- Life imprisonment is laid down for it. -/
  life : Bool
  /-- Prison of over five years is laid down for it. -/
  overFiveYears : Bool
  deriving DecidableEq, Repr

/-- A person helps an offender after the offence, without having promised it before (čl. 39 st. 2). -/
structure Case where
  offence : Offence
  /-- Hides the offender, shelters or supplies them, or helps in another way against discovery or capture (čl. 295 st. 1). -/
  helpsAgainstDiscoveryOrCapture : Bool
  /-- Helps by hiding tools or traces (čl. 333 st. 1). -/
  hidesToolsOrTraces : Bool
  /-- A spouse, relative or other person of čl. 295 st. 2 and čl. 333 st. 5. -/
  close : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 295 st. 1. That čl. 278 to 294 are prosecuted ex officio is a fact of the code, read and written here. -/
def ConstitutionalHelp (s : Case) : Prop :=
  (s.offence.constitutional = true ∧ s.offence.onMotion = false) ∧ s.helpsAgainstDiscoveryOrCapture = true

/-- Help to an offender (čl. 333 st. 1), the act that st. 2 and 3 grade. -/
def Help (s : Case) : Prop :=
  s.offence.onMotion = false ∧ (s.helpsAgainstDiscoveryOrCapture = true ∨ s.hidesToolsOrTraces = true)

def close295 : Exception Case := { source := kzSource "čl. 295 st. 2", holds := fun s => s.close = true }

def close333 : Exception Case := { source := kzSource "čl. 333 st. 5", holds := fun s => s.close = true }

/-- The band of čl. 333 by the offence helped: st. 3, st. 2, st. 1. -/
def band333 (o : Offence) (p : Punishment) : Prop :=
  if o.life then prisonFromTo 12 96 p else if o.overFiveYears then fineOrPrisonTo 36 p else fineOrPrisonTo 12 p

/-- Čl. 295 st. 1: the court must stay within one to five years. -/
def help295 : Norm Case Punishment :=
  { source := kzSource "čl. 295 st. 1"
    scope := ConstitutionalHelp
    exceptions := [close295]
    deontic := .duty fun _ p => prisonFromTo 12 60 p }

/-- Čl. 333 st. 1 to 3: the court may impose any sentence in the band for the offence helped. -/
def help333 : Norm Case Punishment :=
  { source := kzSource "čl. 333 st. 1, 2, 3"
    scope := Help
    exceptions := [close333]
    deontic := .permission fun s p => band333 s.offence p }

/-- Čl. 281, the killing of a highest representative: at least ten years or life imprisonment. -/
def killing281 : Offence := { constitutional := true, onMotion := false, life := true, overFiveYears := true }

/-- Aggravated murder (čl. 125): life imprisonment, not among čl. 278 to 294. -/
def murder125 : Offence := { killing281 with constitutional := false }

/-- An attack on the constitutional order (čl. 278): two to twelve years, no life imprisonment. -/
def attack278 : Offence := { killing281 with life := false }

/-- Witness: a friend hides the killer of the President of Republika Srpska in their house. -/
def witness : Case := { offence := killing281, helpsAgainstDiscoveryOrCapture := true, hidesToolsOrTraces := false, close := false }

/-- The bands do collide for the witness: seven years are allowed by čl. 333 st. 3 and above the ceiling of čl. 295 st. 1. -/
theorem collide : Collide help333 help295 witness := by
  refine ⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨⟨⟨rfl, rfl⟩, rfl⟩, ?_⟩, .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩
  · simp [help333, close333, witness]
  · simp [help295, close295, witness]

/-- Every case of čl. 295 is a case of čl. 333, and hiding another murderer falls under čl. 333 alone: čl. 295 is the special offence and prevails. -/
theorem settled : Settled help295 help333 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.2, Or.inl h.2⟩, { witness with offence := murder125 }, ⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict help333 help295 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The reading not taken -/

/-- Čl. 333 st. 3 as a rule of its own. -/
def life333 : Norm Case Punishment :=
  { source := kzSource "čl. 333 st. 3"
    scope := fun s => Help s ∧ s.offence.life = true
    exceptions := [close333]
    deontic := .permission fun _ p => prisonFromTo 12 96 p }

/-- Then the conditions would cross (help after an attack on the constitutional order; help after another murder) and nothing would order the bands. -/
theorem conflict_if_st3_alone : GenuineConflict life333 help295 :=
  ⟨witness,
    ⟨⟨⟨⟨rfl, Or.inl rfl⟩, rfl⟩, collide.1.2⟩, collide.2.1, .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with offence := murder125 }) ⟨⟨rfl, Or.inl rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := { witness with offence := attack278 }) ⟨⟨rfl, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za
svako od tih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `help333`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `help333`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := help333.source
    scope := help333.scope
    exceptions := help333.exceptions
    deontic := .permission fun s f => f.first = true ∧ band333 s.offence f.punishment }

/-- `help295`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := help295.source
    scope := help295.scope
    exceptions := help295.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 12 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3491
