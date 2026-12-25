import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1896, cross-check (MH-1728)

Second formalization, written without reading `BihLaw.Findings.Bih1896` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The law.** Zakon o azilu čl. 78 st. 2: "izbjeglica ima pravo na … putnu ispravu u skladu s članom 75. ovog zakona"; st. 3:
the Ministry secures access to it. Čl. 75: to a person recognised by a final decision the Ministry 'može izdati' the
document. The status ends by a decision of the Ministry (čl. 52, 53, 54 st. 1), and an action against it "odgađa izvršenje
rješenja" (čl. 54 st. 3). Until then the person is a refugee (čl. 2 tač. e) with the rights of čl. 78.

**'Može izdati'.** Whether čl. 75 leaves the Ministry a discretion or only gives it the power to meet the right of čl. 78,
issuing to such a refugee is allowed by the law. The rulebook forbids it in every case. The permission is modelled so, and
needs no choice between the two.

**Grounds of refusal in the laws.** Zakon o putnim ispravama čl. 3 st. 2 gives the right 'u skladu s ovim Zakonom', so its
čl. 21 may limit it: missing documents, the criminal procedure law, debts under an enforceable title (st. 1), suspected
drug or customs offences (st. 2). They are written as exceptions of the right; a started procedure to
end the status is not among them.

**The rulebook.** Čl. 7 tač. c: "Ministarstvo će odbiti zahtjev … ako je u slučaju podnosioca zahtjeva pokrenut postupak
prestanka ili ukidanja izbjegličkog statusa".


**Dates.** Zakon o azilu: 11/16 of 19. 2. 2016, in force on the eighth day (čl. 83), 27. 2. 2016. Rulebook 65/16 of
2. 9. 2016, in force 10. 9. 2016 (čl. 17). Zakon o putnim ispravama: 4/97 of 23. 12. 1997, in force 31. 12. 1997
(čl. 35), last amended by 60/13. The dates decide nothing between a law and a bylaw.
-/

namespace BihLaw.Findings.Bih1896CrossCheck

open BihLaw

/-- How far a procedure to end or revoke the status (čl. 54) has gone. -/
inductive Procedure where
  | none
  /-- started, no decision yet -/
  | started
  /-- decided, an action before the Court of BiH pending: execution is postponed (čl. 54 st. 3) -/
  | decidedActionPending
  /-- the status has ended -/
  | ended
  deriving Repr, DecidableEq

/-- An application by a person once recognised as a refugee by a final decision of čl. 41 (1) a). -/
structure Situation where
  recognisedByFinalDecision : Bool
  procedure : Procedure
  /-- one of the grounds of čl. 21 of the Zakon o putnim ispravama -/
  groundOfArt21 : Bool
  deriving Repr, DecidableEq

/-- What the Ministry does with the application. -/
inductive Decision where
  | issue
  | refuse
  deriving Repr, DecidableEq

def asylumSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu",
    gazette := "Službeni glasnik BiH 11/16, 16/16", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice",
    gazette := "Službeni glasnik BiH 65/16", article := article }

def travelSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article := article }

/-- Zakon o azilu čl. 78 st. 2 with čl. 75 and čl. 54 st. 3: while the recognition stands, the document may be issued. -/
def law : Norm Situation Decision :=
  { source := asylumSource "čl. 78 st. 2", enacted := 20160227,
    scope := fun s => s.recognisedByFinalDecision = true ∧ s.procedure ≠ .ended,
    exceptions :=
      [ { source := travelSource "čl. 21 st. 1", holds := fun s => s.groundOfArt21 = true } ],
    deontic := .permission fun _ d => d = .issue }

/-- Rulebook čl. 7 tač. c: the Ministry refuses once such a procedure has been started, whatever its stage. -/
def rulebook : Norm Situation Decision :=
  { source := rulebookSource "čl. 7 tač. c", enacted := 20160910,
    scope := fun s => s.recognisedByFinalDecision = true ∧ s.procedure ≠ .none,
    deontic := .duty fun _ d => d = .refuse }

theorem unsettled : ¬ Settled law rulebook ∧ ¬ Settled rulebook law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A procedure has been started and nothing decided; no ground of čl. 21. -/
def witness : Situation := ⟨true, .started, false⟩

/-- A recognised refugee applies while a procedure to end the status is under way and undecided. The law still counts the
person a refugee with a right to the document; the rulebook orders a refusal. -/
theorem conflict : GenuineConflict law rulebook := by
  refine ⟨witness, ⟨⟨⟨rfl, by decide⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .issue, rfl, fun h => nomatch h⟩, unsettled⟩
  intro e he
  simp only [law, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

/-- Control: once the status has ended the right is gone, and nothing collides. -/
theorem no_conflict_after_end (s : Situation) (h : s.procedure = .ended) : ¬ Collide law rulebook s :=
  fun hc => hc.1.1.2 h

end BihLaw.Findings.Bih1896CrossCheck
