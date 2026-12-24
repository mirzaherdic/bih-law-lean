import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1386: end of employment of an employee (namještenik) in Županija Posavska who must serve a prison sentence: only if longer than six months (čl. 48 tač. h, 72) vs if the absence is longer than three months (FBiH Zakon o namještenicima čl. 70 st. 1 tač. 9)

Formalized in MH-1013.

Posavina Zakon o državnim službenicima i namještenicima:
* čl. 48: 'Državnom službeniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima: … h) ako je pravomoćno osuđen na
  izdržavanje kazne zatvora u trajanju dužem od šest mjeseca - danom stupanja na izdržavanje kazne;'. No other item speaks of a
  sentence.
* čl. 72: the provisions on, among others, 'plaće i naknade …, prestanak radnog odnosa, stegovnu odgovornost, kazneni postupak'
  'primjenjuju se i na namještenike u tijelima državne službe, ako ovim Zakonom nije drugačije propisano'. Chapter III (employees)
  has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 70 st. 1 (as worded by 103/21): 'Namješteniku prestaje radni odnos u organu državne službe u sljedećim slučajevima i to: … 9) ako je
  osuđen za krivično djelo i zbog izdržavanja kazne zatvora mora biti odsutan sa rada duže od tri mjeseca - na dan stupanja na
  izvršenje kazne zatvora;'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* Conduct: whether employment is ended, on the day the sentence begins, because of the sentence. The other cases of both lists (a
  disciplinary dismissal for the same offence, notice, agreement) are left out of the conduct, for both laws alike.
* The cantonal list is closed ('u sljedećim slučajevima'), so a sentence of six months or less is no ground to end employment: the norm is
  a duty in both directions. If the list were only examples, the head could end employment and meet both (`apart_if_open_list`).
* The length of the sentence (cantonal) and of the absence (ZN) are two fields: they differ where part of the sentence was served in
  detention. Both are counted in days; a month is taken as 30 days, and the witness (120 days) lies far from both limits.
* ZN's 'osuđen' is read as finally convicted: a sentence is served only after a final judgment.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other ('ako ovim
  Zakonom nije drugačije propisano' in čl. 72 looks only to the cantonal law itself) (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1386

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An employee who begins to serve a prison sentence. -/
structure Sentence where
  /-- A cantonal or municipal administrative body of the canton (čl. 1 st. 2, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (čl. 1 st. 4, ZN čl. 3). -/
  employee : Bool
  /-- 'pravomoćno osuđen' for a criminal offence, and the sentence begins today -/
  begins : Bool
  /-- Length of the sentence, in days. -/
  sentenceDays : Nat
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

/-- Čl. 48 tač. h through čl. 72 (quoted above).

Conditions encoded: a body of the canton; an employee; a final prison sentence that begins. Compliant: employment ends because of it
exactly when the sentence is longer than six months (a closed list). -/
def cantonal : Norm Sentence Decision :=
  { source := zpSource "čl. 48 tač. h, čl. 72"
    enacted := 20131128
    scope := fun s => s.inCanton = true ∧ s.employee = true ∧ s.begins = true
    deontic := .duty fun s d => d = .ends ↔ 6 * month < s.sentenceDays }

/-- ZN čl. 70 st. 1 tač. 9 with čl. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; a sentence that begins and keeps the employee from work for more
than three months. Compliant: employment ends. -/
def federal : Norm Sentence Decision :=
  { source := znSource "čl. 70 st. 1 tač. 9"
    enacted := 20050816
    scope := fun s => s.inCanton = true ∧ s.employee = true ∧ s.begins = true ∧ 3 * month < s.absenceDays
    deontic := .duty fun _ d => d = .ends }

/-- Every absence over three months for a sentence of at most six is a collision. -/
theorem collide (s : Sentence) (h : federal.scope s) (hs : s.sentenceDays ≤ 6 * month) : Collide cantonal federal s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Nat.not_lt_of_le hs (h₁.1 h₂)⟩

/-- Witness: an employee of a cantonal body begins to serve a sentence of four months and is absent for all of it. -/
def witness : Sentence :=
  { inCanton := true, employee := true, begins := true, sentenceDays := 120, absenceDays := 120 }

/-- In the witness ZN ends employment on the day the sentence begins (four months of absence); the cantonal law has no such case for a
sentence of four months, so employment goes on. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, by decide⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a sentence over six months both laws end employment. -/
theorem no_collision_long (s : Sentence) (h : 6 * month < s.sentenceDays) : ¬ Collide cantonal federal s :=
  fun ⟨_, _, hc⟩ => hc .ends ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

/-- The reading not followed: the cantonal list is not closed, so it only orders the end above six months. -/
def cantonalOpen : Norm Sentence Decision :=
  { cantonal with deontic := .duty fun s d => 6 * month < s.sentenceDays → d = .ends }

/-- On that reading the head can end employment and meet both. -/
theorem apart_if_open_list (s : Sentence) : ¬ Collide cantonalOpen federal s :=
  fun ⟨_, _, h⟩ => h .ends ⟨fun _ => rfl, rfl⟩

end BihLaw.Findings.Bih1386
