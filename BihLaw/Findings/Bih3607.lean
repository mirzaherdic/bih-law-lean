import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3607 (rejected): pay of a judge of a Brčko court after a disciplinary measure: may be cut by up to 50 percent for up to a year (Zakon o VSTV čl. 58 st. 1 tač. c) vs may not be reduced during the mandate (Zakon o sudovima Brčko distrikta čl. 72 st. 3)

Rejected in MH-2439.

* Zakon o Visokom sudskom i tužilačkom vijeću BiH čl. 58 st. 1: 'Vijeće može izreći jednu ili više sljedećih disciplinskih mjera: … (c) smanjenje
  plaće ili naknade za iznos do 50 posto, na period do jedne godine'.
* Zakon o sudovima čl. 72 st. 3: 'Plaće, beneficije i druge naknade nosiocima sudijske funkcije se ne mogu umanjivati tokom trajanja njihovog mandata.'
* Zakon o sudovima čl. 38 ('Primjena drugih propisa') st. 1: 'Odredbama Zakona o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine propisani su uslovi i mandat za
  vršenje sudijske funkcije, imenovanje sudija, disciplinska odgovornost sudija, privremeno udaljenje sudija od vršenja dužnosti, nespojivost
  dužnosti sudija s drugim dužnostima, prestanak mandata sudija, imunitet u vršenju funkcije i …'.

The law on courts itself leaves the disciplinary liability of judges to the state law, measures included, and čl. 68 st. 1 has complaints
handled under that law too. Čl. 72 st. 3 is read with that reference: it keeps every other reduction (`general_cut_banned`), such as one in a
budget, and does not reach a measure of the Council. The reference is written as an exception. This is an inference from the heading and words of
čl. 38, not a clause 'osim ako'; were čl. 72 st. 3 read without it, the conflict would be genuine (`conflict_without_reference`).
BIH-1817 (Ustav Hercegovačko-neretvanskog kantona čl. 63 st. 3) differs: that constitution has no word on discipline.
-/

namespace BihLaw.Findings.Bih3607

/-- A reduction of the pay of a judge of the District during the mandate. -/
structure Cut where
  /-- A disciplinary measure of the Council. -/
  disciplinary : Bool
  percent : Nat
  months : Nat
  deriving Repr, DecidableEq

/-- A provision of the District's law on courts. -/
def courts (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)", article }

/-- A provision of the state law on the Council. -/
def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

/-- State law čl. 58 st. 1 tač. c (quoted above). Conditions encoded: a disciplinary measure; at most 50 percent; at most a year. Permitted: the
pay is reduced. -/
def measure : Norm Cut Bool :=
  { source := stateLaw "čl. 58 st. 1 tač. c"
    scope := fun c => c.disciplinary = true ∧ c.percent ≤ 50 ∧ c.months ≤ 12
    deontic := .permission fun _ reduced => reduced = true }

/-- Čl. 72 st. 3 (quoted above) without the reference of čl. 38. Compliant: the pay is not reduced. -/
def noCutAlone : Norm Cut Bool :=
  { source := courts "čl. 72 st. 3"
    scope := fun _ => True
    deontic := .duty fun _ reduced => reduced = false }

/-- Čl. 38 st. 1 (quoted above): the disciplinary liability of judges is laid down by the state law. -/
def discipline : Exception Cut :=
  { source := courts "čl. 38 st. 1", holds := fun c => c.disciplinary = true }

/-- Čl. 72 st. 3 read with čl. 38 st. 1. -/
def noCut : Norm Cut Bool := { noCutAlone with exceptions := [discipline] }

theorem no_collision (c : Cut) : ¬ Collide measure noCut c :=
  fun h => not_collide_of_defeated_right ⟨discipline, List.mem_singleton_self _, h.1.1.1⟩ h

theorem not_genuine : ¬ GenuineConflict measure noCut :=
  fun ⟨c, h⟩ => no_collision c h.1

/-- The ban is not emptied: a cut that is no disciplinary measure stays forbidden. -/
theorem general_cut_banned (percent months : Nat) : noCut.applies { disciplinary := false, percent, months } := by
  refine ⟨trivial, ?_⟩
  intro e he h
  have : e = discipline := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion h

/-- Control: without the reference, a cut of 30 percent for six months would be a genuine conflict. -/
theorem conflict_without_reference : GenuineConflict measure noCutAlone :=
  ⟨{ disciplinary := true, percent := 30, months := 6 },
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl, Bool.noConfusion⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3607
