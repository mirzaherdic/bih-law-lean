import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1369: an employee (namještenik) in Zapadnohercegovački kanton absent without excuse for two days in a row: a severe breach (ŽZH Zakon o državnim službenicima čl. 61 st. 4 tač. g, Zakon o namještenicima čl. 51 st. 1) vs a light one (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 4, 54)

Formalized in MH-1017. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH Zakon o
namještenicima u organima državne službe, "ZDS" the canton's Zakon o državnim službenicima.

The canton:
* ŽZH čl. 51 st. 1: 'Odredbe Zakona o državnim službenicima … koje se odnose na stegovnu odgovornost državnih službenika, primjenjuju
  se i na namještenike u tijelima državne službe u Županiji Zapadnohercegovačkoj.' The law has no other rule on discipline.
* ZDS čl. 61 st. 1: liability for breaches 'nastale kao rezultat njegove krivice'. St. 3 tač. d (light): 'neopravdan izostanak s posla jedan
  dan;'. St. 4: 'Teške povrede službene dužnosti su: … g) neopravdan izostanak s posla dva ili više dana.'
* ZDS čl. 63 st. 2 tač. d: for severe breaches up to 'prestanak radnog odnosa u državnoj službi'; ŽZH čl. 53 tač. j ends the employment
  of an employee on that penalty.

ZN:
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
to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause by which
ZN gives way.

Modelling choices.
* The conduct is the class the disciplinary body gives the absence; the class decides which sanctions are open.
* The cantonal item counts days whether or not they follow each other (`days`); ZN wants two in a row or three in one month. The norms
  collide where both are met. 'dva dana' and 'tri dana' in ZN are read as at least so many.
* ZN čl. 53 st. 3 is read as not reaching the absence st. 2 tač. 4 itself lists as light: otherwise tač. 4 would have no case left. On
  the opposite reading both laws class it as severe (`apart_if_severe`).
* ZN čl. 52 lets another law add breaches; it does not say that such a law may reclassify one that čl. 53 st. 2 lists. It is no
  `yields` clause.
* 'neopravdan' is an open term in both laws: the disciplinary body decides whether the reasons excuse the absence.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`). ŽZH čl. 56 yields to special laws only for other bodies than those of čl. 1, which are left out.
-/

namespace BihLaw.Findings.Bih1369

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def zdsSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An absence of a member of staff from work. -/
structure Absence where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (ŽZH čl. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'krivica' (ZDS čl. 61 st. 1) -/
  atFault : Bool
  /-- All the days missed. -/
  days : Nat
  /-- The longest run of days missed in a row. -/
  daysInRow : Nat
  /-- The most days missed within one calendar month. -/
  daysInMonth : Nat
  /-- The disciplinary proceedings began before the amending law 14/13 entered into force (ŽZH čl. 63). -/
  begunBefore14_13 : Bool
  deriving DecidableEq, Repr

/-- The class of a breach (ZDS čl. 61 st. 2, ZN čl. 53 st. 1). -/
inductive Class where
  | light
  | severe
  deriving DecidableEq, Repr

/-- ZDS čl. 61 st. 4 tač. g: 'neopravdan'. -/
def zzhUnexcused : OpenTerm Absence :=
  { term := "neopravdan izostanak", source := zdsSource "čl. 61 st. 4 tač. g"
    decidedBy := "the disciplinary council (Stegovno vijeće, čl. 62 st. 3)"
    why := "the law gives no list of reasons that excuse an absence" }

/-- ZN čl. 53 st. 2 tač. 4: 'neopravdan'. -/
def znUnexcused : OpenTerm Absence :=
  { term := "neopravdan izostanak", source := znSource "čl. 53 st. 2 tač. 4"
    decidedBy := "the first-instance disciplinary commission (ZN čl. 56 st. 1)"
    why := "the law gives no list of reasons that excuse an absence" }

/-- ŽZH čl. 63: disciplinary proceedings begun and not finished before the amending law 14/13 entered into force 'okončat će se po
dosadašnjim propisima' (added in the cross-check, MH-1337). -/
def begunEarlier : Exception Absence :=
  { source := zzhSource "čl. 63", holds := fun x => x.begunBefore14_13 = true }

/-- ZDS čl. 61 st. 4 tač. g through ŽZH čl. 51 st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee; fault; an unexcused absence of two or more days. Compliant: the absence is
classed as a severe breach. -/
def cantonal : Norm Absence Class :=
  { source := zdsSource "čl. 61 st. 4 tač. g"
    enacted := 20130801 -- 14/13, which wrote ŽZH čl. 51 (MH-1337)
    scope := fun a => a.inCanton = true ∧ a.employee = true ∧ a.atFault = true ∧ zzhUnexcused.Holds a ∧ 2 ≤ a.days
    exceptions := [begunEarlier]
    deontic := .duty fun _ c => c = .severe }

/-- ZN čl. 53 st. 2 tač. 4 with čl. 1 and 54 st. 1 tač. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; an unexcused absence of two days in a row or three in a month.
Compliant: the absence is classed as a light breach. -/
def federal : Norm Absence Class :=
  { source := znSource "čl. 53 st. 2 tač. 4, čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun a => a.inCanton = true ∧ a.employee = true ∧ znUnexcused.Holds a ∧ (2 ≤ a.daysInRow ∨ 3 ≤ a.daysInMonth)
    deontic := .duty fun _ c => c = .light }

theorem cantonal_applies (a : Absence) (hc : cantonal.scope a) (hn : a.begunBefore14_13 = false) : cantonal.applies a := by
  refine ⟨hc, fun e he hs => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hn.symm.trans hs)
  | tail _ h => cases h

/-- Every absence both articles reach is a collision: one absence has one class. -/
theorem collide (a : Absence) (hc : cantonal.scope a) (hf : federal.scope a) (hn : a.begunBefore14_13 = false) :
    Collide cantonal federal a :=
  ⟨cantonal_applies a hc hn, Norm.applies_of_no_exceptions rfl hf,
    fun _ ⟨h, h'⟩ => Class.noConfusion (h.symm.trans h')⟩

/-- Witness: an administrative employee of a cantonal ministry stays away on a Monday and Tuesday. -/
def witness : Absence :=
  { inCanton := true, employee := true, atFault := true, days := 2, daysInRow := 2, daysInMonth := 2,
    begunBefore14_13 := false }

/-- If the absence is found unexcused, the cantonal law makes the two days a severe breach, for which employment can be ended; ZN makes
the same two days in a row a light one, for which only a warning or a public warning can be given. -/
theorem conflict (h : Determined [zzhUnexcused, znUnexcused] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, h _ (List.Mem.head _), by decide⟩
      ⟨rfl, rfl, h _ (List.Mem.tail _ (List.Mem.head _)), Or.inl (by decide)⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not followed: ZN čl. 53 st. 3 with čl. 55 st. 2 tač. h of the Zakon o državnoj službi makes every unexcused absence a
severe breach, st. 2 tač. 4 notwithstanding. -/
def federalSevere : Norm Absence Class :=
  { federal with deontic := .duty fun _ c => c = .severe }

/-- On that reading the two laws agree. -/
theorem apart_if_severe (a : Absence) : ¬ Collide cantonal federalSevere a :=
  fun ⟨_, _, h⟩ => h .severe ⟨rfl, rfl⟩

/-- Control: two separate days in one month are outside ZN's item. -/
theorem no_collision_separate_days (a : Absence) (h : a.daysInRow ≤ 1) (hm : a.daysInMonth ≤ 2) : ¬ Collide cantonal federal a := by
  intro hc
  have hl : 2 ≤ a.daysInRow ∨ 3 ≤ a.daysInMonth := hc.2.1.1.2.2.2
  omega

end BihLaw.Findings.Bih1369
