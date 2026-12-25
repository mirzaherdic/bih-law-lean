import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1374: the sanction for an employee (namještenik) in Zapadnohercegovački kanton who leaves work without approval: also a cut in pay of up to 15 % (ŽZH Zakon o državnim službenicima čl. 61 st. 3 tač. b, 63 st. 1, Zakon o namještenicima čl. 51 st. 1) vs only a warning or a public warning (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 2, 54)

Formalized in MH-1017. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH Zakon o
namještenicima u organima državne službe, "ZDS" the canton's Zakon o državnim službenicima.

The canton:
* ŽZH čl. 51 st. 1: 'Odredbe Zakona o državnim službenicima … koje se odnose na stegovnu odgovornost državnih službenika, primjenjuju
  se i na namještenike u tijelima državne službe u Županiji Zapadnohercegovačkoj.' The law has no other rule on discipline.
* ZDS čl. 61 st. 1: liability for breaches 'nastale kao rezultat njegove krivice'. St. 3: 'Lake povrede službene dužnosti su: … b)
  napuštanje radnog mjesta tijekom radnog vremena bez odobrenja nadređenog službenika;'.
* ZDS čl. 63 st. 1: '… se mogu izreći slijedeće stegovne mjere i stegovne kazne, i to: a) za lake povrede službene dužnosti izriču se
  stegovne mjere: 1. pismena opomena, 2. novčana kazna na vrijeme od jednog do tri mjeseca u visini do 15 % plaće državnog službenika
  isplaćene u mjesecu u kojem je kazna izrečena.'

ZN:
* čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez odobrenja, ili iz neopravdanih
  razloga;'.
* čl. 54 st. 1: 'mogu izreći sljedeće disciplinske mjere i disciplinske kazne i to: 1) za lahke povrede službene dužnosti izriču se
  disciplinske mjere: - opomena, - javna opomena; 2) za teške povrede službene dužnosti izriču se disciplinske kazne: - novčana kazna
  do 40% od osnovne plaće …'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause by which
ZN gives way.

Modelling choices.
* The conduct is the measure imposed, if any. ZDS čl. 63 leaves the choice to the head ('mogu izreći', čl. 62 st. 2): a permission. ZN
  čl. 54 lists the measures for a light breach and keeps the fine for severe ones: a duty to impose nothing outside the list.
* 'pismena opomena' is read as a form of 'opomena', so it collides with nothing.
* The head can meet both by never fining a light breach; the defect is that one law allows what the other forbids.
* ZN čl. 52 lets another law add breaches; it says nothing of measures. ZN čl. 53 st. 3 (severe breaches are those of the Zakon o državnoj
  službi, which lists 'kršenje pravila radne discipline') is read as not reaching an act st. 2 itself lists as light.
* ZN's 'iz neopravdanih razloga' is an alternative the cantonal item does not have; it is kept in ZN's scope only.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`). ŽZH čl. 56 yields to special laws only for other bodies than those of čl. 1, which are left out.
-/

namespace BihLaw.Findings.Bih1374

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

/-- An act of leaving work. -/
structure Leaving where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (ŽZH čl. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'krivica' (ZDS čl. 61 st. 1) -/
  atFault : Bool
  /-- 'tijekom radnog vremena', 'u toku radnog vremena' -/
  duringWorkingHours : Bool
  /-- 'odobrenje' (of the superior) -/
  approved : Bool
  /-- ZN: 'iz neopravdanih razloga' -/
  unjustifiedReasons : Bool
  /-- The disciplinary proceedings began before the amending law 14/13 entered into force (ŽZH čl. 63). -/
  begunBefore14_13 : Bool
  deriving DecidableEq, Repr

/-- What the disciplinary body imposes. -/
inductive Measure where
  | none
  /-- 'opomena', 'pismena opomena' -/
  | warning
  /-- 'javna opomena' -/
  | publicWarning
  /-- 'novčana kazna': a percentage of the monthly pay for a number of months. -/
  | fine (percent months : Nat)
  deriving DecidableEq, Repr

/-- ŽZH čl. 63: disciplinary proceedings begun and not finished before the amending law 14/13 entered into force 'okončat će se po
dosadašnjim propisima' (added in the cross-check, MH-1337). -/
def begunEarlier : Exception Leaving :=
  { source := zzhSource "čl. 63", holds := fun x => x.begunBefore14_13 = true }

/-- ZDS čl. 63 st. 1 tač. a with čl. 61 st. 3 tač. b, through ŽZH čl. 51 st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee; fault; leaving during working hours without approval. Allows: a written warning,
or a fine of up to 15 % of the pay for one to three months. -/
def cantonal : Norm Leaving Measure :=
  { source := zdsSource "čl. 63 st. 1 tač. a"
    enacted := 20130801 -- 14/13, which wrote ŽZH čl. 51 (MH-1337)
    scope := fun l => l.inCanton = true ∧ l.employee = true ∧ l.atFault = true ∧ l.duringWorkingHours = true ∧ l.approved = false
    exceptions := [begunEarlier]
    deontic := .permission fun _ m =>
      match m with
      | .none => False
      | .warning => True
      | .publicWarning => False
      | .fine p k => p ≤ 15 ∧ 1 ≤ k ∧ k ≤ 3 }

/-- ZN čl. 54 st. 1 tač. 1 with čl. 1 and 53 st. 2 tač. 2 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; leaving during working hours without approval or for unjustified
reasons. Compliant: no measure other than a warning or a public warning. -/
def federal : Norm Leaving Measure :=
  { source := znSource "čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun l => l.inCanton = true ∧ l.employee = true ∧ l.duringWorkingHours = true ∧
      (l.approved = false ∨ l.unjustifiedReasons = true)
    deontic := .duty fun _ m => m = .none ∨ m = .warning ∨ m = .publicWarning }

theorem cantonal_applies (l : Leaving) (h : cantonal.scope l) (hn : l.begunBefore14_13 = false) : cantonal.applies l := by
  refine ⟨h, fun e he hs => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (hn.symm.trans hs)
  | tail _ h => cases h

/-- Every light breach of this kind under the cantonal law is a collision. -/
theorem collide (l : Leaving) (h : cantonal.scope l) (hn : l.begunBefore14_13 = false) :
    Collide cantonal federal l := by
  refine ⟨cantonal_applies l h hn,
    Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.2.1, Or.inl h.2.2.2.2⟩, .fine 15 1,
    ⟨by decide, by decide, by decide⟩, ?_⟩
  intro hf
  rcases hf with h | h | h <;> exact Measure.noConfusion h

/-- Witness: an administrative employee of a cantonal ministry leaves for two hours of working time without approval. -/
def witness : Leaving :=
  { inCanton := true, employee := true, atFault := true, duringWorkingHours := true, approved := false,
    unjustifiedReasons := false, begunBefore14_13 := false }

/-- In the witness the cantonal law lets the head fine the employee 15 % of a month's pay; ZN allows a warning or a public warning
only. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl, rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the defect is the fine alone. A cantonal rule that allowed only the written warning would collide with nothing. -/
theorem no_collision_warning_only (l : Leaving) :
    ¬ Collide { cantonal with deontic := .permission fun _ m => m = .warning } federal l := by
  intro ⟨_, _, m, hm, hn⟩
  exact hn (Or.inr (Or.inl hm))

end BihLaw.Findings.Bih1374
