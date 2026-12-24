import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1371: the sanction for an employee (namještenik) in Unsko-sanski kanton who leaves work without approval: also a cut in pay of up to 10 % (USK Zakon o državnoj službi čl. 56 st. 2 tač. b, 59 st. 1, 84 st. 1) vs only a warning or a public warning (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 2, 54)

Formalized in MH-1011.

USK Zakon o državnoj službi:
* čl. 55 st. 1: liability for breaches 'nastalih kao rezultat njegove krivice'. Čl. 56 st. 2: 'Lake povrede službene dužnosti su: … b)
  napuštanje posla u toku radnog vremena bez odobrenja ili iz neopravdanih razloga,'.
* čl. 59 st. 1: '… se mogu izreći sljedeće disciplinske mjere i disciplinske kazne, i to: a) za lake povrede službene dužnosti izriču se
  disciplinske mjere: 1) opomena, 2) javna pismena opomena, 3) novčana kazna do 10% od mjesečne plaće državnog službenika za period
  do tri mjeseca.'
* čl. 84 st. 1: 'Odredbe ovog Zakona o državnim službenicima koje se odnose na … prestanak radnog odnosa, disciplinsku odgovornost,
  krivični postupak, suspenziju, … primjenjuju se i na namještenike u organima državne službe, ako ovim Zakonom nije drugačije
  propisano.' Dio III (employees) has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez odobrenja, ili iz neopravdanih
  razloga;'.
* čl. 54 st. 1: 'mogu izreći sljedeće disciplinske mjere i disciplinske kazne i to: 1) za lahke povrede službene dužnosti izriču se
  disciplinske mjere: - opomena, - javna opomena; 2) za teške povrede službene dužnosti izriču se disciplinske kazne: - novčana kazna
  do 40% od osnovne plaće …'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* The conduct is the measure imposed, if any. USK čl. 59 leaves the choice to the head ('mogu izreći', čl. 57 st. 2): a permission. ZN čl.
  54 lists the measures for a light breach and keeps the fine for severe ones: a duty to impose nothing outside the list.
* 'javna pismena opomena' is read as a form of 'javna opomena', so it collides with nothing.
* The head can meet both by never fining a light breach; the defect is that one law allows what the other forbids.
* ZN čl. 52 lets another law add breaches; it says nothing of measures. ZN čl. 53 st. 3 (severe breaches are those of the Zakon o državnoj
  službi, which lists 'kršenje pravila radne discipline') is read as not reaching an act st. 2 itself lists as light.
* 'iz neopravdanih razloga' is an alternative to leaving without approval. The witness does not use it, so the theorem rests on no
  evaluation of reasons.
* Bodies: the administration bodies of the canton itself (USK čl. 1), in both norms. Cities, municipalities and the services of čl. 93 are
  left out: there the cantonal law applies only 'ako posebnim zakonom nije drugačije propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1371

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An act of leaving work. -/
structure Leaving where
  /-- An administration body or organisation of the canton (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- A 'namještenik' (USK čl. 2 st. 2, ZN čl. 3). -/
  employee : Bool
  /-- 'krivica' (USK čl. 55 st. 1) -/
  atFault : Bool
  /-- 'u toku radnog vremena' -/
  duringWorkingHours : Bool
  /-- 'odobrenje' -/
  approved : Bool
  /-- 'iz neopravdanih razloga', the alternative condition -/
  unjustifiedReasons : Bool
  deriving DecidableEq, Repr

/-- What the disciplinary body imposes. -/
inductive Measure where
  | none
  /-- 'opomena' -/
  | warning
  /-- 'javna opomena', 'javna pismena opomena' -/
  | publicWarning
  /-- 'novčana kazna': a percentage of the monthly pay for a number of months. -/
  | fine (percent months : Nat)
  deriving DecidableEq, Repr

/-- The breach both laws describe in the same words: leaving during working hours without approval, or for unjustified reasons. -/
def leftWork (l : Leaving) : Prop :=
  l.duringWorkingHours = true ∧ (l.approved = false ∨ l.unjustifiedReasons = true)

/-- USK čl. 59 st. 1 tač. a with čl. 56 st. 2 tač. b, through čl. 84 st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; fault; the breach of `leftWork`. Allows: a warning, a public warning, or a
fine of up to 10 % of the monthly pay for up to three months. -/
def cantonal : Norm Leaving Measure :=
  { source := uskSource "čl. 59 st. 1 tač. a"
    enacted := 20170816
    scope := fun l => l.cantonalBody = true ∧ l.employee = true ∧ l.atFault = true ∧ leftWork l
    deontic := .permission fun _ m =>
      match m with
      | .none => False
      | .warning => True
      | .publicWarning => True
      | .fine p k => p ≤ 10 ∧ k ≤ 3 }

/-- ZN čl. 54 st. 1 tač. 1 with čl. 1 and 53 st. 2 tač. 2 (quoted above).

Conditions encoded: a body of the canton; an employee; the breach of `leftWork`. Compliant: no measure other than a warning or a
public warning. -/
def federal : Norm Leaving Measure :=
  { source := znSource "čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun l => l.cantonalBody = true ∧ l.employee = true ∧ leftWork l
    deontic := .duty fun _ m => m = .none ∨ m = .warning ∨ m = .publicWarning }

/-- Every light breach of this kind under the cantonal law is a collision. -/
theorem collide (l : Leaving) (h : cantonal.scope l) : Collide cantonal federal l := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.2⟩, .fine 10 1,
    ⟨by decide, by decide⟩, ?_⟩
  intro hf
  rcases hf with h | h | h <;> exact Measure.noConfusion h

/-- Witness: an administrative employee of a cantonal ministry leaves for two hours of working time without approval. -/
def witness : Leaving :=
  { cantonalBody := true, employee := true, atFault := true, duringWorkingHours := true, approved := false,
    unjustifiedReasons := false }

/-- In the witness the cantonal law lets the head fine the employee 10 % of a month's pay; ZN allows a warning or a public warning
only. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the defect is the fine alone. A cantonal rule that allowed only the two warnings would collide with nothing. -/
theorem no_collision_warnings_only (l : Leaving) :
    ¬ Collide { cantonal with deontic := .permission fun _ m => m = .warning ∨ m = .publicWarning } federal l := by
  intro ⟨_, _, m, hm, hn⟩
  exact hn (Or.inr hm)

end BihLaw.Findings.Bih1371
