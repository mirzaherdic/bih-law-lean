import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0886, cross-check (MH-1160)

Second formalization, written without reading `BihLaw.Findings.Bih0886` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/`.

**The texts.**

* HBŽ Zakon o zdravstvenoj zaštiti čl. 91 st. 1: "Zdravstveni djelatnici više i srednje stručne spreme mogu obavljati
  privatnu praksu sukladno svom stručnom zvanju, a prema naputku i stručnom nadzoru ovlaštenog doktora medicine ili doktora
  stomatologije, na način i pod uvjetima reguliranim zasebnim ugovorom."; st. 2 they must meet the conditions of čl. 90 st. 1.
  Čl. 129 alineja 2 fines a private health worker who "obavlja privatnu praksu bez nadzora doktora medicine i doktora
  stomatologije (članak 91. stavak 1.)".
* FBiH Zakon o zdravstvenoj zaštiti čl. 164: st. 1 health workers with a faculty of health studies or "više ili srednje
  stručne spreme mogu obavljati privatnu praksu", among them "medicinska sestra - tehničar svih profila"; st. 2 conditions
  (education, professional exam, čl. 162 st. 1 tač. 2–9); st. 3 "Medicinske sestre - tehničari opšteg smjera iz stava 1. ovog
  člana poslove zdravstvene njege bolesnika obavljaju samostalno."; st. 4 "Medicinske sestre - tehničari i zubni tehničari iz
  stava 1. ovog člana poslove privatne prakse obavljaju prema uputama i stručnom nadzoru doktora medicine ili doktora
  stomatologije, na način i pod uslovima utvrđenim posebnim ugovorom."

**Readings.**

* *St. 3 is about private practice*: it speaks of the nurses "iz stava 1.", those who may have a private practice.
* *St. 3 is special to st. 4.* St. 4 covers every nurse-technician of st. 1 and every task; st. 3 takes one profile (general)
  and one kind of task (nursing of patients). If st. 4 governed that nursing too, st. 3 would say nothing.
  `st3_settled_over_st4` proves the federal rules ordered by *lex specialis*. For other tasks and profiles st. 4 agrees with
  the cantonal law (`no_conflict_st4`).
* *"Samostalno"* means without a doctor's instructions and supervision, the opposite of st. 4's "prema uputama i stručnom
  nadzoru". It allows working so and does not forbid a nurse to accept supervision.
* The nurse of the witness has a secondary education, meets both laws' conditions and holds the approval for private practice.
-/

namespace BihLaw.Findings.Bih0886CrossCheck

open BihLaw

inductive Sprema where
  | srednja | visa | visoka
  deriving Repr, DecidableEq

inductive Profil where
  | sestraOpstegSmjera
  | sestraDrugogProfila
  | zubniTehnicar
  | drugi
  deriving Repr, DecidableEq

/-- A health worker doing a task in private practice in the canton. -/
structure Situation where
  sprema : Sprema
  profil : Profil
  /-- the task is nursing of patients ("poslovi zdravstvene njege bolesnika") -/
  njegaBolesnika : Bool
  /-- HBŽ čl. 91 st. 2 with čl. 90 st. 1 -/
  uvjetiHBZ : Bool
  /-- FBiH čl. 164 st. 2 with čl. 162 st. 1 tač. 2–9 -/
  uslovi164 : Bool
  deriving Repr, DecidableEq

/-- How the task is done. -/
structure Rad where
  poUputiDoktora : Bool
  podNadzoromDoktora : Bool
  /-- the special contract with the doctor -/
  ugovor : Bool
  deriving Repr, DecidableEq

def Rad.uzDoktora (c : Rad) : Prop :=
  c.poUputiDoktora = true ∧ c.podNadzoromDoktora = true ∧ c.ugovor = true

def srcHBZ (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def srcFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- FBiH čl. 164 st. 3: a general nurse-technician of st. 1, meeting st. 2, may do the nursing of patients independently:
any way of working, with a doctor or without. -/
def samostalno : Norm Situation Rad :=
  { source := srcFBiH "čl. 164 st. 3", enacted := 20100810
    scope := fun s => s.profil = .sestraOpstegSmjera ∧ s.njegaBolesnika = true ∧ s.uslovi164 = true
    deontic := .permission fun _ _ => True }

/-- FBiH čl. 164 st. 4: nurse-technicians and dental technicians of st. 1, all tasks of the private practice. -/
def federalniNadzor : Norm Situation Rad :=
  { source := srcFBiH "čl. 164 st. 4", enacted := 20100810
    scope := fun s => (s.profil = .sestraOpstegSmjera ∨ s.profil = .sestraDrugogProfila ∨ s.profil = .zubniTehnicar) ∧
      s.uslovi164 = true
    deontic := .duty fun _ c => c.uzDoktora }

/-- HBŽ čl. 91: health workers of higher and secondary education who meet st. 2 practise only on a doctor's instructions, under
supervision and on a contract. -/
def kantonalniNadzor : Norm Situation Rad :=
  { source := srcHBZ "čl. 91 st. 1", enacted := 20051228
    scope := fun s => (s.sprema = .visa ∨ s.sprema = .srednja) ∧ s.uvjetiHBZ = true
    deontic := .duty fun _ c => c.uzDoktora }

/-- HBŽ čl. 129 alineja 2: the same workers commit an offence by practising without a doctor's supervision. -/
def prekrsaj : Norm Situation Rad :=
  { source := srcHBZ "čl. 129 alineja 2", enacted := 20051228
    scope := fun s => s.sprema = .visa ∨ s.sprema = .srednja
    deontic := .duty fun _ c => c.podNadzoromDoktora = true }

/-- A general nurse with secondary education who meets both laws' conditions nurses patients in private practice. -/
def sestra : Situation := ⟨.srednja, .sestraOpstegSmjera, true, true, true⟩

/-- Work without a doctor. -/
def sama : Rad := ⟨false, false, false⟩

/-- The nurse works without a doctor's instructions or supervision: the federal law allows it for nursing of patients, the
cantonal law forbids it. The norms are of different legal orders and neither yields. -/
theorem conflict : GenuineConflict samostalno kantonalniNadzor :=
  ⟨sestra, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩,
    sama, trivial, fun h => Bool.noConfusion h.1⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- The same work is an offence under čl. 129 alineja 2. -/
theorem conflict_prekrsaj : GenuineConflict samostalno prekrsaj :=
  ⟨sestra, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    sama, trivial, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- Within the federal law st. 3 prevails over st. 4 as the narrower rule, so st. 4 does not take the permission away. -/
theorem st3_settled_over_st4 : Settled samostalno federalniNadzor :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, h.2.2⟩,
      ⟨.srednja, .zubniTehnicar, false, true, true⟩, ⟨Or.inr (Or.inr rfl), rfl⟩, fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: outside st. 3 the federal st. 4 and the cantonal čl. 91 ask the same. -/
theorem no_conflict_st4 : ¬ GenuineConflict federalniNadzor kantonalniNadzor := by
  intro ⟨_, ⟨_, _, hc⟩, _⟩
  exact hc ⟨true, true, true⟩ ⟨⟨rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩

end BihLaw.Findings.Bih0886CrossCheck
