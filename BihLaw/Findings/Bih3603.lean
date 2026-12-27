import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3603 (rejected): small claims in the Basic Court of Brčko District: decided by a court associate (Zakon o sudovima čl. 50 st. 2) vs tried by a single judge (Zakon o parničnom postupku čl. 13 st. 1)

Rejected in MH-2439.

* Zakon o sudovima čl. 50 st. 2 (text of 19/07): 'Stručni saradnik postupa i odlučuje u prvom stepenu u određenim vanparničnim i izvršnim
  stvarima i sporovima male vrijednosti koje mu dodijeli predsjednik suda.' Čl. 10 st. 1: 'u određenim slučajevima predviđenim zakonom mogu
  suditi i stručni saradnici'.
* Zakon o parničnom postupku (28/18, 6/21) čl. 13 st. 1: 'U prvostepenom postupku … sudi sudija pojedinac.' Čl. 421: the general rules apply
  to small claims where the chapter on them has none; it has none on who tries them.
* Zakon o parničnom postupku čl. 1: 'Ovim zakonom propisuju se pravila postupka na osnovu kojih Osnovni sud … i Apelacioni sud … raspravljaju i
  odlučuju u građanskopravnim sporovima, ako posebnim zakonom nije drugačije propisano.'

The later law gives way in its own words. Who sits in a civil case is one of its rules of procedure (čl. 13 stands in the chapter on its
principles), and on who decides an assigned small claim the law on courts provides otherwise. Čl. 1 is written as an exception of čl. 13.
That the law on courts is a 'poseban zakon' on this point is an inference: it is a general law on the courts, but čl. 50 st. 2 speaks of these
cases only. If it were not, the pair would be genuine, an earlier special rule against a later general one (`conflict_if_not_special_law`).
Čl. 462 repeals only the earlier law on civil procedure, not čl. 50 st. 2.
-/

namespace BihLaw.Findings.Bih3603

/-- A civil case before the Basic Court at first instance. -/
structure Case where
  /-- A small claim (Zakon o parničnom postupku čl. 422, 423). -/
  small : Bool
  /-- The president of the court has assigned it to an associate. -/
  assigned : Bool
  deriving Repr, DecidableEq

inductive Decider where
  | associate
  | judge
  deriving Repr, DecidableEq

/-- A provision of the District's law on courts. -/
def courts (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)", article }

def civilProcedure (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21", article }

/-- Čl. 50 st. 2 (quoted above), in force since 17 July 2007. Conditions encoded: a small claim; assigned by the president. (Its
non-contentious and enforcement cases are no civil disputes.) Compliant: the associate decides. -/
def associateDecides : Norm Case Decider :=
  { source := courts "čl. 50 st. 2"
    enacted := 20070717
    scope := fun c => c.small = true ∧ c.assigned = true
    deontic := .duty fun _ d => d = .associate }

/-- Čl. 13 st. 1 (quoted above) for every case at first instance, without the clause of čl. 1. Of the date only the year is known
(28/18); its first day is the earliest possible. Compliant: a single judge tries it. -/
def singleJudgeAlone : Norm Case Decider :=
  { source := civilProcedure "čl. 13 st. 1"
    enacted := 20180101
    scope := fun _ => True
    deontic := .duty fun _ d => d = .judge }

/-- Čl. 1 (quoted above): a special law, here čl. 50 st. 2 of the law on courts, provides otherwise. -/
def specialLaw : Exception Case :=
  { source := civilProcedure "čl. 1", holds := associateDecides.scope }

/-- Čl. 13 st. 1 with the clause of čl. 1. -/
def singleJudge : Norm Case Decider :=
  { singleJudgeAlone with exceptions := [specialLaw] }

/-- Nothing collides: where the associate decides, čl. 13 has given way. -/
theorem no_collision (c : Case) : ¬ Collide associateDecides singleJudge c :=
  fun h => not_collide_of_defeated_right ⟨specialLaw, List.mem_singleton_self _, h.1.1⟩ h

theorem not_genuine : ¬ GenuineConflict associateDecides singleJudge :=
  fun ⟨c, h⟩ => no_collision c h.1

/-- Čl. 13 still governs a small claim that is not assigned. -/
theorem judge_if_not_assigned : singleJudge.applies { small := true, assigned := false } := by
  refine ⟨trivial, ?_⟩
  intro e he h
  have : e = specialLaw := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion h.2

/-- Control: if the law on courts were no special law in the sense of čl. 1, the conflict would be genuine. -/
theorem conflict_if_not_special_law : GenuineConflict associateDecides singleJudgeAlone :=
  ⟨{ small := true, assigned := true },
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Decider.noConfusion (h1.symm.trans h2)⟩,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun _ _ => trivial, { small := false, assigned := false }, trivial, fun h => Bool.noConfusion h.1⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3603
