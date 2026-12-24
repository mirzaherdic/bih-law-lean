import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1446: another candidate from the reserve list after a failed probation (Posavina Zakon o državnim službenicima i namještenicima čl. 68 st. 5), when the list is no longer kept (čl. 66 st. 4)

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Narodne novine Županije Posavske 9/13,
11/13, 2/14, 6/17), employees ('namještenici'). Formalized in MH-1032; the Tuzlanski counterpart is BIH-1404 (MH-1018).

* Čl. 66 st. 3: 'Namještenik stupa na posao nakon što rješenje o prijemu u radni odnos postane konačno.'
* Čl. 66 st. 4: 'Kandidati koji nisu primljeni u radni odnos, a ispunjavaju sve uvjete javnog natječaja čine rezervnu listu uspješnih
  kandidata i ta lista se čuva tri mjeseca od dana konačnosti rješenja o prijemu namještenika, a najduže do isteka probnog rada za
  primljenog kandidata.'
* Čl. 68 st. 1: 'Kada se radi o prvom zapošljavanju u tijelu državne službe, namještenik prolazi period probnog rada. Period probnog rada
  namještenika … ukupno traje tri mjeseca.'
* Čl. 68 st. 4: '… ako je ocjena nezadovoljavajuća donosi se rješenje o prestanku radnog odnosa tom namješteniku.'
* Čl. 68 st. 5: 'U slučaju kada se donese rješenje o prestanku radnog odnosa namješteniku iz razloga utvrđenih u stavku (4) ovog članka,
  rukovoditelj tijela državne službe prima u radni odnos drugog kandidata sa rezervne liste iz članka 66.(4) ovog Zakona, …'

**The clash of periods.** Both periods last three months; the list's runs from the day the employment decision became final, the
probation from the day the employee starts, which may only be after that. So whenever the employee starts on a later day and serves
the whole probation, the list has lapsed before the dismissal (`full_probation_impossible`).

**The reading.** A candidate is employed 'sa rezervne liste' only while the list is kept: 'čuva se … a najduže do' sets the end of the
list, and čl. 68 st. 5 refers to that very list. If the period only bound the body to keep the document and a candidate could still be
called from it later, the duty could be met (`meetable_if_list_usable_later`). If 'a najduže do isteka probnog rada' lengthened the list
to the end of the probation, a decision made on that last day would still find it (`last_day_met_if_extended`), a later one would not
(`later_impossible_if_extended`); but 'najduže' sets an upper limit, it does not lengthen.
-/

namespace BihLaw.Findings.Bih1446

open BihLaw
open BihLaw.Findings.Bih0409 (plusMonths)

/-- An employee taken on after a public competition and dismissed. -/
structure Situation where
  /-- first employment in a civil service body (čl. 68 st. 1) -/
  firstEmployment : Bool
  /-- the grade of the probation is unsatisfactory (čl. 68 st. 3, 4) -/
  unsatisfactory : Bool
  /-- candidates who met all conditions of the competition and were not employed (čl. 66 st. 4) -/
  reserve : Nat
  /-- the day the employment decision became final -/
  final : Date
  /-- the day the employee started work -/
  starts : Date
  /-- the day of the decision ending the employment -/
  dismissed : Date
  final_valid : final.Valid
  starts_valid : starts.Valid
  dismissed_valid : dismissed.Valid
  /-- the employee starts only once the decision is final (čl. 66 st. 3) -/
  starts_after : final ≤ starts
  dismissed_after : starts ≤ dismissed

/-- Čl. 68 st. 1: three months from the start. -/
def probationEnd (s : Situation) : Date := plusMonths s.starts 3

/-- Čl. 66 st. 4: the list is kept on day `d`: three months from finality, at the longest until the probation ends. -/
def listKept (s : Situation) (d : Date) : Prop := d ≤ plusMonths s.final 3 ∧ d ≤ probationEnd s

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

/-- Čl. 68 st. 5 (quoted above).

Conditions encoded: first employment, so a probation (st. 1); an unsatisfactory grade, for which the employment was ended (st. 4); and
someone on the reserve list, so that its being empty is not what makes the duty impossible.

Complying (conduct: the day a candidate from the list is employed): a calendar day, not before the decision ending the employment, which
is the case the duty arises in ('U slučaju kada se donese rješenje o prestanku radnog odnosa'), and on which the list of čl. 66 st. 4 is
still kept. -/
def employFromList : Norm Situation Date :=
  { source := src "čl. 68 st. 5",
    scope := fun s => s.firstEmployment = true ∧ s.unsatisfactory = true ∧ 0 < s.reserve,
    deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d ∧ listKept s d }

/-- Three months later keeps the order of days. -/
theorem plusMonths_lt {a b : Date} (ha : a.Valid) (hb : b.Valid) (h : a < b) : plusMonths a 3 < plusMonths b 3 := by
  have hl := (Date.lt_iff_lex ha hb).1 h
  have da := Date.daysIn_le a.year a.month
  have db := Date.daysIn_le b.year b.month
  obtain ⟨_, _, _, _⟩ := ha
  obtain ⟨_, _, _, _⟩ := hb
  have ca : (a.month - 1 + 3) / 12 = 0 ∨ (a.month - 1 + 3) / 12 = 1 := by omega
  have cb : (b.month - 1 + 3) / 12 = 0 ∨ (b.month - 1 + 3) / 12 = 1 := by omega
  simp only [Date.lt_def, Date.key, plusMonths]
  rcases hl with hl | ⟨hy, hl | ⟨hm, hl⟩⟩ <;> rcases ca with ca | ca <;> rcases cb with cb | cb <;> omega

/-- Whenever the employee started after the day of finality and served the whole probation, no day complies. -/
theorem full_probation_impossible (s : Situation) (ha : employFromList.applies s) (hs : s.final < s.starts)
    (hd : probationEnd s ≤ s.dismissed) : ImpossibleDutyAt employFromList s := by
  refine ⟨ha, fun d hc => ?_⟩
  have h1 : plusMonths s.final 3 < plusMonths s.starts 3 := plusMonths_lt s.final_valid s.starts_valid hs
  have h2 : plusMonths s.starts 3 ≤ s.dismissed := hd
  have h3 : s.dismissed ≤ d := hc.2.1
  have h4 : d ≤ plusMonths s.final 3 := hc.2.2.1
  simp only [Date.lt_def, Date.le_def] at h1 h2 h3 h4
  omega

/-- The witness: the employment decision became final on 1 March 2027, the employee started on 5 March, served the whole
probation and was dismissed on 5 June for an unsatisfactory grade; two candidates are on the reserve list. -/
def witness : Situation :=
  { firstEmployment := true, unsatisfactory := true, reserve := 2,
    final := ⟨2027, 3, 1⟩, starts := ⟨2027, 3, 5⟩, dismissed := ⟨2027, 6, 5⟩,
    final_valid := by decide, starts_valid := by decide, dismissed_valid := by decide,
    starts_after := by decide, dismissed_after := by decide }

/-- The duty governs the witness and no day meets it: the list was kept until 1 June 2027, the case for using it arose on
5 June. -/
theorem defect : ImpossibleDuty employFromList :=
  ⟨witness, full_probation_impossible witness (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩) (by decide) (by decide)⟩

/-- Control: graded and dismissed on 20 May, while the probation still runs, the duty can be met. -/
def early : Situation :=
  { witness with dismissed := ⟨2027, 5, 20⟩, dismissed_valid := by decide, dismissed_after := by decide }

theorem early_met : ¬ ImpossibleDutyAt employFromList early :=
  fun h => h.2 ⟨2027, 5, 25⟩ ⟨by decide, by decide, by decide, by decide⟩

/-- The reading not taken: the period binds the body to keep the document, and a candidate may be called from it later. -/
def employFromOldList : Norm Situation Date :=
  { employFromList with deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d }

theorem meetable_if_list_usable_later : ¬ ImpossibleDuty employFromOldList :=
  not_impossibleDuty_of_meetable (n := employFromOldList) rfl fun s _ => ⟨s.dismissed, s.dismissed_valid, Nat.le_refl _⟩

/-- The other reading not taken: the list is kept to the end of the probation even after its three months. -/
def employFromExtendedList : Norm Situation Date :=
  { employFromList with deontic := .duty fun s d => d.Valid ∧ s.dismissed ≤ d ∧ d ≤ probationEnd s }

/-- Then a decision on the last day of the probation, as in the witness, still finds the list that day. -/
theorem last_day_met_if_extended : ¬ ImpossibleDutyAt employFromExtendedList witness :=
  fun h => h.2 ⟨2027, 6, 5⟩ ⟨by decide, by decide, by decide⟩

/-- And a decision two days later does not. -/
def later : Situation :=
  { witness with dismissed := ⟨2027, 6, 7⟩, dismissed_valid := by decide, dismissed_after := by decide }

theorem later_impossible_if_extended : ImpossibleDutyAt employFromExtendedList later := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, fun d hc => ?_⟩
  have h1 : (20270607 : Nat) ≤ d.key := hc.2.1
  have h2 : d.key ≤ 20270605 := hc.2.2
  omega

end BihLaw.Findings.Bih1446
