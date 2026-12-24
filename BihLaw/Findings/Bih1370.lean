import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1370: the sanction for an employee (namještenik) in Tuzlanski kanton who leaves work without approval: also a cut in pay of up to 10 % (TK čl. 59 st. 3 tač. б, 60 st. 1, 85 st. 1) vs only a warning or a public warning (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 2, 54)

Formalized in MH-1009.

TK Zakon o državnoj službi:
* čl. 59 st. 1: liability for breaches 'настале као резултат његове кривице'. St. 3: 'Лаке повреде службене дужности су: … б) напуштање
  посла у току радног времена, без одобрења надређеног службеника односно руководиоца органа државне службе или из неоправданих
  разлога;'.
* čl. 60 st. 1 tač. а: 'За лаке повреде службене дужности могу се изрећи: 1) опомена; 2) писмена опомена; 3) умањење основне плате
  државног службеника до 10% за период до три мјесеца.'
* čl. 85 st. 1: the provisions on civil servants that concern, among others, 'дисциплинску одговорност, дисциплински поступак и
  суспензију' 'на одговарајући начин се примјењују и на намјештенике у органима државне службе, ако овим законом за намјештенике
  није другачије прописано'. Chapter IX (employees) has no other rule on the matter.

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
* The conduct is the measure imposed, if any. TK čl. 60 leaves the choice to the head ('могу се изрећи'): a permission. ZN čl. 54 lists the
  measures for a light breach and keeps the fine for severe ones: a duty to impose nothing outside the list.
* A written warning is read as a form of 'opomena', so it collides with nothing.
* The head can meet both by never cutting pay for a light breach; the defect is that one law allows what the other forbids.
* ZN čl. 52 lets another law add breaches; it says nothing of measures.
* 'из неоправданих разлога' / 'iz neopravdanih razloga' is an alternative to leaving without approval. The witness does not use it, so
  the theorem rests on no evaluation of reasons.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1370

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An act of leaving work. -/
structure Leaving where
  /-- A body of the canton, its cities or municipalities (TK čl. 2 st. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (TK čl. 2 st. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'кривица' (TK čl. 59 st. 1) -/
  atFault : Bool
  /-- 'u toku radnog vremena' -/
  duringWorkingHours : Bool
  /-- 'odobrenje' of the superior or the head -/
  approved : Bool
  /-- 'iz neopravdanih razloga', the alternative condition -/
  unjustifiedReasons : Bool
  deriving DecidableEq, Repr

/-- What the disciplinary body imposes. -/
inductive Measure where
  | none
  /-- 'opomena', 'писмена опомена' -/
  | warning
  /-- 'javna opomena' -/
  | publicWarning
  /-- A cut of the basic pay by a percentage for a number of months. -/
  | payCut (percent months : Nat)
  deriving DecidableEq, Repr

/-- The breach both laws describe in the same words: leaving during working hours without approval, or for unjustified reasons. -/
def leftWork (l : Leaving) : Prop :=
  l.duringWorkingHours = true ∧ (l.approved = false ∨ l.unjustifiedReasons = true)

/-- TK čl. 60 st. 1 tač. а with čl. 59 st. 3 tač. б, through čl. 85 st. 1 (quoted above).

Conditions encoded: a body in the canton; an employee; fault; the breach of `leftWork`. Allows: a warning, or a pay cut of up to 10 %
for up to three months. -/
def cantonal : Norm Leaving Measure :=
  { source := tkSource "čl. 60 st. 1 tač. а"
    enacted := 20170518
    scope := fun l => l.inCanton = true ∧ l.employee = true ∧ l.atFault = true ∧ leftWork l
    deontic := .permission fun _ m =>
      match m with
      | .warning => True
      | .payCut p k => p ≤ 10 ∧ k ≤ 3
      | _ => False }

/-- ZN čl. 54 st. 1 tač. 1 with čl. 1 and 53 st. 2 tač. 2 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; the breach of `leftWork`. Compliant: no measure other than a warning
or a public warning. -/
def federal : Norm Leaving Measure :=
  { source := znSource "čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun l => l.inCanton = true ∧ l.employee = true ∧ leftWork l
    deontic := .duty fun _ m => m = .none ∨ m = .warning ∨ m = .publicWarning }

/-- Every light breach of this kind under the cantonal law is a collision. -/
theorem collide (l : Leaving) (h : cantonal.scope l) : Collide cantonal federal l := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.2⟩, .payCut 10 1,
    ⟨by decide, by decide⟩, ?_⟩
  intro hf
  rcases hf with h | h | h <;> exact Measure.noConfusion h

/-- Witness: an administrative employee of a cantonal body leaves for two hours of working time without approval. -/
def witness : Leaving :=
  { inCanton := true, employee := true, atFault := true, duringWorkingHours := true, approved := false, unjustifiedReasons := false }

/-- In the witness the cantonal law lets the head cut the pay by 10 % for a month; ZN allows a warning or a public warning only. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the defect is the pay cut alone. A cantonal rule that allowed only warnings would collide with nothing. -/
theorem no_collision_warnings_only (l : Leaving) :
    ¬ Collide { cantonal with deontic := .permission fun _ m => m = .warning } federal l := by
  intro ⟨_, _, m, hm, hn⟩
  exact hn (Or.inr (Or.inl hm))

end BihLaw.Findings.Bih1370
