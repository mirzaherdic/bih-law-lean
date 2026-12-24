import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1372: the sanction for an employee (namještenik) in Županija Posavska who leaves work without approval: also a cut in pay of up to 10 % (Posavina čl. 50 st. 2 tač. a, 51, 72) vs only a warning or a public warning (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 2, 54)

Formalized in MH-1012. "Posavina" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

Posavina:
* čl. 50 st. 1: liability for breaches 'nastalih kao rezultat njegove krivice'.
* čl. 50 st. 2 tač. a: 'Lake povrede službene dužnosti su: … 2) napuštanje posla tijekom radnog vremena bez odobrenja ili iz neopravdanih
  razloga;'.
* čl. 51: '… se mogu izreći sljedeće stegovne mjere i stegovne kazne, i to: a) za lake povrede službene dužnosti izriču se stegovne mjere: 1)
  usmena opomena, 2) javna pismena opomena, 3) novčana kazna do 10% od mjesečne plaće državnog službenika za period do tri mjeseca'.
  (The article cites 'članka 51.' for the breaches; čl. 50 is meant.)
* čl. 72: the provisions on civil servants on 'prestanak radnog odnosa, stegovnu odgovornost, …, primjenjuju se i na namještenike u tijelima
  državne službe, ako ovim Zakonom nije drugačije propisano.' The part on employees (čl. 59–72) has no other rule on the matter.

ZN:
* čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez odobrenja, ili iz neopravdanih
  razloga;'.
* čl. 54 st. 1: 'mogu izreći sljedeće disciplinske mjere i disciplinske kazne i to: 1) za lahke povrede službene dužnosti izriču se
  disciplinske mjere: - opomena, - javna opomena; 2) za teške povrede službene dužnosti izriču se disciplinske kazne: - novčana kazna do 40%
  od osnovne plaće …'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The conduct is the measure imposed, if any. Posavina čl. 51 leaves the choice to the head ('mogu izreći', čl. 52 st. 2): a permission. ZN čl. 54
  lists the measures for a light breach and keeps the fine for severe ones: a duty to impose nothing outside the list.
* 'Usmena opomena' and 'javna pismena opomena' are read as forms of 'opomena' and 'javna opomena', so they collide with nothing.
* The head can meet both by never fining a light breach; the defect is that one law allows what the other forbids.
* ZN čl. 52 lets another law add breaches; it says nothing of measures. ZN čl. 53 st. 3 (severe breaches are those of the Zakon o državnoj
  službi, which lists 'kršenje pravila radne discipline') is read as not reaching an act st. 2 itself lists as light. Likewise Posavina čl. 50
  st. 2 tač. b 12) (repeated light breaches are a severe one) is outside the pair: it concerns a single act.
* 'Iz neopravdanih razloga' is an alternative to leaving without approval. The witness does not use it, so the theorem rests on no
  evaluation of reasons.
* Bodies: the cantonal and municipal administration bodies (Posavina čl. 1 st. 2, ZN čl. 1), in both norms. The services of Posavina čl. 81
  (the Assembly's staff, attorneys, courts, prosecutors) are left out: there the law applies only 'ako posebnim zakonom nije drugačije
  propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in these
  bodies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1372

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An act of leaving work. -/
structure Leaving where
  /-- A cantonal or municipal administration body (Posavina čl. 1 st. 2, ZN čl. 1). -/
  administrationBody : Bool
  /-- A 'namještenik' (Posavina čl. 1 st. 4, ZN čl. 3). -/
  employee : Bool
  /-- 'krivica' (Posavina čl. 50 st. 1) -/
  atFault : Bool
  /-- 'tijekom radnog vremena' -/
  duringWorkingHours : Bool
  /-- 'odobrenje' -/
  approved : Bool
  /-- 'iz neopravdanih razloga', the alternative condition -/
  unjustifiedReasons : Bool
  deriving DecidableEq, Repr

/-- What the disciplinary body imposes. -/
inductive Measure where
  | none
  /-- 'opomena', 'usmena opomena' -/
  | warning
  /-- 'javna opomena', 'javna pismena opomena' -/
  | publicWarning
  /-- 'novčana kazna': a percentage of the monthly pay for a number of months. -/
  | fine (percent months : Nat)
  deriving DecidableEq, Repr

/-- The breach both laws describe in the same words: leaving during working hours without approval, or for unjustified reasons. -/
def leftWork (l : Leaving) : Prop :=
  l.duringWorkingHours = true ∧ (l.approved = false ∨ l.unjustifiedReasons = true)

/-- Posavina čl. 51 tač. a with čl. 50 st. 2 tač. a 2), through čl. 72 (quoted above).

Conditions encoded: a cantonal or municipal body; an employee; fault; the breach of `leftWork`. Allows: a warning, a public warning, or a
fine of up to 10 % of the monthly pay for up to three months. -/
def cantonal : Norm Leaving Measure :=
  { source := zpSource "čl. 51, čl. 72"
    enacted := 20131128
    scope := fun l => l.administrationBody = true ∧ l.employee = true ∧ l.atFault = true ∧ leftWork l
    deontic := .permission fun _ m =>
      match m with
      | .none => False
      | .warning => True
      | .publicWarning => True
      | .fine p k => p ≤ 10 ∧ k ≤ 3 }

/-- ZN čl. 54 st. 1 tač. 1 with čl. 1 and 53 st. 2 tač. 2 (quoted above).

Conditions encoded: a cantonal or municipal body; an employee; the breach of `leftWork`. Compliant: no measure other than a warning or a
public warning. -/
def federal : Norm Leaving Measure :=
  { source := znSource "čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun l => l.administrationBody = true ∧ l.employee = true ∧ leftWork l
    deontic := .duty fun _ m => m = .none ∨ m = .warning ∨ m = .publicWarning }

/-- Every light breach of this kind under the cantonal law is a collision. -/
theorem collide (l : Leaving) (h : cantonal.scope l) : Collide cantonal federal l := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.2⟩, .fine 10 1,
    ⟨by decide, by decide⟩, ?_⟩
  intro hf
  rcases hf with h | h | h <;> exact Measure.noConfusion h

/-- Witness: an administrative employee of a cantonal ministry leaves for two hours of working time without approval. -/
def witness : Leaving :=
  { administrationBody := true, employee := true, atFault := true, duringWorkingHours := true, approved := false,
    unjustifiedReasons := false }

/-- In the witness the cantonal law lets the head fine the employee 10 % of a month's pay; ZN allows a warning or a public warning only. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the defect is the fine alone. A cantonal rule that allowed only the two warnings would collide with nothing. -/
theorem no_collision_warnings_only (l : Leaving) :
    ¬ Collide { cantonal with deontic := .permission fun _ m => m = .warning ∨ m = .publicWarning } federal l := by
  intro ⟨_, _, m, hm, hn⟩
  exact hn (Or.inr hm)

end BihLaw.Findings.Bih1372
