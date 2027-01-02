import BihLaw.Collective.Composition
import BihLaw.Search

/-!
# BihLaw.Collective.CantonalEducation: joint compliance in the education acts of five cantons (MH-3026)

Text read, in `corpus/`: the laws on primary, secondary, higher, preschool and adult education of Kanton 10 and of the
Hercegovačko-neretvanski, Posavski, Srednjobosanski and Zapadnohercegovački kanton, as far as the coverage ledger had
them open for joint compliance; with the state framework law on primary and secondary education (Službeni glasnik BiH
18/03) čl. 51 and the state gender equality law čl. 20.

Each body on which the acts put several demands is asked together (the pattern of `BihLaw.Collective.Composition`):
school boards, boards of universities and preschools, senates, student councils and the commissions of the higher
education laws. All of them can be composed so that every demand is met, 40 % of each sex included. One body cannot:
the **commission of three** that takes over the powers of a dissolved school board (`commission_not_compliable`). That
is a clash of two norms, so it is recorded as candidates of its own, one for each act
(`documentation/leads/mh-3026-five-cantons-education.md`), not as a joint conflict.

The last section searches the end of the school year in the Posavina primary school law (čl. 50, 52, 53) case by case.

Readings:

* The 40 % of each sex (state law čl. 20 st. 2, as read in BIH-3811) is asked of every body, also of those that only
  prepare a decision, where it is doubtful that the law binds. A composition that meets it meets any laxer reading.
* 'Ravnopravna zastupljenost' of staff, founder and parents (state law čl. 51 st. 3) is taken as seats as equal as the
  number allows: no group has more than one seat above another.
* The national composition of a board (čl. 51 st. 4) is an open term: it depends on the census of the place, and the
  rules here leave open who fills each seat. It is not part of the theorems.
* 'Najmanje 15 % … iz svakog ciklusa' is taken at its strictest: 15 % of the senate from each of three cycles.
-/

namespace BihLaw.Collective.CantonalEducation

open BihLaw BihLaw.Collective BihLaw.Collective.Composition

def source (jurisdiction : Jurisdiction) (act gazette article : String) : Source :=
  { jurisdiction, rank := .law, act, gazette, article }

def zrs : Source := source .state "Zakon o ravnopravnosti spolova u Bosni i Hercegovini"
  "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)" "čl. 20 st. 1 i 2"
def framework : String → Source := source .state "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
  "Službeni glasnik BiH 18/03"
def k10Primary : String → Source := source (.canton "10") "Zakon o osnovnom školstvu"
  "Narodne novine Hercegbosanske županije 12/04, 12/08"
def k10Secondary : String → Source := source (.canton "10") "Zakon o srednjem školstvu"
  "Narodne novine Hercegbosanske županije 12/04, 12/08"
def k10Higher : String → Source := source (.canton "10") "Zakon o visokom obrazovanju"
  "Narodne novine Hercegbosanske županije 9/09"
def hnkPrimary : String → Source := source (.canton "Hercegovačko-neretvanski") "Zakon o osnovnom odgoju i obrazovanju"
  "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22"
def hnkSecondary : String → Source := source (.canton "Hercegovačko-neretvanski")
  "Zakon o srednjoškolskom odgoju i obrazovanju"
  "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06"
def hnkHigher : String → Source := source (.canton "Hercegovačko-neretvanski")
  "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu" "Službene novine Hercegovačko-neretvanskog kantona 4/12"
def posPrimary : String → Source := source (.canton "Posavski") "Zakon o osnovnom školstvu"
  "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24"
def posSecondary : String → Source := source (.canton "Posavski") "Zakon o srednjem školstvu"
  "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24"
def posPreschool : String → Source := source (.canton "Posavski")
  "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj"
  "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26"
def posHigher : String → Source := source (.canton "Posavski") "Zakon o visokom obrazovanju"
  "Narodne novine Županije Posavske 1/10, 4/11"
def sbkPrimary : String → Source := source (.canton "Srednjobosanski") "Zakon o osnovnoj školi" "Službene novine Srednjobosanskog kantona 11/01, 17/04"
def sbkSecondary : String → Source := source (.canton "Srednjobosanski") "Zakon o srednjoj školi" "Službene novine Srednjobosanskog kantona 11/01, 17/04"
def sbkHigher : String → Source := source (.canton "Srednjobosanski") "Zakon o visokom obrazovanju" "Službene novine Srednjobosanskog kantona 4/13"
def zzhPrimary : String → Source := source (.canton "Zapadnohercegovački") "Zakon o odgoju i obrazovanju u osnovnoj školi"
  "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
def zzhSecondary : String → Source := source (.canton "Zapadnohercegovački")
  "Zakon o odgoju i obrazovanju u srednjoj školi" "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
def zzhPreschool : String → Source := source (.canton "Zapadnohercegovački") "Zakon o predškolskom odgoju i naobrazbi"
  "Narodne novine Županije Zapadnohercegovačke 7/98"
def zzhHigher : String → Source := source (.canton "Zapadnohercegovački") "Zakon o visokom obrazovanju" "Narodne novine Županije Zapadnohercegovačke 10/09"

def everywhere (_ : Unit) : Prop := True

/-- At least 40 % of each sex. -/
def Fair (women men : Nat) : Prop := 40 * (women + men) ≤ 100 * women ∧ 40 * (women + men) ≤ 100 * men

/-! ## School boards -/

/-- A school board by whom its members stand for, and by sex. The founder's seats include the local community. -/
structure SchoolBoard where
  staff : Nat
  founder : Nat
  parents : Nat
  women : Nat
  men : Nat

def SchoolBoard.size (b : SchoolBoard) : Nat := b.women + b.men

/-- Everybody stands for one group, and no group has more than one seat above another. -/
def SchoolBoard.Even (b : SchoolBoard) : Prop :=
  b.size = b.staff + b.founder + b.parents
    ∧ b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1
    ∧ b.founder ≤ b.parents + 1 ∧ b.parents ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1

/-- Five members: two of the staff, two for the founder, one for the parents. -/
def fiveSeats (src : Source) : Norm Unit SchoolBoard :=
  rule src everywhere fun _ b => b.size = 5 ∧ b.staff = 2 ∧ b.founder = 2 ∧ b.parents = 1

def groups (src : Source) : Norm Unit SchoolBoard := rule src everywhere fun _ b => b.Even

def fiveToThirteen (src : Source) : Norm Unit SchoolBoard :=
  rule src everywhere fun _ b => 5 ≤ b.size ∧ b.size ≤ 13

def schoolBoardRules : List (Norm Unit SchoolBoard) :=
  [fiveSeats (k10Primary "čl. 84 st. 1, 4"), groups (k10Primary "čl. 84 st. 2"),
   fiveSeats (k10Secondary "čl. 60 st. 1, 4"), groups (k10Secondary "čl. 60 st. 2"),
   fiveSeats (posPrimary "čl. 83 st. 1, 4"), fiveSeats (posSecondary "čl. 44 st. 1, 4"),
   rule (posSecondary "čl. 44 st. 5") everywhere (fun _ b => b.staff ≤ 2),
   fiveToThirteen (hnkPrimary "čl. 104 st. 1"), fiveToThirteen (hnkSecondary "čl. 61 st. 1"),
   groups (sbkPrimary "čl. 72 st. 1"), groups (sbkSecondary "čl. 99 st. 1"),
   groups (framework "čl. 51 st. 3"),
   rule zrs everywhere (fun _ b => Fair b.women b.men)]

/-- **School boards.** One board of five (2 + 2 + 1, two of one sex and three of the other) meets the laws of four
cantons, the framework law and the 40 % at once. -/
theorem school_boards_compliable (s : Unit) : JointlyCompliable schoolBoardRules s := by
  refine jointly_of_all ⟨2, 2, 1, 2, 3⟩ ?_
  intro n hn
  simp only [schoolBoardRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [SchoolBoard.size, SchoolBoard.Even, Fair])

/-! ## The commission of three in place of a dissolved school board -/

/-- 'Tročlano povjerenstvo' with the powers of the school board. -/
def commissionOfThree (src : Source) : Norm Unit SchoolBoard := rule src everywhere fun _ b => b.size = 3

def commissionSources : List Source :=
  [k10Primary "čl. 85 st. 2", k10Secondary "čl. 61 st. 2", hnkPrimary "čl. 104b st. 2", hnkSecondary "čl. 62a st. 2",
   posPrimary "čl. 84 st. 2", posSecondary "čl. 45 st. 2", zzhPrimary "čl. 94 st. 2", zzhSecondary "čl. 103 st. 2"]

/-- With the 40 % of the state law it cannot be met: three members split 3 to 0 or 2 to 1. Each provision alone is
enough, so this is a clash of two norms. -/
theorem commission_not_compliable (src : Source) (_ : src ∈ commissionSources) (s : Unit) :
    ¬ JointlyCompliable [commissionOfThree src, rule zrs everywhere (fun _ b => Fair b.women b.men)] s := by
  rintro ⟨b, h⟩
  have h0 := honours_rule.1 (h (commissionOfThree src)
    ⟨List.Mem.head _, Norm.applies_of_no_exceptions rfl trivial⟩)
  have h1 : b.women + b.men = 3 := h0
  have h2 := honours_rule.1 (h (rule zrs everywhere (fun _ b => Fair b.women b.men))
    ⟨List.Mem.tail _ (List.Mem.head _), Norm.applies_of_no_exceptions rfl trivial⟩)
  have h4 : 40 * (b.women + b.men) ≤ 100 * b.women := h2.1
  have h5 : 40 * (b.women + b.men) ≤ 100 * b.men := h2.2
  omega

/-! ## Other bodies: one group of members on which the act puts a share or a number, and the others -/

structure Body where
  /-- The group the act speaks of: founder's members, students, members from the field. -/
  group : Nat
  others : Nat
  women : Nat
  men : Nat

def Body.size (b : Body) : Nat := b.women + b.men

/-- The demands of one act on one body, with the sexes. `ok group size`. -/
def body (src : Source) (ok : Nat → Nat → Prop) : Norm Unit Body :=
  rule src everywhere fun _ b => b.size = b.group + b.others ∧ ok b.group b.size

def fairBody : Norm Unit Body := rule zrs everywhere fun _ b => Fair b.women b.men

/-- From seven to eleven members. -/
def sevenToEleven (_ size : Nat) : Prop := 7 ≤ size ∧ size ≤ 11

def universityBoardRules : List (Norm Unit Body) :=
  [body (k10Higher "čl. 52 st. 1") sevenToEleven, body (k10Higher "čl. 52 st. 2") (fun f n => 3 * f = n),
   body (hnkHigher "čl. 44 st. 1") sevenToEleven, body (hnkHigher "čl. 44 st. 2") (fun f n => n ≤ 3 * f),
   body (posHigher "čl. 47 st. 1") sevenToEleven,
   body (sbkHigher "čl. 53 st. 1") (fun f n => sevenToEleven f n ∧ n ≤ 3 * f),
   body (zzhHigher "čl. 48 st. 1") sevenToEleven, body (zzhHigher "čl. 48 st. 2") (fun f n => n ≤ 3 * f),
   fairBody]

/-- **Boards of universities**: nine members, three of them for the founder. -/
theorem university_boards_compliable (s : Unit) : JointlyCompliable universityBoardRules s := by
  refine jointly_of_all ⟨3, 6, 4, 5⟩ ?_
  intro n hn
  simp only [universityBoardRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Body.size, sevenToEleven, Fair])

/-- In Kanton 10, where the founder names exactly a third, nine is the only size. -/
theorem k10_board_has_nine (f n : Nat) (h : sevenToEleven f n) (h3 : 3 * f = n) : n = 9 := by
  unfold sevenToEleven at h
  omega

def preschoolBoardRules : List (Norm Unit Body) :=
  [body (posPreschool "čl. 62 st. 4") (fun _ n => 3 ≤ n ∧ n ≤ 5), body (zzhPreschool "čl. 31 st. 2") (fun _ n => 5 ≤ n ∧ n ≤ 7),
   body (zzhPreschool "čl. 31 st. 3") (fun f n => n ≤ 2 * f), fairBody]

/-- **Boards of preschools**: five members, three of them named by the founder. -/
theorem preschool_boards_compliable (s : Unit) : JointlyCompliable preschoolBoardRules s := by
  refine jointly_of_all ⟨3, 2, 2, 3⟩ ?_
  intro n hn
  simp only [preschoolBoardRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Body.size, Fair])

/-- A senate: students of each cycle, and the others. -/
structure Senate where
  first : Nat
  second : Nat
  third : Nat
  others : Nat
  women : Nat
  men : Nat

def Senate.size (b : Senate) : Nat := b.women + b.men
def Senate.students (b : Senate) : Nat := b.first + b.second + b.third

def studentsShare (src : Source) : Norm Unit Senate :=
  rule src everywhere fun _ b => b.size = b.students + b.others ∧ 15 * b.size ≤ 100 * b.students

def eachCycle (src : Source) : Norm Unit Senate :=
  rule src everywhere fun _ b => b.size = b.students + b.others
    ∧ 15 * b.size ≤ 100 * b.first ∧ 15 * b.size ≤ 100 * b.second ∧ 15 * b.size ≤ 100 * b.third

def senateRules : List (Norm Unit Senate) :=
  [studentsShare (k10Higher "čl. 61 st. 2"), studentsShare (hnkHigher "čl. 53 st. 3"), studentsShare (zzhHigher "čl. 57 st. 2"),
   eachCycle (posHigher "čl. 55 st. 2"), eachCycle (sbkHigher "čl. 63 st. 2"),
   rule zrs everywhere (fun _ b => Fair b.women b.men)]

/-- **Senates**: of twenty members, three students of each cycle; the majority are not students. -/
theorem senates_compliable (s : Unit) : JointlyCompliable senateRules s := by
  refine jointly_of_all ⟨3, 3, 3, 11, 10, 10⟩ ?_
  intro n hn
  simp only [senateRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Senate.size, Senate.students, Fair])

/-- At most two thirds of a student council for the councils of the faculties, each of them represented. -/
def facultiesShare (faculties : Nat) (src : Source) : Norm Unit Body :=
  body src fun f n => faculties ≤ f ∧ 3 * f ≤ 2 * n

def studentCouncilRules (faculties : Nat) : List (Norm Unit Body) :=
  [facultiesShare faculties (k10Higher "čl. 113 st. 3, 4"), facultiesShare faculties (posHigher "čl. 108 st. 3, 4"),
   facultiesShare faculties (zzhHigher "čl. 110 st. 3, 4"), fairBody]

/-- **Student councils**, whatever the number of faculties. -/
theorem student_councils_compliable (faculties : Nat) (s : Unit) :
    JointlyCompliable (studentCouncilRules faculties) s := by
  refine jointly_of_all ⟨2 * faculties, 2 * faculties, 2 * faculties, 2 * faculties⟩ ?_
  intro n hn
  simp only [studentCouncilRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  have h : (2 * faculties + 2 * faculties = 2 * faculties + 2 * faculties) ∧ faculties ≤ 2 * faculties
      ∧ 3 * (2 * faculties) ≤ 2 * (2 * faculties + 2 * faculties) := by omega
  rcases hn with rfl | rfl | rfl | rfl
  · exact honours_rule.2 h
  · exact honours_rule.2 h
  · exact honours_rule.2 h
  · exact honours_rule.2 (by simp only [Fair]; omega)

/-- Commissions for elections and for grants: five members, three of them students; a majority of students. -/
def electionRules : List (Norm Unit Body) :=
  [body (k10Higher "čl. 119 st. 2") (fun st n => n < 2 * st), body (k10Higher "čl. 119 st. 4") (fun st n => n = 5 ∧ st = 3),
   body (posHigher "čl. 114 st. 2") (fun st n => n < 2 * st), body (posHigher "čl. 114 st. 4") (fun st n => n = 5 ∧ st = 3),
   body (zzhHigher "čl. 116 st. 2") (fun st n => n < 2 * st), body (zzhHigher "čl. 116 st. 4") (fun st n => n = 5 ∧ st = 3),
   body (k10Higher "čl. 116 st. 4") (fun st n => n < 2 * st), body (posHigher "čl. 111 st. 4") (fun st n => n < 2 * st),
   body (zzhHigher "čl. 113 st. 4") (fun st n => n < 2 * st), fairBody]

theorem elections_compliable (s : Unit) : JointlyCompliable electionRules s := by
  refine jointly_of_all ⟨3, 2, 2, 3⟩ ?_
  intro n hn
  simp only [electionRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Body.size, Fair])

/-- Commission for objections: five members, two of them students. -/
def objectionRules : List (Norm Unit Body) :=
  [body (k10Higher "čl. 119 st. 8") (fun st n => n = 5 ∧ st = 2), body (posHigher "čl. 114 st. 8") (fun st n => n = 5 ∧ st = 2),
   body (zzhHigher "čl. 116 st. 8") (fun st n => n = 5 ∧ st = 2), fairBody]

theorem objections_compliable (s : Unit) : JointlyCompliable objectionRules s := by
  refine jointly_of_all ⟨2, 3, 2, 3⟩ ?_
  intro n hn
  simp only [objectionRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Body.size, Fair])

/-- Commission for the election of a teacher: at least three members, some of them from the field; at least five, with
one from each field, when the subject is multidisciplinary. -/
def selectionRules (fields : Nat) : List (Norm Unit Body) :=
  [body (k10Higher "čl. 77") (fun f n => 3 ≤ n ∧ 2 ≤ f), body (k10Higher "čl. 78") (fun f n => 5 ≤ n ∧ fields ≤ f),
   body (hnkHigher "čl. 65 st. 2") (fun f n => 3 ≤ n ∧ n < 2 * f),
   body (posHigher "čl. 70") (fun f n => 3 ≤ n ∧ 2 ≤ f), body (posHigher "čl. 71") (fun f n => 5 ≤ n ∧ fields ≤ f),
   body (sbkHigher "čl. 81 st. 1") (fun f n => 3 ≤ n ∧ 1 ≤ f), body (sbkHigher "čl. 81 st. 2") (fun f n => 5 ≤ n ∧ fields ≤ f),
   body (zzhHigher "čl. 73") (fun f n => 3 ≤ n ∧ 1 ≤ f), body (zzhHigher "čl. 74") (fun f n => 5 ≤ n ∧ fields ≤ f), fairBody]

/-- **Commissions for the election of teachers**, whatever the number of fields. -/
theorem selections_compliable (fields : Nat) (s : Unit) : JointlyCompliable (selectionRules fields) s := by
  refine jointly_of_all ⟨2 * fields + 6, 0, fields + 3, fields + 3⟩ ?_
  intro n hn
  simp only [selectionRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp only [Body.size, Fair]; omega)

/-- Expert commission on the conditions of a new institution: five members, at least one of them for the founder. -/
def expertRules : List (Norm Unit Body) :=
  [body (k10Higher "čl. 24 st. 2") (fun f n => n = 5 ∧ 1 ≤ f), body (sbkHigher "čl. 24 st. 2") (fun f n => n = 5 ∧ 1 ≤ f),
   fairBody]

theorem experts_compliable (s : Unit) : JointlyCompliable expertRules s := by
  refine jointly_of_all ⟨1, 4, 2, 3⟩ ?_
  intro n hn
  simp only [expertRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Body.size, Fair])

/-- Five members as three, one and one (HNK law čl. 14 st. 6, 17 st. 3): three university teachers, and two others. -/
def threeOneOneRules : List (Norm Unit Body) :=
  [body (hnkHigher "čl. 14 st. 6") (fun f n => n = 5 ∧ f = 3), body (hnkHigher "čl. 17 st. 3") (fun f n => n = 5 ∧ f = 3),
   fairBody]

theorem threeOneOne_compliable (s : Unit) : JointlyCompliable threeOneOneRules s := by
  refine jointly_of_all ⟨3, 2, 2, 3⟩ ?_
  intro n hn
  simp only [threeOneOneRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Body.size, Fair])

/-! ## End of the school year in the Posavina primary school law (čl. 50, 52, 53) -/

open BihLaw.Search

/-- A pupil at the end of the teaching year: grade I to IX as 0 to 8, number of subjects failed with 3 for 'three or
more', whether one of them was failed the year before, and developmental difficulties. -/
structure Pupil where
  grade : Fin 9
  failed : Fin 4
  sameSubject : Bool
  difficulties : Bool
  deriving DecidableEq, Repr

def grades : Enumeration (Fin 9) := ⟨[0, 1, 2, 3, 4, 5, 6, 7, 8], by decide⟩
def failures : Enumeration (Fin 4) := ⟨[0, 1, 2, 3], by decide⟩

def pupils : Enumeration Pupil :=
  ((grades.prod failures).prod (Enumeration.bool.prod Enumeration.bool)).map
    (fun p => ⟨p.1.1, p.1.2, p.2.1, p.2.2⟩) (fun ⟨a, b, c, d⟩ => ⟨((a, b), (c, d)), rfl⟩)

inductive Outcome where
  | movesUp
  | remedialExam
  | repeats
  deriving DecidableEq, Repr

def fixes (article : String) (test : Pupil → Bool) (v : Outcome) : FixingNorm Pupil Outcome where
  norm := { source := posPrimary article, scope := fun s => test s = true, deontic := .duty fun _ c => c = v }
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

/-- Grades I to V with developmental difficulties never repeat (čl. 52 st. 5); the other rules are read without them. -/
def exempt (p : Pupil) : Bool := p.difficulties && decide (p.grade.val ≤ 4)

def yearEnd : List (FixingNorm Pupil Outcome) :=
  [fixes "čl. 50" (fun p => p.failed == 0) .movesUp,
   fixes "čl. 52 st. 2" (fun p => p.sameSubject && decide (1 ≤ p.failed.val) && !exempt p) .repeats,
   fixes "čl. 52 st. 5" exempt .movesUp,
   fixes "čl. 53 st. 1" (fun p => decide (4 ≤ p.grade.val) && (p.failed == 1 || p.failed == 2) && !exempt p) .remedialExam]

/-- Over all 144 cases, the only collision is that of čl. 52 st. 2 with čl. 53 st. 1. -/
theorem year_end_collisions :
    ((report yearEnd pupils.all).map (·.2)).eraseDups =
      [("čl. 52 st. 2", "čl. 53 st. 1"), ("čl. 53 st. 1", "čl. 52 st. 2")] := by
  rfl

/-- A seventh-grader who fails one subject for the second year: repeats the grade (čl. 52 st. 2), and is sent to the
remedial exam (čl. 53 st. 1). -/
theorem year_end_witness :
    (⟨6, 1, true, false⟩, "čl. 52 st. 2", "čl. 53 st. 1") ∈ report yearEnd pupils.all := by
  decide

end BihLaw.Collective.CantonalEducation
