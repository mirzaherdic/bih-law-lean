import BihLaw.Defeasible

/-!
# BIH-1901, second formalization (MH-1730): the order of the words on the cover of a refugee's travel document

Written without sight of the first module. Texts read in `corpus/`: Zakon o putnim ispravama BiH čl. 1–8, 13, 28, 30;
Pravilnik o putnoj ispravi za izbjeglice (65/16, whole); Zakon o azilu čl. 75, 81.

* **Law**, čl. 7a st. 1: "2. prednja strana korica sadrži sljedećim redom: a) riječi: “BOSNA I HERCEGOVINA” b) riječi: “PUTNA
  ISPRAVA”, c) riječi: “(Konvencija od 28. jula 1951.)”, d) oznaka za elektronsku putnu ispravu."
* **Rulebook**, čl. 2 tač. c: "Prednja strana korica sadrži riječi slijedećim redoslijedom: 1) "PUTNA ISPRAVA" 2) "(Konvencija od
  28.jula 1951) " 3) "BOSNA I HERCEGOVINA"."

**Each inscription has one place.** Both articles list each once, in the same languages and scripts (čl. 7a st. 2, čl. 2 tač. d), so
a cover printing the state's name both first and last follows neither list. Čl. 81 st. 2 of the Zakon o azilu lets the Ministry
prescribe 'formu, sadržaj'; it does not set čl. 7a aside, and čl. 75 names the travel documents law as the one that governs the document.
The rulebook leaves out the electronic mark; silence is no conflict, and nothing here rests on it.
-/

namespace BihLaw.Findings.Bih1901CrossCheck

/-- The travel documents whose covers the law describes one by one (čl. 6, 7, 7a, 7b). -/
inductive Document where
  | passport
  | diplomaticOrOfficial
  | refugee
  | stateless
  deriving DecidableEq

/-- What the front cover carries. -/
inductive Element where
  | stateName
  | travelDocument
  | convention
  | electronicMark

/-- A cover: the place of each element, counted from the top. -/
abbrev Cover := Element → Nat

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o putnoj ispravi za izbjeglice"
    gazette := "Službeni glasnik BiH 65/16"
    article := article }

/-- Čl. 7a st. 1 tač. 2. Condition: the cover is a refugee's travel document's. -/
def stateNameFirst : Norm Document Cover :=
  { source := law "čl. 7a st. 1"
    scope := fun d => d = .refugee
    deontic := .duty fun _ c =>
      c .stateName < c .travelDocument ∧ c .travelDocument < c .convention ∧ c .convention < c .electronicMark }

/-- Čl. 2 tač. c. Condition: the same (rulebook čl. 1). -/
def stateNameLast : Norm Document Cover :=
  { source := rulebook "čl. 2 tač. c"
    scope := fun d => d = .refugee
    deontic := .duty fun _ c => c .travelDocument < c .convention ∧ c .convention < c .stateName }

/-- A bylaw against a law, and neither text gives way. -/
theorem unsettled : ¬ Settled stateNameFirst stateNameLast ∧ ¬ Settled stateNameLast stateNameFirst :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Čl. 2 tač. c of the rulebook against čl. 7a st. 1 of the law.** In the witness a refugee's travel document is made. The law puts
the state's name above 'PUTNA ISPRAVA', the rulebook below it and below the convention: no cover does both. -/
theorem conflict : GenuineConflict stateNameFirst stateNameLast := by
  refine ⟨.refugee, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact Nat.lt_asymm h1.1 (Nat.lt_trans h2.1 h2.2)

/-! ## Control -/

/-- Each order can be printed by itself: the collision is between the two, not inside one. -/
theorem each_possible :
    (∃ c : Cover, c .stateName < c .travelDocument ∧ c .travelDocument < c .convention ∧ c .convention < c .electronicMark) ∧
      ∃ c : Cover, c .travelDocument < c .convention ∧ c .convention < c .stateName :=
  ⟨⟨fun | .stateName => 0 | .travelDocument => 1 | .convention => 2 | .electronicMark => 3, by decide⟩,
   ⟨fun | .stateName => 2 | .travelDocument => 0 | .convention => 1 | .electronicMark => 3, by decide⟩⟩

end BihLaw.Findings.Bih1901CrossCheck
