import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0975, cross-check (MH-1189)

Second formalization, written without reading `BihLaw.Findings.Bih0975` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1189 and the text in `corpus/` of the Tuzla canton's Zakon o
preuzimanju prava osnivača nad JZU Klinički centar Tuzla (9/97, 1/98, 6/02, "founder law") and the FBiH Zakon o
zdravstvenoj zaštiti (46/10, 75/13, "ZZZ").

**One body.** Both articles regulate the Stručno vijeće as the director's advisory organ (founder law čl. 19 st. 1
"Savjetodavni organ direktora je Stručno vijeće"; ZZZ čl. 73 st. 1 "Stručno vijeće zdravstvene ustanove je savjetodavni
organ direktoru"), and both have the director appoint it.

**What does not collide.** That ZZZ wants a proposal of the heads of the units and the founder law names none: the
director can wait for the proposal and appoint the unit directors. The proposal is part of the conduct below, and a
council of the unit directors can meet it. The collision is in the composition: the founder law fixes who the members
are by their office, ZZZ requires both sexes to be represented equally. When the unit directors are all of one sex (or
nearly so), no council meets both.

**Does the founder law still apply?** No act repeals it. The canton's Zakon o zdravstvenoj zaštiti (12/25) čl. 221
st. (3) keeps "право управљања и руковођења" of the UKC with the competent bodies "на начин и под условима утврђеним на
дан ступања на снагу овог закона" until the founder's rights are taken over and the institution is brought into line;
čl. 19 stands in the founder law's chapter "VI. RUKOVOĐENJE". After that 12/25 čl. 67 st. (2), which repeats ZZZ čl. 73
st. 2, governs the UKC: an exception of the founder law's norm below.

**Does ZZZ bind the UKC?** It regulates health care "na teritoriji Federacije" (čl. 1) and čl. 73 speaks of every health
institution. Clinical institutions had 36 months from its entry into force to adapt (čl. 237 st. 4): an exception below,
long over. Čl. 234 st. 3 leaves the founder's rights with the earlier bodies until they are taken over, and st. 4 the
appointment of 'organe upravljanja, rukovođenja i nadzora' by the governments; the expert council is appointed by the
director and is neither, so čl. 73 does not wait for that.
-/

namespace BihLaw.Findings.Bih0975CrossCheck

open BihLaw

inductive Sex where
  | female
  | male
  deriving DecidableEq, Repr

structure Person where
  id : Nat
  sex : Sex
  deriving DecidableEq, Repr

/-- The appointment of an expert council in a health institution in the Federation. -/
structure Situation where
  /-- the institution is the JZU Univerzitetski klinički centar Tuzla -/
  ukcTuzla : Bool
  /-- the directors of its organisational units (founder law čl. 16 indent 8: the governing board appoints them) -/
  unitDirectors : List Person
  /-- the founder's rights are taken over and the institution brought into line (TK 12/25 čl. 221 st. (2), (3)) -/
  takenOverAndAligned : Bool
  /-- the day of the appointment, `YYYYMMDD` -/
  day : Nat
  deriving DecidableEq, Repr

/-- The appointment made. -/
structure Conduct where
  members : List Person
  appointedByDirector : Bool
  proposedByUnitHeads : Bool
  deriving DecidableEq, Repr

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla"
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02"
    article }

def tkHealth (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o zdravstvenoj zaštiti Tuzlanskog kantona"
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

def zzz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- TK 12/25 čl. 221 st. (3): the earlier manner and conditions of managing the UKC hold "До преузимања оснивачких права
као и усклађивања из става (2)". -/
def afterTakeover : Exception Situation :=
  { source := tkHealth "čl. 221 st. (3)", holds := fun s => s.takenOverAndAligned = true }

/-- Founder law čl. 19 st. 2 (as replaced by 6/02, in force 21. 5. 2002): "Stručno vijeće imenuje direktor i čine ga
direktori organizacionih jedinica." St. 3 lets health associates take part in the work; it makes nobody a member. -/
def unitDirectorsSit : Norm Situation Conduct :=
  { source := tk "čl. 19 st. 2"
    enacted := 20020521
    scope := fun s => s.ukcTuzla = true
    exceptions := [afterTakeover]
    deontic := .duty fun s c =>
      c.appointedByDirector = true ∧ ∀ p, p ∈ c.members ↔ p ∈ s.unitDirectors }

/-- The same sentence read as weakly as it can be: only unit directors sit, not necessarily all of them. -/
def onlyUnitDirectorsSit : Norm Situation Conduct :=
  { unitDirectorsSit with deontic := .duty fun s c =>
      c.appointedByDirector = true ∧ ∀ p ∈ c.members, p ∈ s.unitDirectors }

/-- ZZZ čl. 237 st. 4: clinical institutions bring their organisation into line "u roku od 36 mjeseci od dana stupanja
na snagu ovog zakona" (in force 10. 8. 2010, the eighth day after 2. 8. 2010). -/
def adaptationPeriod : Exception Situation :=
  { source := zzz "čl. 237 st. 4", holds := fun s => s.ukcTuzla = true ∧ s.day ≤ 20130810 }

/-- ZZZ čl. 73 st. 2: "Članove stručnog vijeća, na prijedlog šefova organizacionih jedinica zdravstvene ustanove, uz
ravnopravnu zastupljenost oba pola, imenuje direktor." It covers every health institution (st. 1; čl. 81 st. 1 extends
it to private and mixed ones). Only the least that 'ravnopravna zastupljenost oba pola' can mean is encoded: each sex
has a member. How near to equal numbers it must be is not needed. -/
def bothSexesSit : Norm Situation Conduct :=
  { source := zzz "čl. 73 st. 2"
    enacted := 20100810
    scope := fun s => 20100810 ≤ s.day
    exceptions := [adaptationPeriod]
    deontic := .duty fun _ c =>
      c.appointedByDirector = true ∧ c.proposedByUnitHeads = true ∧
      (∃ p ∈ c.members, p.sex = .female) ∧ (∃ p ∈ c.members, p.sex = .male) }

/-- An appointment at the UKC today, before the takeover, when its three unit directors are all men (the count and
the persons are only an example). -/
def witness : Situation :=
  { ukcTuzla := true, unitDirectors := [⟨1, .male⟩, ⟨2, .male⟩, ⟨3, .male⟩]
    takenOverAndAligned := false, day := 20261224 }

theorem only_applies : onlyUnitDirectorsSit.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [onlyUnitDirectorsSit, unitDirectorsSit] at he
  subst he
  simp [afterTakeover, witness]

theorem both_applies : bothSexesSit.applies witness := by
  refine ⟨by simp [bothSexesSit, witness], ?_⟩
  intro e he
  simp [bothSexesSit] at he
  subst he
  simp [adaptationPeriod, witness]

/-- Even if čl. 19 st. 2 only limits the choice to the unit directors, the two collide in the witness: no woman can be
chosen. -/
theorem conflict_weakest : GenuineConflict onlyUnitDirectorsSit bothSexesSit := by
  refine ⟨witness, ⟨only_applies, both_applies, ?_⟩,
    unsettled_of_order_ne (by simp [onlyUnitDirectorsSit, unitDirectorsSit, bothSexesSit, tk, zzz]) id id⟩
  intro c ⟨⟨_, hm⟩, ⟨_, _, ⟨p, hp, hf⟩, _⟩⟩
  have h := hm p hp
  simp [witness] at h
  rcases h with h | h | h <;> subst h <;> cases hf

/-- Witness: the director of the UKC Tuzla appoints the expert council while the directors of the organisational units
are all men. The founder law makes exactly them the council; ZZZ requires both sexes to be represented in it, equally.
Both govern: the UKC is a health institution in the Federation, its time to adapt is over, and the founder law's rule
is not yet replaced. They belong to different legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict unitDirectorsSit bothSexesSit := by
  refine ⟨witness, ⟨only_applies, both_applies, ?_⟩,
    unsettled_of_order_ne (by simp [unitDirectorsSit, bothSexesSit, tk, zzz]) id id⟩
  intro c ⟨⟨_, hm⟩, ⟨_, _, ⟨p, hp, hf⟩, _⟩⟩
  have h := (hm p).1 hp
  simp [witness] at h
  rcases h with h | h | h <;> subst h <;> cases hf

/-- The missing proposal is no collision: where the unit directors include both sexes, appointing them on the heads'
proposal meets both norms as encoded. -/
theorem compatible_when_mixed :
    ∃ c : Conduct, c.proposedByUnitHeads = true ∧ c.appointedByDirector = true ∧
      (∀ p, p ∈ c.members ↔ p ∈ [Person.mk 1 .male, Person.mk 2 .female]) ∧
      (∃ p ∈ c.members, p.sex = .female) ∧ (∃ p ∈ c.members, p.sex = .male) :=
  ⟨⟨[⟨1, .male⟩, ⟨2, .female⟩], true, true⟩, rfl, rfl, fun _ => Iff.rfl,
    ⟨⟨2, .female⟩, by simp, rfl⟩, ⟨⟨1, .male⟩, by simp, rfl⟩⟩

end BihLaw.Findings.Bih0975CrossCheck
