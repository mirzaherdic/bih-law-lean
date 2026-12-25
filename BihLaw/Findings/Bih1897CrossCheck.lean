import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1897, cross-check (MH-1728)

Second formalization, written without reading `BihLaw.Findings.Bih1897` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The laws.** Zakon o azilu čl. 78 st. 2: "izbjeglica ima pravo na … putnu ispravu u skladu s članom 75. ovog zakona"; čl. 75
asks for an application and a final recognition. Zakon o putnim ispravama čl. 23 st. 1 orders the seizure of a document
its holder let another use (tač. b) or got by false information (tač. a), and attaches no ban to it. A ban on issuing is
a protective measure "do dvije godine" that may be imposed for the misdemeanours of čl. 25a st. 1 (čl. 25a st. 2). Letting
another use the document is a misdemeanour of čl. 25b st. 1 item 1, for which no such measure is laid down.

**'Može izdati'** (čl. 75): with or without a discretion of the Ministry, the law allows the issue; the rulebook forbids it.

**Grounds of refusal in the laws.** Zakon o putnim ispravama čl. 3 st. 2 gives the right 'u skladu s ovim Zakonom', so its
čl. 21 may limit it: missing documents, the criminal procedure law, debts under an enforceable title (st. 1), suspected
drug or customs offences (st. 2). They are written as exceptions of the right, and
so is a protective measure in force; an earlier seizure is among neither.

**The rulebook.** Čl. 12 st. 1 tač. b (the holder let another use the document), čl. 13 st. 2 (decision on seizure), čl. 13
st. 7: "Oduzimanje putne isprave predstavlja zabranu za izdavanje nove putne isprave istoj osobi." No end is set. The
rulebook on stateless persons, issued the same day, adds "dok ne prestanu razlozi oduzimanja iste" (čl. 13 st. 8). A
temporary seizure (čl. 13 st. 4 to 6, 9, 10) ends with the return of the document and is left out here.

**A milder reading** (`rulebookWhileReasonsLast`): the ban lasts only while the reasons for the seizure do. After a finished
misuse no reason lasts, and nothing collides (`no_conflict_if_limited`). The words added in the sister rulebook and missing
here speak against it.


**Dates.** Zakon o azilu: 11/16 of 19. 2. 2016, in force on the eighth day (čl. 83), 27. 2. 2016. Rulebook 65/16 of
2. 9. 2016, in force 10. 9. 2016 (čl. 17). Zakon o putnim ispravama: 4/97 of 23. 12. 1997, in force 31. 12. 1997
(čl. 35), last amended by 60/13. The dates decide nothing between a law and a bylaw.
-/

namespace BihLaw.Findings.Bih1897CrossCheck

open BihLaw

/-- Why the earlier document was seized for good (rulebook čl. 12 st. 1 and 4). -/
inductive Ground where
  /-- tač. a: got by false or misleading information -/
  | falseInformation
  /-- tač. b: the holder let another person use it -/
  | usedByAnother
  /-- tač. c: public order and security, or citizenship of BiH acquired -/
  | article7
  deriving Repr, DecidableEq

/-- An application for a new document. -/
structure Situation where
  /-- recognised by a final decision of čl. 41 (1) a), the status lasting -/
  refugee : Bool
  /-- an earlier document seized by decision, with its ground -/
  seized : Option Ground
  /-- the reason for the seizure still lasts -/
  reasonLasts : Bool
  /-- a protective measure banning the issue (law čl. 25a st. 2) is in force -/
  measureInForce : Bool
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

/-- Zakon o azilu čl. 78 st. 2 with čl. 75: a refugee may be issued the document, save on the grounds of the Zakon o putnim
ispravama: čl. 21 and a protective measure of čl. 25a st. 2. -/
def law : Norm Situation Decision :=
  { source := asylumSource "čl. 78 st. 2", enacted := 20160227,
    scope := fun s => s.refugee = true,
    exceptions :=
      [ { source := travelSource "čl. 21 st. 1", holds := fun s => s.groundOfArt21 = true },
        { source := travelSource "čl. 25a st. 2", holds := fun s => s.measureInForce = true } ],
    deontic := .permission fun _ d => d = .issue }

/-- Rulebook čl. 13 st. 7 with čl. 12 st. 1: after any seizure no new document for the same person. -/
def rulebook : Norm Situation Decision :=
  { source := rulebookSource "čl. 13 st. 7", enacted := 20160910,
    scope := fun s => s.refugee = true ∧ s.seized ≠ none,
    deontic := .duty fun _ d => d = .refuse }

/-- The milder reading: the ban ends with the reasons for the seizure. -/
def rulebookWhileReasonsLast : Norm Situation Decision :=
  { rulebook with scope := fun s => s.refugee = true ∧ s.seized ≠ none ∧ s.reasonLasts = true }

theorem unsettled : ¬ Settled law rulebook ∧ ¬ Settled rulebook law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Seized because another person used it; that is over, no measure is in force and no ground of čl. 21 exists. -/
def witness : Situation := ⟨true, some .usedByAnother, false, false, false⟩

/-- A refugee's document was seized because another person had used it. Later the refugee applies for a new one, with no
protective measure in force. The law gives the right; the rulebook makes the seizure itself a ban. -/
theorem conflict : GenuineConflict law rulebook := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .issue, rfl, fun h => nomatch h⟩, unsettled⟩
  intro e he
  simp only [law, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- Control: on the milder reading the witness is outside the ban. -/
theorem no_conflict_if_limited : ¬ Collide law rulebookWhileReasonsLast witness :=
  fun hc => nomatch hc.2.1.1.2.2

end BihLaw.Findings.Bih1897CrossCheck
