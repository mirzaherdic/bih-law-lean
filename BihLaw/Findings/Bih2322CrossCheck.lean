import BihLaw.Defeasible

/-!
# BIH-2322, cross-check (MH-2153)

Second formalization, written without reading `BihLaw.Findings.Bih2322` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2153 and the whole text of the Zakon o državljanstvu Bosne i
Hercegovine (official consolidated text, Službeni glasnik BiH 22/16) in `corpus/`.

* Čl. 44 st. 1: the Ministry reviews the status of persons "koja su stekla državljanstvo BiH naturalizacijom, a koja
  prethodno nisu imala dodijeljen jedinstveni matični broj, ili kojima je na teritoriji Bosne i Hercegovine dodijeljen novi
  jedinstveni matični broj …, u periodu poslije 6. aprila 1992. godine, a prije 1. januara 2006. godine" (also čl. 43).
* St. 2: at the Ministry's request they must send all necessary information in the time it sets.
* St. 3: "Ako se lice o kome se radi ne povinuje zahtjevu za dostavom informacija iz stava (2), Ministarstvo mu može
  oduzeti državljanstvo BiH."
* Čl. 17: "Državljanstvo BiH se ne može izgubiti ako bi lice koje je u pitanju time ostalo bez državljanstva (apatrid),
  osim u slučaju utvrđenim članom 23. tačka a)." Withdrawal is one of the ways citizenship ends (čl. 18 c). Čl. 23 a:
  citizenship acquired by fraud, false information or concealing a relevant fact.

Read as they stand, st. 3 allows a withdrawal that čl. 17 forbids (`conflict`).

**Is čl. 17 a limit on the power of čl. 44 st. 3?** (`docs/method/conflicts.md`, "A ban on using a power the same act
gives".) If it is, it takes the case out of st. 3 and nothing collides (`not_genuine_if_limit`).

* *For*: one act; withdrawal only on listed grounds (čl. 23, 44); čl. 17 speaks of every loss, names no ground but the one
  it excepts, and so seems to give a closed list: only fraud may leave a person stateless.
* *Against*: čl. 44 st. 4 opens with "Ako lice time ne ostaje bez državljanstva", for its own cases, among them those of
  čl. 23 b to f, which čl. 17 already protects. St. 3, just before it, has no such words. The article thus writes the
  condition where it wants it, and its absence from st. 3 can be read as intended.
* The fourth condition of that rule asks for *another* ban of the act on the same conduct that shows how such bans
  work. The candidates are čl. 44 st. 4, which points the other way, and st. 6, which names the ground it limits (st. 4 a)
  and says nothing about bans that name none.

The text does not say which reading holds. This module proves both results and leaves the choice to the comparison.
-/

namespace BihLaw.Findings.Bih2322CrossCheck

open BihLaw

/-- A citizen of BiH whose status the Ministry reviews. -/
structure Situation where
  /-- citizenship of BiH acquired by naturalisation -/
  naturalised : Bool
  /-- the day of naturalisation, `YYYYMMDD` -/
  naturalisedOn : Nat
  /-- no personal number had been assigned before -/
  noEarlierNumber : Bool
  /-- a new personal number of a citizen was assigned in BiH -/
  newNumber : Bool
  /-- the Ministry asked for the necessary information and set a time (st. 2) -/
  informationRequested : Bool
  /-- the person sent it in that time -/
  complied : Bool
  /-- the person has another citizenship -/
  otherCitizenship : Bool
  /-- acquired by fraud, false information or concealing a relevant fact (čl. 23 a) -/
  fraud : Bool
  deriving DecidableEq, Repr

/-- What the Ministry does. -/
inductive Conduct where
  | withdraw
  | leave
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

/-- The persons under review: čl. 44 st. 1. -/
def UnderReview (s : Situation) : Prop :=
  s.naturalised = true ∧ 19920406 < s.naturalisedOn ∧ s.naturalisedOn < 20060101 ∧
    (s.noEarlierNumber = true ∨ s.newNumber = true)

/-- Čl. 44 st. 3 with st. 1 and 2. Conditions: a person under review whom the Ministry asked for information and who did not
comply. The Ministry may withdraw citizenship. -/
def withdrawal : Norm Situation Conduct where
  source := src "čl. 44 st. 3"
  scope s := UnderReview s ∧ s.informationRequested = true ∧ s.complied = false
  deontic := .permission fun _ c => c = .withdraw

/-- 'osim u slučaju utvrđenim članom 23. tačka a)'. -/
def fraudCase : Exception Situation := ⟨src "čl. 17; čl. 23 tač. a", fun s => s.fraud = true⟩

/-- Čl. 17. Condition: the loss would leave the person without a citizenship, so they have no other. Citizenship may not be
lost, by withdrawal either. -/
def noStatelessness : Norm Situation Conduct where
  source := src "čl. 17"
  scope s := s.otherCitizenship = false
  exceptions := [fraudCase]
  deontic := .duty fun _ c => c ≠ .withdraw

/-- A person naturalised on 1. 6. 1995 without an earlier personal number, with no other citizenship and no fraud, does not
answer the Ministry's request. -/
def witness : Situation := ⟨true, 19950601, true, false, true, false, false, false⟩

/-- One act, conditions that cross: st. 3 also covers persons with a second citizenship, čl. 17 also persons not under
review; and no clause on priority. -/
theorem unsettled : ¬ Settled withdrawal noStatelessness ∧ ¬ Settled noStatelessness withdrawal :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with otherCitizenship := true })
      (by simp [withdrawal, UnderReview, witness]) (by simp [noStatelessness]))
    (not_moreSpecific_of (t := { witness with naturalised := false })
      (by simp [noStatelessness, witness]) (by simp [withdrawal, UnderReview]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 44 st. 3 lets the Ministry withdraw the citizenship of the person of `witness`, who did not answer. The person would
be stateless and committed no fraud, so čl. 17 forbids that withdrawal. -/
theorem conflict : GenuineConflict withdrawal noStatelessness := by
  refine ⟨witness, ⟨⟨by simp [withdrawal, UnderReview, witness], fun e he => by cases he⟩, ⟨rfl, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [noStatelessness, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [fraudCase, witness]
  · exact ⟨.withdraw, rfl, fun h => h rfl⟩

/-- The other reading: čl. 17 is a limit on the power, an exception of st. 3 for a person who would be stateless and is not
in the case of čl. 23 a. -/
def withdrawalLimited : Norm Situation Conduct :=
  { withdrawal with exceptions := [⟨src "čl. 17", noStatelessness.applies⟩] }

/-- On that reading there is no conflict in any situation. -/
theorem not_genuine_if_limit : ¬ GenuineConflict withdrawalLimited noStatelessness :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.Mem.head _) h.1.2.1

/-- A person with another citizenship, or in the case of fraud, is outside čl. 17: nothing collides. -/
theorem no_collision_outside {s : Situation} (h : s.otherCitizenship = true ∨ s.fraud = true) :
    ¬ Collide withdrawal noStatelessness s := by
  intro ⟨_, hb, _⟩
  rcases h with h | h
  · have : s.otherCitizenship = false := hb.1
    rw [h] at this; cases this
  · exact hb.2 fraudCase (List.Mem.head _) h

end BihLaw.Findings.Bih2322CrossCheck
