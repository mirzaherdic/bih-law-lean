import BihLaw.Defeasible

/-!
# BIH-3048: a fire service trainee may not be older than 25 (FBiH Zakon o zaštiti od požara i vatrogastvu čl. 108) vs no different treatment by age in access to employment (state Zakon o zabrani diskriminacije čl. 2, 3, 6)

Formalized in MH-2691. The result rests on three open terms of čl. 5 of the state law (ZZD).

**The fire law.** Čl. 108 st. 1: the civil protection bodies of a canton, municipality or city 'dužni su primati vatrogasce pripravnike'. St. 2: 'Za vatrogasca pripravnika može se primiti lice koje ispunjava uslove iz
člana 105. stav 2. ovog zakona i koje nije starije od 25 godina života.' That 'može se primiti' bars everyone else is shown by čl. 168 st. 1 tač. 16, which fines the head who takes on a person outside st. 2.

**Why st. 1 is needed.** A body that takes nobody keeps st. 2 and treats nobody better than the older candidate (`nobody_keeps_the_limit`). St. 1 closes that way out where a trainee place is being filled and a
candidate who meets st. 2 has applied.

**The state law** binds cantonal and municipal bodies (čl. 2 st. 2, čl. 6), lists 'starosna dob' (čl. 2 st. 1) and names 'pristup zaposlenju' (čl. 6 tač. a). A trainee is in employment (fire law čl. 108 st. 3:
'Lice primljeno u radni odnos kao pripravnik').

**Čl. 5** is written as exceptions: its first sentence, tač. a (temporary special measures, 'omladina' among the groups) and tač. b (a determining requirement of the occupation). Tač. d speaks of an age for ending
employment and for retirement, not for entering it; the other items do not touch the case.

**Priority.** Two legal orders, the state law no constitution, and the fire law has no clause that gives way. ZZD čl. 24 st. 1 puts it before other laws 'u postupcima po ovom zakonu'; the body that chooses a trainee is in no
such proceeding, so the clause is left out. In a suit under čl. 12 it decides (`settled_in_proceedings`).

**Modelling choices.** One place and two candidates, ages in completed years. A person of 25 years and some months is thus not counted as 'starije od 25', whichever way that is read.
-/

namespace BihLaw.Findings.Bih3048

open BihLaw

/-- A civil protection body and two candidates for a trainee's place. -/
structure Selection where
  /-- A body of a canton, municipality or city is filling a trainee's place (čl. 108 st. 1). -/
  placeToFill : Bool
  /-- Completed years of age of the first candidate. -/
  firstAge : Nat
  /-- The first candidate meets čl. 105 st. 2: school of a technical trade, fitness certified by the health institution, no criminal proceedings or conviction named there. -/
  firstMeets105 : Bool
  otherAge : Nat
  otherMeets105 : Bool
  /-- By every measure but age the first candidate is the better one and would be taken. -/
  firstIsBetter : Bool
  deriving Repr

/-- Who gets the place. -/
inductive Choice where
  | first
  | other
  | nobody
  deriving Repr, DecidableEq

/-- Čl. 108 st. 2, both conditions, for the person chosen. -/
def Eligible (s : Selection) : Choice → Prop
  | .first => s.firstMeets105 = true ∧ s.firstAge ≤ 25
  | .other => s.otherMeets105 = true ∧ s.otherAge ≤ 25
  | .nobody => False

def fireSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu", gazette := "Službene novine Federacije BiH 64/09, 77/25", article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 108 st. 1 ('dužni su primati vatrogasce pripravnike na pripravnički staž') and st. 2 ('koje ispunjava uslove iz člana 105. stav 2. ovog zakona i koje nije starije od 25 godina života'). Conditions: a place is being
filled and at least one candidate meets st. 2. Then a trainee is taken, and it is a person who meets st. 2. In force 20 October 2009; 77/25 did not touch the article. -/
def traineeLimit : Norm Selection Choice :=
  { source := fireSource "čl. 108 st. 1 i 2"
    enacted := 20091020
    scope := fun s => s.placeToFill = true ∧ (Eligible s .first ∨ Eligible s .other)
    deontic := .duty Eligible }

/-- ZZD čl. 5, first sentence. `Holds`: the limit rests on an objective and reasonable justification. -/
def justified : OpenTerm Selection :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable, and the fire law states no reason for the limit" }

/-- ZZD čl. 5 tač. a. `Holds`: the limit is such a measure, for a legitimate aim and in proportion to it. -/
def specialMeasure : OpenTerm Selection :=
  { term := "privremenih posebnih mjera"
    source := stateSource "čl. 5 tač. a"
    decidedBy := "the court in the suit of čl. 12"
    why := "whether the limit is meant to help young people into work, and whether a rule without an end date is temporary, is a judgment" }

/-- ZZD čl. 5 tač. b. `Holds`: an age of at most 25 is such a requirement, for a legitimate aim and in proportion to it. -/
def determiningRequirement : OpenTerm Selection :=
  { term := "takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := stateSource "čl. 5 tač. b"
    decidedBy := "the court in the suit of čl. 12"
    why := "whether the physical demands of the work make this age decisive, in proportion to a legitimate aim, is a judgment" }

/-- ZZD čl. 2 st. 1 ('svako isključivanje, ograničavanje ili davanje prednosti … starosna dob'), čl. 3 st. 1 ('dovedena u nepovoljniji položaj za razliku od nekog drugog lica … u sličnim situacijama'), čl. 2 st. 2 and čl. 6
tač. a ('pristup zaposlenju'). Conditions: a place is being filled; both candidates meet čl. 105 st. 2, so they are in a similar situation; they differ in age; the first would be taken but for age. Then the other may not be
preferred. Exceptions: čl. 5. -/
def equalTreatment : Norm Selection Choice :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 3 st. 1, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.placeToFill = true ∧ s.firstMeets105 = true ∧ s.otherMeets105 = true ∧ s.firstAge ≠ s.otherAge ∧ s.firstIsBetter = true
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. a", holds := fun s => specialMeasure.Holds s },
      { source := stateSource "čl. 5 tač. b", holds := fun s => determiningRequirement.Holds s }]
    deontic := .duty fun _ c => c ≠ .other }

/-- 27 and 22 years old, both fit and qualified; the older one is the better candidate. -/
def witness : Selection :=
  { placeToFill := true, firstAge := 27, firstMeets105 := true, otherAge := 22, otherMeets105 := true, firstIsBetter := true }

/-- The two laws do not settle a collision between them outside proceedings under the state law. -/
theorem unsettled : ¬ Settled traineeLimit equalTreatment ∧ ¬ Settled equalTreatment traineeLimit :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: a municipal civil protection body fills a trainee's place in its fire unit. Two candidates have the technical school, the health certificate and a clean record; the better one is 27, the other 22. Čl. 108
makes the body take a trainee and bars the person of 27, so it must take the one of 22. The state law forbids to prefer that candidate because of age, unless a court finds that čl. 5 excepts the limit. -/
theorem conflict (hj : ¬ justified.Holds witness) (hm : ¬ specialMeasure.Holds witness) (hr : ¬ determiningRequirement.Holds witness) :
    GenuineConflict traineeLimit equalTreatment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩, ⟨⟨rfl, rfl, rfl, by decide, rfl⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact hj hh
    · exact hm hh
    · exact hr hh
  · intro c hc
    cases c with
    | first => exact absurd hc.1.2 (by decide)
    | other => exact hc.2 rfl
    | nobody => exact hc.1

/-! ## Controls -/

/-- Where čl. 5 excepts the limit, on any of the three grounds, nothing collides. -/
theorem no_collision_if_excepted (s : Selection) (h : justified.Holds s ∨ specialMeasure.Holds s ∨ determiningRequirement.Holds s) :
    ¬ Collide traineeLimit equalTreatment s := by
  rcases h with h | h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self .., h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)), h⟩

/-- The collision comes from the age limit alone: a better candidate of at most 25 can be taken under both laws. -/
theorem no_collision_up_to_25 (s : Selection) (h : s.firstAge ≤ 25) : ¬ Collide traineeLimit equalTreatment s :=
  fun hc => hc.2.2 .first ⟨⟨hc.2.1.1.2.1, h⟩, fun h => Choice.noConfusion h⟩

/-- Čl. 108 st. 2 alone, without the duty of st. 1: whoever is taken meets st. 2. -/
def KeepsLimit (s : Selection) (c : Choice) : Prop := c = .nobody ∨ Eligible s c

/-- A body that takes nobody keeps st. 2 and the state law, so the conflict needs the duty of st. 1. -/
theorem nobody_keeps_the_limit (s : Selection) :
    KeepsLimit s .nobody ∧ ∃ f, equalTreatment.deontic = .duty f ∧ f s .nobody :=
  ⟨Or.inl rfl, _, rfl, fun h => Choice.noConfusion h⟩

/-- In proceedings under the state law its čl. 24 st. 1 ('primjenjivat će se ovaj zakon') decides: the fire law gives way and the pair is settled for the court. -/
theorem settled_in_proceedings :
    Settled equalTreatment { traineeLimit with yields := fun src => src.act = "Zakon o zabrani diskriminacije" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih3048
