import BihLaw.Defects

/-!
# BIH-1436 (rejected): the yearly reward of 30 % for work graded 'naročito uspješan' (čl. 40 st. 2): a live rule

Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije (Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24;
"pay law"), čl. 40 st. 2: 'Za rad i postignute rezultate u radu državni službenik odnosno namještenik ima pravo na godišnje nagrade.
- Godišnju nagradu u iznosu od 30% … dobiva državni službenik odnosno namještenik čiji je rad u protekloj godini ocijenjen ocjenom
“naročito uspješan”. - Godišnju nagradu u iznosu od 20% … dobiva državni službenik odnosno namještenik čiji je rad u protekloj godini
ocijenjen ocjenom “uspješan”.'

The candidate claimed that no such grade exists, since the Zakon o državnim službenicima i namještenicima … (1/14, 5/16, 1/22, 10/22;
"ZDS") čl. 46 st. 7 lists 'nezadovoljavajuće, zadovoljavajuće, uspješno i izuzetno uspješno' and čl. 98 applies the rules on grading to
employees 'shodno'. Decided in MH-1021: **not a dead rule**.

**Why the claim fails.** 'Naročito uspješan' is an established name of the highest of the same four grades. The FBiH Zakon o
namještenicima u organima državne službe (Službene novine Federacije BiH 49/05, 103/21) čl. 34 st. 3: 'Ocjena rada može biti
nezadovoljava, zadovoljava, uspješan i naročito uspješan.' That law governs employees of the bodies 'Federacije …, kantona, grada i općina'
(čl. 1); in this canton it applied to employees until ZDS (ZDS čl. 115). Its čl. 42 st. 1 ties a rise in pay to the two grades
'naročito uspješan' and 'uspješan', the pair čl. 40 st. 2 of the pay law uses. The pay law has one rule for civil servants and employees,
whose highest grades the laws name with different synonyms, and took the employees' name for both.
* The rule names the two highest grades of a scale of four and gives the higher reward for the higher one. 'Uspješan' in its second
  indent is itself not the word of ZDS čl. 46 st. 7 ('uspješno'), and ZDS čl. 47 st. 3 writes 'Izuzetno uspješan' for its own
  'izuzetno uspješno': the laws name grades loosely, by their place in the scale.
* Read by the letters alone the best graded would get nothing and the second best 20 %, against the rule's own first sentence.
So the condition is that the work got the highest grade, under either name (`live`). Only a reading that both compares the names letter
by letter and leaves the federal law aside empties the rule (`dead_by_letters`). The different names are a slip of drafting. Whether the
federal law or ZDS now governs the grading of a cantonal employee is not decided: the rule is live on each (`live_federal`).

Modelling choices. A situation is one year's grade of a civil servant or employee of the canton under one of the two laws. Conduct: the
reward of 30 % is paid.
-/

namespace BihLaw.Findings.Bih1436

open BihLaw

/-- The four grades by their place in the scale, the same in both laws. -/
inductive Grade where
  | unsatisfactory
  | satisfactory
  | successful
  | highest
  deriving DecidableEq

/-- The law under which the work was graded. -/
inductive GradingLaw where
  /-- ZDS čl. 46 st. 7 (civil servants) and 98 (employees) -/
  | zds
  /-- FBiH Zakon o namještenicima čl. 34 st. 3 (employees) -/
  | fbihEmployees
  deriving DecidableEq

/-- The name the grading law gives a grade. -/
def nameOf : GradingLaw → Grade → String
  | .zds, .unsatisfactory => "nezadovoljavajuće"
  | .zds, .satisfactory => "zadovoljavajuće"
  | .zds, .successful => "uspješno"
  | .zds, .highest => "izuzetno uspješno"
  | .fbihEmployees, .unsatisfactory => "nezadovoljava"
  | .fbihEmployees, .satisfactory => "zadovoljava"
  | .fbihEmployees, .successful => "uspješan"
  | .fbihEmployees, .highest => "naročito uspješan"

/-- The grade of one person's work in the past year. -/
structure GradedYear where
  /-- 'državni službenik' (true) or 'namještenik' (false) -/
  civilServant : Bool
  law : GradingLaw
  grade : Grade
  /-- the federal law on employees grades no civil servant -/
  federalOnlyEmployees : law = .fbihEmployees → civilServant = false

/-- How 'ocijenjen ocjenom “naročito uspješan”' is read. -/
inductive Reading where
  /-- the highest grade of the scale, whichever of its names the grading law uses (taken) -/
  | highestGrade
  /-- the very word in the decision on the grade -/
  | letters

def Met : Reading → GradedYear → Prop
  | .highestGrade, y => y.grade = .highest
  | .letters, y => nameOf y.law y.grade = "naročito uspješan"

/-- Pay law čl. 40 st. 2, first indent (quoted above), on reading `r`.

Condition encoded: the work of the civil servant or employee (the situation type) got the grade named. -/
def reward (r : Reading) : Norm GradedYear Bool :=
  { source := { jurisdiction := .canton "10", rank := .law,
                act := "Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije",
                gazette := "Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24", article := "čl. 40 st. 2" }
    enacted := 20220722
    scope := fun y => Met r y
    deontic := .duty fun _ paid => paid = true }

/-- A civil servant whose work was graded 'izuzetno uspješno' under ZDS. -/
def bestCivilServant : GradedYear :=
  { civilServant := true, law := .zds, grade := .highest, federalOnlyEmployees := fun h => GradingLaw.noConfusion h }

/-- The rejection of BIH-1436, proved: a civil servant with the highest grade of ZDS meets the condition. -/
theorem live : ¬ DeadRule (reward .highestGrade) :=
  not_deadRule_of_scope (s := bestCivilServant) rfl

/-- An employee whose work was graded under the federal law on employees. -/
def bestEmployee : GradedYear :=
  { civilServant := false, law := .fbihEmployees, grade := .highest, federalOnlyEmployees := fun _ => rfl }

/-- Even letter by letter the rule has a case, wherever the federal law on employees is applied. -/
theorem live_federal : ¬ DeadRule (reward .letters) :=
  not_deadRule_of_scope (s := bestEmployee) rfl

/-- The candidate's claim, kept for the reader: letter by letter, and with ZDS alone, nobody meets the condition. -/
theorem dead_by_letters (y : GradedYear) (h : y.law = .zds) : ¬ (reward .letters).scope y := by
  show ¬ nameOf y.law y.grade = "naročito uspješan"
  rw [h]
  cases y.grade <;> decide

end BihLaw.Findings.Bih1436
