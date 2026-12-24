import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1165: a namještenik of the SBK Ministry of Internal Affairs leaves the workplace without permission: a severe breach (SBK Zakon o unutarnjim poslovima čl. 69 tač. 2) vs a light one (FBiH Zakon o namještenicima čl. 53 st. 2 tač. 2, čl. 54 st. 1 tač. 1)

Formalized in MH-938; counterpart of BIH-1161 (HNK).

SBK Zakon o unutarnjim poslovima čl. 69: 'Pored težih povreda radne dužnosti utvrđenih zakonom, kao teža povreda radne dužnosti
smatra se i: … 2. samovoljno napuštanje radnog mjesta ili mjesta osiguranja određenih osoba ili objekata'. The article names no
group of staff. It stands in the chapter on the staff of the Ministry ('djelatnici', čl. 1, 55), and where the chapter means only
police and officials with their powers it says so ('ovlaštene službene osobe', čl. 58, 61, 70 st. 3).

FBiH Zakon o namještenicima (ZN), which governs the employees of cantonal bodies (čl. 1; on U-27/09 see the note in BIH-1164):
* čl. 52: 'Namještenik disciplinski odgovara za povrede službene dužnosti utvrđene ovim ili drugim zakonom …'.
* čl. 53 st. 1: 'Povrede službene dužnosti mogu biti lahke i teške.' St. 2: 'Lahke povrede službene dužnosti su: … 2) napuštanje
  posla u toku radnog vremena bez odobrenja, ili iz neopravdanih razloga;'.
* čl. 53 st. 3: severe breaches are those the Zakon o državnoj službi sets for civil servants; leaving that is also such a breach
  is severe here too (an exception; added by the cross-check, MH-1236).
* čl. 54 st. 1: tač. 1 for light breaches 'opomena', 'javna opomena'; tač. 2 for severe ones a fine, suspension of the right to a
  pay rise, or the end of employment.

Modelling choices.
* Conduct: the class the disciplinary body gives the act. 'teža povreda radne dužnosti' and 'teška povreda službene dužnosti' are
  read as one class: the SBK law sets no sanction of its own for čl. 69, so its class has an effect only through the general law's
  sanctions for severe breaches.
* 'samovoljno' is read as 'on one's own decision, without permission'. A reading that asks for more (abandoning the post) would
  leave the short absence of the witness outside čl. 69.
* ZN čl. 52 lets another law lay down breaches; it does not say that such a law may give another class to an act čl. 53 st. 2 itself
  lists as light. It is therefore not a `yields` clause. `settled_if_deferring` shows what the opposite reading would give.
* Police officers are outside: the canton's Zakon o policijskim službenicima has its own breaches.
* Priority: two legal orders. SBK čl. 55 ('ako zakonom nije drugačije propisano') limits what applies through čl. 55; ZN applies by
  its own čl. 1.
-/

namespace BihLaw.Findings.Bih1165

open BihLaw

/-- An act of a member of staff who is not a police officer. -/
structure Act where
  /-- The person is employed in the SBK Ministry of Internal Affairs, a cantonal body (ZN čl. 1). -/
  inMinistry : Bool
  /-- The person is a 'namještenik' (ZN čl. 3), not a civil servant. -/
  employee : Bool
  /-- The person left the workplace. -/
  leftWorkplace : Bool
  /-- 'u toku radnog vremena' -/
  duringWorkingHours : Bool
  /-- On the person's own decision, not under an order or force. -/
  ownDecision : Bool
  /-- 'odobrenje': the leaving was permitted. -/
  permitted : Bool
  /-- 'iz neopravdanih razloga' -/
  unjustifiedReasons : Bool
  /-- The act is also a breach the Zakon o državnoj službi (čl. 55) sets for civil servants (ZN čl. 53 st. 3). -/
  civilServiceBreach : Bool
  deriving DecidableEq, Repr

/-- The class of a breach (ZN čl. 53 st. 1). -/
inductive Class where
  | light
  | severe
  deriving DecidableEq, Repr

/-- SBK čl. 69 tač. 2 (quoted above).

Conditions encoded: staff of the Ministry; leaving the workplace; 'samovoljno', on one's own decision and without permission.
Compliant: the act is treated as a severe breach. -/
def cantonal : Norm Act Class :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
        article := "čl. 69 st. 1 tač. 2" }
    enacted := 19970314
    scope := fun a => a.inMinistry = true ∧ a.leftWorkplace = true ∧ a.ownDecision = true ∧ a.permitted = false
    deontic := .duty fun _ c => c = .severe }

/-- ZN čl. 53 st. 2 tač. 2 with čl. 54 st. 1 tač. 1 (quoted above).

Conditions encoded: a namještenik of a cantonal body (here the Ministry); leaving work during working hours; without permission
or for unjustified reasons. Compliant: the act is treated as a light breach. -/
def federal : Norm Act Class :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 53 st. 2 tač. 2, čl. 54 st. 1 tač. 1" }
    enacted := 20050816
    scope := fun a => a.inMinistry = true ∧ a.employee = true ∧ a.leftWorkplace = true ∧ a.duringWorkingHours = true ∧
      (a.permitted = false ∨ a.unjustifiedReasons = true)
    exceptions :=
      [{ source :=
           { jurisdiction := .fbih, rank := .law,
             act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
             gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 53 st. 3" }
         holds := fun a => a.civilServiceBreach = true }]
    deontic := .duty fun _ c => c = .light }

/-- Witness: an administrative employee of the Ministry leaves the workplace for two hours of working time on a private errand,
without asking. -/
def witness : Act :=
  { inMinistry := true, employee := true, leftWorkplace := true, duringWorkingHours := true, ownDecision := true,
    permitted := false, unjustifiedReasons := true, civilServiceBreach := false }

theorem collide : Collide cantonal federal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩,
      fun _ he => by cases he with
        | head => exact fun h => Bool.noConfusion h
        | tail _ h => cases h⟩,
    fun _ ⟨h, h'⟩ => Class.noConfusion (h.symm.trans h')⟩

/-- The employee left on their own decision and without permission: a severe breach by čl. 69 tač. 2, a light one by čl. 53 st. 2
tač. 2 ZN. One act has one class, and the class decides between a warning and dismissal. Two legal orders, no clause giving way:
genuine. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal norm on the reading not followed here: ZN čl. 52 ('ovim ili drugim zakonom') as giving way to any class another
law sets. -/
def federalDeferring : Norm Act Class :=
  { federal with yields := fun src => src.rank = .law }

/-- On that reading the cantonal class prevails and there is no defect. The finding rests on rejecting it. -/
theorem settled_if_deferring : Settled cantonal federalDeferring := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- Control: leaving with permission is outside čl. 69 tač. 2. -/
theorem no_collision_permitted (a : Act) (h : a.permitted = true) : ¬ Collide cantonal federal a :=
  fun ⟨hc, _, _⟩ => Bool.noConfusion (h.symm.trans hc.1.2.2.2)

end BihLaw.Findings.Bih1165
