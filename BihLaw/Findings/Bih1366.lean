import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1366: an employee (namještenik) in Unsko-sanski kanton absent without excuse for two days in a row: a severe breach (USK Zakon o državnoj službi čl. 56 st. 3 tač. h, 84 st. 1) vs a light one (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 4, 54)

Formalized in MH-1011.

USK Zakon o državnoj službi:
* čl. 55 st. 1: liability for breaches 'nastalih kao rezultat njegove krivice'. Čl. 56 st. 3: 'Teške povrede službene dužnosti su: … h)
  neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom jednog mjeseca,'.
* čl. 59 st. 1 tač. b: for severe breaches up to 'prestanak radnog odnosa u državnoj službi'.
* čl. 84 st. 1: 'Odredbe ovog Zakona o državnim službenicima koje se odnose na … prestanak radnog odnosa, disciplinsku odgovornost,
  krivični postupak, suspenziju, … primjenjuju se i na namještenike u organima državne službe, ako ovim Zakonom nije drugačije
  propisano.' Dio III (employees) has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 4) neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom jednog
  mjeseca;'.
* čl. 54 st. 1 tač. 1: for light breaches 'opomena', 'javna opomena'; the end of employment only for severe ones (tač. 2).
* čl. 53 st. 3: severe breaches are those the (federal) Zakon o državnoj službi lays down for civil servants; its čl. 55 st. 2 tač. h
  lists 'neopravdan izostanak s posla' without a number of days.
* čl. 52: liability for breaches 'utvrđene ovim ili drugim zakonom …, odnosno propisom vlade kantona'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The conduct is the class the disciplinary body gives the absence; the class decides which sanctions are open.
* The two laws describe the absence in the same words. Both alternatives (two days in a row, three in a month) are encoded; 'dva dana' and
  'tri dana' are read as at least so many.
* ZN čl. 53 st. 3 is read as not reaching the absence st. 2 tač. 4 itself lists as light: otherwise tač. 4 would have no case left. On
  the opposite reading both laws class it as severe (`apart_if_severe`).
* ZN čl. 52 lets another law add breaches; it does not say that such a law may reclassify one that čl. 53 st. 2 lists. It is no
  `yields` clause.
* 'neopravdan' is an open term in both laws: the disciplinary body decides whether the reasons excuse the absence.
* Bodies: the administration bodies of the canton itself (USK čl. 1), in both norms. Cities, municipalities and the services of čl. 93 are
  left out: there the cantonal law applies only 'ako posebnim zakonom nije drugačije propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1366

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An absence of a member of staff from work. -/
structure Absence where
  /-- An administration body or organisation of the canton (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- A 'namještenik' (USK čl. 2 st. 2, ZN čl. 3). -/
  employee : Bool
  /-- 'krivica' (USK čl. 55 st. 1) -/
  atFault : Bool
  /-- Days missed in a row. -/
  daysInRow : Nat
  /-- Days missed within one calendar month. -/
  daysInMonth : Nat
  deriving DecidableEq, Repr

/-- The class of a breach (USK čl. 56 st. 1, ZN čl. 53 st. 1). -/
inductive Class where
  | light
  | severe
  deriving DecidableEq, Repr

/-- USK čl. 56 st. 3 tač. h: 'neopravdan'. -/
def uskUnexcused : OpenTerm Absence :=
  { term := "neopravdan izostanak", source := uskSource "čl. 56 st. 3 tač. h"
    decidedBy := "the disciplinary commission (USK čl. 57 st. 4)"
    why := "the law gives no list of reasons that excuse an absence" }

/-- ZN čl. 53 st. 2 tač. 4: 'neopravdan'. -/
def znUnexcused : OpenTerm Absence :=
  { term := "neopravdan izostanak", source := znSource "čl. 53 st. 2 tač. 4"
    decidedBy := "the first-instance disciplinary commission (ZN čl. 56 st. 1)"
    why := "the law gives no list of reasons that excuse an absence" }

/-- The length both laws describe in the same words: two days in a row or three in a month. -/
def longEnough (a : Absence) : Prop := 2 ≤ a.daysInRow ∨ 3 ≤ a.daysInMonth

/-- USK čl. 56 st. 3 tač. h through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; fault; an unexcused absence of two days in a row or three in a month.
Compliant: the absence is classed as a severe breach. -/
def cantonal : Norm Absence Class :=
  { source := uskSource "čl. 56 st. 3 tač. h"
    enacted := 20170816
    scope := fun a => a.cantonalBody = true ∧ a.employee = true ∧ a.atFault = true ∧ uskUnexcused.Holds a ∧ longEnough a
    deontic := .duty fun _ c => c = .severe }

/-- ZN čl. 53 st. 2 tač. 4 with čl. 1 and 54 st. 1 tač. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; an unexcused absence of two days in a row or three in a month.
Compliant: the absence is classed as a light breach. -/
def federal : Norm Absence Class :=
  { source := znSource "čl. 53 st. 2 tač. 4, čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ a.employee = true ∧ znUnexcused.Holds a ∧ longEnough a
    deontic := .duty fun _ c => c = .light }

/-- Every absence both articles reach is a collision: one absence has one class. -/
theorem collide (a : Absence) (hc : cantonal.scope a) (hf : federal.scope a) : Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    fun _ ⟨h, h'⟩ => Class.noConfusion (h.symm.trans h')⟩

/-- Witness: an administrative employee of a cantonal ministry stays away on a Monday and Tuesday. -/
def witness : Absence :=
  { cantonalBody := true, employee := true, atFault := true, daysInRow := 2, daysInMonth := 2 }

/-- If the absence is found unexcused, the cantonal law makes the two days in a row a severe breach, for which employment can be
ended; ZN makes the same two days a light one, for which only a warning or a public warning can be given. -/
theorem conflict (h : Determined [uskUnexcused, znUnexcused] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, h _ (List.Mem.head _), Or.inl (by decide)⟩
      ⟨rfl, rfl, h _ (List.Mem.tail _ (List.Mem.head _)), Or.inl (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not followed: ZN čl. 53 st. 3 with čl. 55 st. 2 tač. h of the Zakon o državnoj službi makes every unexcused absence a
severe breach, st. 2 tač. 4 notwithstanding. -/
def federalSevere : Norm Absence Class :=
  { federal with deontic := .duty fun _ c => c = .severe }

/-- On that reading the two laws agree. -/
theorem apart_if_severe (a : Absence) : ¬ Collide cantonal federalSevere a :=
  fun ⟨_, _, h⟩ => h .severe ⟨rfl, rfl⟩

/-- Control: a single day in the month is outside both items. -/
theorem no_collision_one_day (a : Absence) (h : a.daysInRow ≤ 1) (hm : a.daysInMonth ≤ 1) : ¬ Collide cantonal federal a := by
  intro hc
  have hl : longEnough a := hc.1.1.2.2.2.2
  unfold longEnough at hl
  omega

end BihLaw.Findings.Bih1366
