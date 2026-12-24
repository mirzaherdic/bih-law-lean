import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1365: an employee (namještenik) in Tuzlanski kanton absent without excuse for two days in a row: a severe breach (TK čl. 59 st. 4 tač. и, 85 st. 1) vs a light one (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 4, 54)

Formalized in MH-1009.

TK Zakon o državnoj službi:
* čl. 59 st. 1: liability for breaches 'настале као резултат његове кривице'. St. 4: 'Тешке повреде службене дужности су: … и)
  неоправдан изостанак с посла два дана узастопно или до пет дана са прекидима током 30 дана;'.
* čl. 60 st. 1 tač. б: for severe breaches up to 'престанак радног односа у државној служби'.
* čl. 85 st. 1: the provisions on civil servants that concern, among others, 'дисциплинску одговорност, дисциплински поступак и
  суспензију' 'на одговарајући начин се примјењују и на намјештенике у органима државне службе, ако овим законом за намјештенике
  није другачије прописано'. Chapter IX (employees) has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 4) neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom jednog
  mjeseca;'.
* čl. 54 st. 1 tač. 1: for light breaches 'opomena', 'javna opomena'; the end of employment only for severe ones (tač. 2).
* čl. 53 st. 3: severe breaches are those the (federal) Zakon o državnoj službi lays down for civil servants; its čl. 55 st. 2 tač. h
  lists 'neopravdan izostanak s posla' without a number of days.
* čl. 52: liability for breaches 'utvrđene ovim ili drugim zakonom'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The conduct is the class the disciplinary body gives the absence; the class decides which sanctions are open.
* ZN čl. 53 st. 3 is read as not reaching the absence st. 2 tač. 4 itself lists as light: otherwise tač. 4 would have no case left. On
  the opposite reading both laws class it as severe (`apart_if_severe`).
* ZN čl. 52 lets another law add breaches; it does not say that such a law may reclassify one that čl. 53 st. 2 lists. It is no
  `yields` clause (as in BIH-1161 and BIH-1165).
* 'до пет дана са прекидима' is read as two to five days with breaks.
* 'neopravdan' is an open term in both laws: the disciplinary body decides whether the reasons excuse the absence.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1365

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An absence of a member of staff from work. -/
structure Absence where
  /-- A body of the canton, its cities or municipalities (TK čl. 2 st. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (TK čl. 2 st. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'кривица' (TK čl. 59 st. 1) -/
  atFault : Bool
  /-- Days missed in a row. -/
  daysInRow : Nat
  /-- The days were missed with breaks between them. -/
  withBreaks : Bool
  /-- Days missed within 30 days. -/
  daysIn30 : Nat
  /-- Days missed within one calendar month. -/
  daysInMonth : Nat
  deriving DecidableEq, Repr

/-- The class of a breach (TK čl. 59 st. 2, ZN čl. 53 st. 1). -/
inductive Class where
  | light
  | severe
  deriving DecidableEq, Repr

/-- TK čl. 59 st. 4 tač. и: 'неоправдан'. -/
def tkUnexcused : OpenTerm Absence :=
  { term := "неоправдан изостанак", source := tkSource "čl. 59 st. 4 tač. и"
    decidedBy := "the disciplinary commission (TK čl. 61 st. 4)"
    why := "the law gives no list of reasons that excuse an absence" }

/-- ZN čl. 53 st. 2 tač. 4: 'neopravdan'. -/
def znUnexcused : OpenTerm Absence :=
  { term := "neopravdan izostanak", source := znSource "čl. 53 st. 2 tač. 4"
    decidedBy := "the first-instance disciplinary commission (ZN čl. 56 st. 1)"
    why := "the law gives no list of reasons that excuse an absence" }

/-- TK čl. 59 st. 4 tač. и through čl. 85 st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee; fault; an unexcused absence of two days in a row, or of two to five days with
breaks within 30 days. Compliant: the absence is classed as a severe breach. -/
def cantonal : Norm Absence Class :=
  { source := tkSource "čl. 59 st. 4 tač. и"
    enacted := 20170518
    scope := fun a => a.inCanton = true ∧ a.employee = true ∧ a.atFault = true ∧ tkUnexcused.Holds a ∧
      (a.daysInRow = 2 ∨ (a.withBreaks = true ∧ 2 ≤ a.daysIn30 ∧ a.daysIn30 ≤ 5))
    deontic := .duty fun _ c => c = .severe }

/-- ZN čl. 53 st. 2 tač. 4 with čl. 1 and 54 st. 1 tač. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; an unexcused absence of two days in a row, or of three days in a
month. Compliant: the absence is classed as a light breach. -/
def federal : Norm Absence Class :=
  { source := znSource "čl. 53 st. 2 tač. 4, čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun a => a.inCanton = true ∧ a.employee = true ∧ znUnexcused.Holds a ∧ (a.daysInRow = 2 ∨ a.daysInMonth = 3)
    deontic := .duty fun _ c => c = .light }

/-- Every absence both articles reach is a collision: one absence has one class. -/
theorem collide (a : Absence) (hc : cantonal.scope a) (hf : federal.scope a) : Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf,
    fun _ ⟨h, h'⟩ => Class.noConfusion (h.symm.trans h')⟩

/-- Witness: an administrative employee of a cantonal body stays away on a Monday and Tuesday. -/
def witness : Absence :=
  { inCanton := true, employee := true, atFault := true, daysInRow := 2, withBreaks := false, daysIn30 := 2, daysInMonth := 2 }

/-- If the absence is found unexcused, the cantonal law makes the two days in a row a severe breach, for which employment can be
ended; ZN makes the same two days a light one, for which only a warning or a public warning can be given. -/
theorem conflict (h : Determined [tkUnexcused, znUnexcused] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, h _ (List.Mem.head _), Or.inl rfl⟩
      ⟨rfl, rfl, h _ (List.Mem.tail _ (List.Mem.head _)), Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not followed: ZN čl. 53 st. 3 with čl. 55 st. 2 tač. h of the Zakon o državnoj službi makes every unexcused absence a
severe breach, st. 2 tač. 4 notwithstanding. -/
def federalSevere : Norm Absence Class :=
  { federal with deontic := .duty fun _ c => c = .severe }

/-- On that reading the two laws agree. -/
theorem apart_if_severe (a : Absence) : ¬ Collide cantonal federalSevere a :=
  fun ⟨_, _, h⟩ => h .severe ⟨rfl, rfl⟩

/-- Control: a single day is outside tač. и. -/
theorem no_collision_one_day (a : Absence) (h : a.daysInRow = 1) (hb : a.withBreaks = false) : ¬ Collide cantonal federal a := by
  intro hc
  cases hc.1.1.2.2.2.2 with
  | inl h2 => exact absurd (h.symm.trans h2) (by decide)
  | inr h2 => exact Bool.noConfusion (hb.symm.trans h2.1)

end BihLaw.Findings.Bih1365
