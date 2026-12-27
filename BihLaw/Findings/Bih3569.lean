import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3569: destroying a religious institution or a historical monument in war: one to ten years (čl. 183 st. 1) vs at least ten years or long-term imprisonment (čl. 179). Rejected: čl. 183 is special

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23;
37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2451.

The law: 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog sukoba uništava kulturne, historijske ili religijske spomenike, građevine ili ustanove namijenjene
nauci, umjetnosti, odgoju, humanitarnim ili religijskim ciljevima, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 183 st. 1). 'Ko za vrijeme rata ili oružanog sukoba naredi da
se povrijede zakoni ili običaji rata ili ih sam povrijedi, kaznit će se kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora.' (čl. 179 st. 1). 'Povrede zakona ili običaja
rata iz stava 1. ovog člana uključuju: … d) pljenidbu, uništavanje ili namjerno oštećenje ustanova namijenjenih vjerskim, dobrotvornim ili obrazovnim potrebama, nauci i umjetnosti,
historijskih spomenika i naučnih i umjetničkih djela' (čl. 179 st. 2).

Modelling choices.
* Čl. 179 lays down one offence, in st. 1: any breach of the laws or customs of war. St. 2 has no penalty and only gives examples ('uključuju').
* Whoever destroys a monument or an institution in war 'kršeći pravila međunarodnog prava' breaches the laws or customs of war. This is an inference: the two articles use different words
  for the rules broken. So every case of čl. 183 is a case of čl. 179 st. 1 (`narrower`), and čl. 183, the special rule, displaces čl. 179 (as BIH-2244, 2250, 2261 in the FBiH code).
* Tač. d) keeps a use beside čl. 183: seizure and damage, and works of science and art (`damaged`). Compared alone, apart from the offence it illustrates, it would cross with čl. 183 and
  nothing would order them: `conflict_if_item_alone`. That reading is not taken.
* Situation: the offender's own act; an order is in čl. 179 st. 1 and, for čl. 183, outside the comparison. Objects under special protection (čl. 183 st. 2) are BIH-3570.
* Conduct: the punishment for the act. A band is read as in BIH-0096: a permission to impose any punishment within it and a duty to stay within it (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). Both directions are compared.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the case below a floor has no mitigating circumstances, and long-term imprisonment above a ceiling is not touched by it.
* One act of parliament: posterior does not order its provisions, and none of them names the other or yields to it.
-/

namespace BihLaw.Findings.Bih3569

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The punishment for the act: prison in months (čl. 42: at most twenty years), or long-term imprisonment (čl. 42b). -/
inductive Punishment where
  | prison (months : Nat)
  | longTerm (years : Nat)

/-- Prison from `lo` to `hi` months; no long-term imprisonment. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ hi
  | .longTerm _ => False

/-- 'Kaznom zatvora najmanje … ili kaznom dugotrajnog zatvora': prison from `lo` months to twenty years, or long-term imprisonment. -/
def prisonOrLongTerm (lo : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

inductive Object where
  /-- A building or institution for religious purposes, in both lists. -/
  | religious
  /-- Institutions for science, art or education, in both lists. -/
  | scienceArtEducation
  /-- Humanitarian (čl. 183) or charitable (čl. 179) institutions. -/
  | humanitarian
  /-- A historical monument, in both lists. -/
  | historicalMonument
  /-- A cultural monument that is not a historical one: čl. 183 only. -/
  | culturalMonument
  /-- A work of science or art: čl. 179 st. 2 tač. d) only. -/
  | work
  /-- Anything else. -/
  | other
  deriving DecidableEq

inductive Act where
  | destroys
  | damages
  | seizes
  /-- Another breach of the laws of war. -/
  | another
  deriving DecidableEq

structure Case where
  /-- 'Za vrijeme rata ili oružanog sukoba'. -/
  war : Bool
  /-- The act breaches the rules of international law on war ('pravila međunarodnog prava', čl. 183; 'zakoni ili običaji rata', čl. 179). -/
  breach : Bool
  object : Object
  act : Act

/-- The objects of čl. 183 st. 1. -/
def In183 (o : Object) : Prop := o ≠ .work ∧ o ≠ .other

/-- The objects of čl. 179 st. 2 tač. d). -/
def InItem (o : Object) : Prop := o ≠ .culturalMonument ∧ o ≠ .other

def Scope183 (s : Case) : Prop := s.war = true ∧ s.breach = true ∧ s.act = .destroys ∧ In183 s.object

def Scope179 (s : Case) : Prop := s.war = true ∧ s.breach = true

/-- Čl. 183 st. 1: the court may impose any punishment from one to ten years. -/
def monumentMay : Norm Case Punishment :=
  { source := kzSource "čl. 183 st. 1", scope := Scope183, deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 183 st. 1: the court must stay between one and ten years. -/
def monumentMust : Norm Case Punishment :=
  { monumentMay with deontic := .duty fun _ p => prisonFromTo 12 120 p }

/-- Čl. 179 st. 1 (with st. 2): the court must impose at least ten years or long-term imprisonment. -/
def warLawMust : Norm Case Punishment :=
  { source := kzSource "čl. 179 st. 1", scope := Scope179, deontic := .duty fun _ p => prisonOrLongTerm 120 p }

/-- Čl. 179 st. 1 (with st. 2): the court may impose any of these punishments. -/
def warLawMay : Norm Case Punishment :=
  { warLawMust with deontic := .permission fun _ p => prisonOrLongTerm 120 p }

/-- Witness: a soldier blows up a mosque without military need. -/
def witness : Case := { war := true, breach := true, object := .religious, act := .destroys }

/-- The same mosque damaged: čl. 179 only. -/
def damaged : Case := { witness with act := .damages }

/-- A cultural monument that is not a historical one, destroyed: not in tač. d). -/
def cultural : Case := { witness with object := .culturalMonument }

/-- The bands do collide: five years are allowed by čl. 183 st. 1 and below the floor of čl. 179. -/
theorem collide : Collide monumentMay warLawMust witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 60, ⟨by decide, by decide⟩, fun h => absurd (show 120 ≤ 60 ∧ 60 ≤ 240 from h).1 (by decide)⟩

/-- Every case of čl. 183 st. 1 is a case of čl. 179 st. 1, and not the other way round. -/
theorem narrower : (∀ s, Scope183 s → Scope179 s) ∧ ∃ s, Scope179 s ∧ ¬ Scope183 s :=
  ⟨fun _ h => ⟨h.1, h.2.1⟩, damaged, ⟨rfl, rfl⟩, fun h => Act.noConfusion h.2.2.1⟩

/-- Čl. 183 is the special rule and prevails (a punishment below the floor of čl. 179). -/
theorem settled : Settled monumentMay warLawMust :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same for a punishment čl. 179 allows and čl. 183 forbids (long-term imprisonment). -/
theorem settled_ceiling : Settled monumentMust warLawMay :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the bands are no genuine conflict in any situation, in either direction. -/
theorem no_conflict : ¬ GenuineConflict monumentMay warLawMust ∧ ¬ GenuineConflict monumentMust warLawMay :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_ceiling) h⟩

/-! ## The reading not taken -/

/-- Čl. 179 st. 2 tač. d) as a rule of its own, with the band of st. 1. -/
def itemAlone : Norm Case Punishment :=
  { source := kzSource "čl. 179 st. 2 tač. d"
    scope := fun s => s.war = true ∧ s.breach = true ∧ s.act ≠ .another ∧ InItem s.object
    deontic := .duty fun _ p => prisonOrLongTerm 120 p }

/-- Then the conditions would cross (a cultural monument destroyed; a mosque damaged) and nothing would order the bands. -/
theorem conflict_if_item_alone : GenuineConflict monumentMay itemAlone :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide, by decide⟩,
      .prison 60, ⟨by decide, by decide⟩, fun h => absurd (show 120 ≤ 60 ∧ 60 ≤ 240 from h).1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := cultural) ⟨rfl, rfl, rfl, by decide, by decide⟩ (fun h => h.2.2.2.1 rfl))
      (not_moreSpecific_of (t := damaged) ⟨rfl, rfl, by decide, by decide, by decide⟩ (fun h => Act.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := monumentMay.source, scope := monumentMay.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := warLawMust.source, scope := warLawMust.scope
    deontic := .duty fun _ f => f.first = false → prisonOrLongTerm 120 f.punishment }

/-- On that reading nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3569
