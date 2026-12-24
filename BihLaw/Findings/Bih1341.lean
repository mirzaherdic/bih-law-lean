import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1341: which law governs the employees (namještenici) of Zapadnohercegovački kanton: ŽZH čl. 62 vs FBiH Zakon o namještenicima čl. 1

Formalized in MH-1016. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH
Zakon o namještenicima u organima državne službe.

ŽZH:
* čl. 62: 'Danom stupanja na snagu Zakona o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (… 16/08), na
  teritoriju Županije se prestaje primjenjivati Zakon o namještenicima u organima državne službe u Federaciji (… 49/05).' In force
  18. 11. 2008.
* čl. 1: the bodies are those of the administration of the canton, 'grada i općina'.

ZN:
* čl. 1: 'Ovim Zakonom uređuje se radno-pravni status namještenika u organima državne uprave Federacije Bosne i Hercegovine …,
  kantona, grada i općina'.
* čl. 15 st. 1: 'O pravima, dužnostima i odgovornostima namještenika iz radnog odnosa na osnovu ovog, drugih zakona i
  podzakonskih propisa odlučuje rukovodilac organa državne službe'.
* čl. 2: general labour law applies 'osim u pitanjima koja su regulirana ovim Zakonom'.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one decision on an employee's rights, duties or liability; the conduct is whether the head applies ZN to it.
* Čl. 1 states ZN's field; read with čl. 15 st. 1 it binds the head to decide by ZN on the questions ZN regulates.
* Čl. 62 names 49/05; 103/21 amended that law and made no new one, so it is read as covering the law as amended.
* ZN čl. 79 (cantons repeal their laws on employees within three months of 2005) confirms čl. 1 and is not modelled.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1341

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A decision of the head of a body on the employment of a member of staff. -/
structure Decision where
  /-- A body of the administration of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- It concerns the status of a 'namještenik' (ŽZH čl. 3, ZN čl. 3). -/
  onEmployee : Bool
  /-- The question is one ZN regulates (ZN čl. 2). -/
  regulatedByZn : Bool
  /-- The day of the decision, `YYYYMMDD`. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Whether the head applies ZN to the decision. -/
structure Handling where
  appliesZn : Bool
  deriving DecidableEq, Repr

/-- ŽZH čl. 62 (quoted above).

Conditions encoded: a body on the canton's territory; from the entry into force of 16/08 (18. 11. 2008); the matter is one ZN would
govern (an employee, a question it regulates). Compliant: ZN is not applied. -/
def cantonal : Norm Decision Handling :=
  { source := zzhSource "čl. 62"
    enacted := 20081118
    scope := fun d => d.inCanton = true ∧ d.onEmployee = true ∧ d.regulatedByZn = true ∧ 20081118 ≤ d.day
    deontic := .duty fun _ h => h.appliesZn = false }

/-- ZN čl. 1 with čl. 2 and 15 st. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; a question ZN regulates; ZN in force (16. 8. 2005).
Compliant: ZN is applied. -/
def federal : Norm Decision Handling :=
  { source := znSource "čl. 1"
    enacted := 20050816
    scope := fun d => d.inCanton = true ∧ d.onEmployee = true ∧ d.regulatedByZn = true ∧ 20050816 ≤ d.day
    deontic := .duty fun _ h => h.appliesZn = true }

/-- Every decision both laws reach since 18. 11. 2008 is a collision. -/
theorem collide (d : Decision) (h : cantonal.scope d) : Collide cantonal federal d := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl
    ⟨h.1, h.2.1, h.2.2.1, Nat.le_trans (by decide) h.2.2.2⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact Bool.noConfusion (h₁.symm.trans h₂)

/-- Witness: on 1. 9. 2024 the head of a cantonal body decides on an employee's rights, a question ZN regulates. -/
def witness : Decision := { inCanton := true, onEmployee := true, regulatedByZn := true, day := 20240901 }

/-- In the witness čl. 62 tells the head to leave ZN aside and ZN čl. 1 with čl. 15 st. 1 to decide by it. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, by decide⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: before 18. 11. 2008 only ZN speaks. -/
theorem no_collision_before (d : Decision) (h : d.day < 20081118) : ¬ Collide cantonal federal d :=
  fun hc => Nat.not_le_of_lt h hc.1.1.2.2.2

end BihLaw.Findings.Bih1341
