import BihLaw.Definitions

/-!
# BIH-2763: 'vrhunski trofej' in the FBiH Zakon o lovstvu: stronger than the strongest one recorded (čl. 2 st. 12), or one of the three strongest (čl. 67 st. 1)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-1989. Text: Službene novine Federacije BiH 4/06, 8/10, 81/14; čl. 2 was replaced whole by 81/14 čl. 2, čl. 67 st. 1 is of 2006.
* čl. 2 st. 12: 'Vrhunski trofej divljači je trofej ocijenjen većim brojem bodova od evidentiranog najjačeg trofeja pojedine vrste divljači u Federaciji;'
* čl. 67 st. 1: 'Vrhunskim trofejima smatraju se tri po broju CIC poena najjača trofeja određene vrste divljači u Federaciji na osnovu banke podataka o vrijednim trofejima.'

A trophy scored after a stronger one was recorded, and second in the data bank, is a top trophy by čl. 67 st. 1 and not by čl. 2 st. 12 (`defect`); one that once beat the record and has since fallen to fourth place is a top trophy by
čl. 2 st. 12 and not by čl. 67 st. 1 (`former_record_differs`). It matters for the ban on taking it out of the Federation (čl. 67 st. 4).

**The reading** (`Reading`). The theorem rests on both as full definitions. If čl. 67 st. 1 decides, or čl. 2 st. 12 does, one meaning remains. The signs in the act favour čl. 67: its st. 4 frees a top trophy when it 'dođe na 4. mjesto'
and st. 6 speaks of a trophy's 'izlaženje … iz kategorije vrhunskih', which fits the three strongest. But čl. 2 st. 12 was written again in 2014, for the whole law and without a word on čl. 67, and st. 4 can also be applied to a former
record. No words decide.
-/

namespace BihLaw.Findings.Bih2763

open BihLaw BihLaw.Definitions

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

inductive Term where
  /-- 'vrhunski trofej (divljači)' -/
  | vrhunski
  deriving DecidableEq, Repr

/-- A scored trophy of one species of game in the Federation. -/
structure Trofej where
  /-- its points by the CIC standards (čl. 65 st. 2) -/
  bodovi : Nat
  /-- the points of the strongest trophy of the species on record when this one was scored -/
  evidentiraniNajjaci : Nat
  /-- entered in the data bank of valuable trophies (čl. 67 st. 2) -/
  uBanci : Bool
  /-- how many trophies of the species in the data bank are stronger now -/
  jacihUBanci : Nat
  deriving DecidableEq, Repr

inductive Reading where
  /-- each a full definition for the whole law (the finding's reading) -/
  | bothFull
  /-- čl. 2 st. 12 decides -/
  | glossaryDecides
  /-- čl. 67 st. 1 decides -/
  | article67Decides
  deriving DecidableEq, Repr

def jaciOdNajjaceg (x : Trofej) : Bool := decide (x.evidentiraniNajjaci < x.bodovi)
def medjuTri (x : Trofej) : Bool := x.uBanci && decide (x.jacihUBanci < 3)

/-- čl. 2 st. 12 (quoted above), on reading `r`. -/
def def2 (r : Reading) : Definition Term Trofej :=
  { term := .vrhunski, source := src "čl. 2 st. 12", scope := "U ovom zakonu u upotrebi su pojmovi sa slijedećim značenjem",
    quote := "Vrhunski trofej divljači je trofej ocijenjen većim brojem bodova od evidentiranog najjačeg trofeja pojedine vrste divljači u Federaciji",
    meaning := fun m x => match r with
      | .article67Decides => m .vrhunski x
      | _ => jaciOdNajjaceg x }

/-- čl. 67 st. 1 (quoted above), on reading `r`. -/
def def67 (r : Reading) : Definition Term Trofej :=
  { term := .vrhunski, source := src "čl. 67 st. 1", scope := "",
    quote := "Vrhunskim trofejima smatraju se tri po broju CIC poena najjača trofeja određene vrste divljači u Federaciji na osnovu banke podataka o vrijednim trofejima.",
    meaning := fun m x => match r with
      | .glossaryDecides => m .vrhunski x
      | _ => medjuTri x }

def vrhunski (r : Reading) : DefinitionSet Term Trofej :=
  { defs := [def2 r, def67 r],
    defined := by
      intro t
      cases t
      exact ⟨def2 r, by simp, rfl⟩
    readings := [
      { words := "Vrhunski trofej divljači je; Vrhunskim trofejima smatraju se",
        source := src "čl. 2 st. 12; čl. 67 st. 1",
        taken := match r with
          | .bothFull => "two full definitions of one term for the whole law"
          | .glossaryDecides => "čl. 2 st. 12 the definition, which čl. 67 st. 1 does not change"
          | .article67Decides => "čl. 67 st. 1 the definition, which čl. 2 st. 12 does not change",
        why := "neither refers to the other and neither is limited to a part of the law" },
      { words := "od evidentiranog najjačeg trofeja",
        source := src "čl. 2 st. 12",
        taken := "the strongest trophy on record when this one is scored",
        why := "the trophy is compared as it is 'ocijenjen'; compared with the present record, its own included, no trophy would ever be stronger" }] }

/-- A roebuck trophy of 180 points, scored when the strongest on record had 200. It is second in the data bank. -/
def drugi : Trofej := { bodovi := 180, evidentiraniNajjaci := 200, uBanci := true, jacihUBanci := 1 }

/-- **The defect.** On the reading `bothFull` the second strongest trophy is a top trophy by čl. 67 st. 1 and not by čl. 2 st. 12, so no meaning of the term satisfies both. -/
theorem defect : DefinitionUnsatisfiable (vrhunski .bothFull) := by
  apply unsatisfiable_of
  intro m hm
  have h2 := congrFun (hm (def2 .bothFull) (by simp [vrhunski])) drugi
  have h67 := congrFun (hm (def67 .bothFull) (by simp [vrhunski])) drugi
  have h2' : m .vrhunski drugi = false := h2
  have h67' : m .vrhunski drugi = true := h67
  rw [h2'] at h67'
  cases h67'

/-- A trophy of 210 points that beat the record of 200 when it was scored; three stronger ones have been entered since. -/
def nekadasnjiRekord : Trofej := { bodovi := 210, evidentiraniNajjaci := 200, uBanci := true, jacihUBanci := 3 }

theorem former_record_differs : jaciOdNajjaceg nekadasnjiRekord = true ∧ medjuTri nekadasnjiRekord = false := by decide

/-- A new record is a top trophy by both. -/
theorem new_record_agrees :
    jaciOdNajjaceg { bodovi := 210, evidentiraniNajjaci := 200, uBanci := true, jacihUBanci := 0 } = true ∧
    medjuTri { bodovi := 210, evidentiraniNajjaci := 200, uBanci := true, jacihUBanci := 0 } = true := by decide

/-! ## The other readings -/

theorem glossary_satisfiable : ¬ DefinitionUnsatisfiable (vrhunski .glossaryDecides) :=
  not_unsatisfiable_of_satisfied (m := fun _ => jaciOdNajjaceg) (by
    intro d hd
    simp only [vrhunski, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem article67_satisfiable : ¬ DefinitionUnsatisfiable (vrhunski .article67Decides) :=
  not_unsatisfiable_of_satisfied (m := fun _ => medjuTri) (by
    intro d hd
    simp only [vrhunski, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

end BihLaw.Findings.Bih2763
