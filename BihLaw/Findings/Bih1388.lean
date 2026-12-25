import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1388: end of employment of an employee (namještenik) in Zapadnohercegovački kanton who must serve a prison sentence: only if absent longer than six months (ŽZH Zakon o namještenicima čl. 53 tač. i) vs longer than three months (FBiH Zakon o namještenicima čl. 70 st. 1 tač. 9)

Formalized in MH-1017. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH Zakon o
namještenicima u organima državne službe.

ŽZH:
* čl. 53: 'Namješteniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima i to: … i) ako je osuđen za kazneno djelo i
  zbog izdržavanja kazne zatvora mora biti odsutan s rada duže od šest mjeseci - na dan stupanja na izvršenje kazne zatvora;'. No other
  item speaks of a sentence, and none refers to grounds of other laws.
* čl. 54 st. 1, 2: the head issues a decision on the end of employment on any of these grounds.

ZN:
* čl. 70 st. 1 (as worded by 103/21): 'Namješteniku prestaje radni odnos u organu državne službe u sljedećim slučajevima i to: … 9) ako je
  osuđen za krivično djelo i zbog izdržavanja kazne zatvora mora biti odsutan sa rada duže od tri mjeseca - na dan stupanja na
  izvršenje kazne zatvora;'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause by which
ZN gives way.

Modelling choices.
* Conduct: whether employment is ended, on the day the sentence begins, because of the sentence. The other cases of both lists (a
  disciplinary dismissal for the same offence, notice, agreement) are left out of the conduct, for both laws alike.
* The cantonal list is closed ('u sljedećim slučajevima i to'), so an absence of six months or less is no ground to end employment: the
  norm is a duty in both directions. If the list were only examples, the head could end employment and meet both (`apart_if_open_list`).
* Both laws count the absence from work, not the sentence. It is counted in days; a month is taken as 30 days, and the witness (120 days)
  lies far from both limits.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`). ŽZH čl. 56 yields to special laws only for other bodies than those of čl. 1, which are left out.
-/

namespace BihLaw.Findings.Bih1388

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An employee who begins to serve a prison sentence. -/
structure Sentence where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (ŽZH čl. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'osuđen' for a criminal offence, and the prison sentence begins today -/
  begins : Bool
  /-- Absence from work the sentence makes necessary, in days. -/
  absenceDays : Nat
  deriving DecidableEq, Repr

/-- A month, in days. -/
def month : Nat := 30

/-- What happens to the employment on that day because of the sentence. -/
inductive Decision where
  | ends
  | continues
  deriving DecidableEq, Repr

/-- ŽZH čl. 53 tač. i (quoted above).

Conditions encoded: a body in the canton; an employee; a prison sentence that begins. Compliant: employment ends because of it exactly
when it keeps the employee from work for more than six months (a closed list). -/
def cantonal : Norm Sentence Decision :=
  { source := zzhSource "čl. 53 tač. i"
    enacted := 20081118
    scope := fun s => s.inCanton = true ∧ s.employee = true ∧ s.begins = true
    deontic := .duty fun s d => d = .ends ↔ 6 * month < s.absenceDays }

/-- ZN čl. 70 st. 1 tač. 9 with čl. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; a sentence that begins and keeps the employee from work for more
than three months. Compliant: employment ends. -/
def federal : Norm Sentence Decision :=
  { source := znSource "čl. 70 st. 1 tač. 9"
    enacted := 20211230 -- 103/21, which wrote čl. 70 (MH-1337)
    scope := fun s => s.inCanton = true ∧ s.employee = true ∧ s.begins = true ∧ 3 * month < s.absenceDays
    deontic := .duty fun _ d => d = .ends }

/-- Every absence over three and up to six months is a collision. -/
theorem collide (s : Sentence) (h : federal.scope s) (hs : s.absenceDays ≤ 6 * month) : Collide cantonal federal s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Nat.not_lt_of_le hs (h₁.1 h₂)⟩

/-- Witness: an employee of a cantonal body begins to serve a sentence that keeps the employee from work for four months. -/
def witness : Sentence :=
  { inCanton := true, employee := true, begins := true, absenceDays := 120 }

/-- In the witness ZN ends employment on the day the sentence begins (four months of absence); the cantonal law has no such case for an
absence of four months, so employment goes on. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, by decide⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for an absence over six months both laws end employment. -/
theorem no_collision_long (s : Sentence) (h : 6 * month < s.absenceDays) : ¬ Collide cantonal federal s :=
  fun ⟨_, _, hc⟩ => hc .ends ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

/-- The reading not followed: the cantonal list is not closed, so it only orders the end above six months. -/
def cantonalOpen : Norm Sentence Decision :=
  { cantonal with deontic := .duty fun s d => 6 * month < s.absenceDays → d = .ends }

/-- On that reading the head can end employment and meet both. -/
theorem apart_if_open_list (s : Sentence) : ¬ Collide cantonalOpen federal s :=
  fun ⟨_, _, h⟩ => h .ends ⟨fun _ => rfl, rfl⟩

end BihLaw.Findings.Bih1388
