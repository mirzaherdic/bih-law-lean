import BihLaw.Defeasible

/-!
# BIH-0846 (rejected): the rector dismisses the dean on the council's proposal, his decision final (Kanton Sarajevo Zakon o visokom obrazovanju čl. 70 st. 2, 6) vs the council decides the early dismissal, its decision final (čl. 74 st. 2, 7)

Formalized in MH-818.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25).
* Čl. 70 st. 2: 'Dekana imenuje i razrješava rektor univerziteta na prijedlog vijeća članice univerziteta, po proceduri
  utvrđenoj ovim zakonom i statutom univerziteta.' St. 6: 'Odluka rektora univerziteta o imenovanju, odnosno razrješenju dekana
  je konačna', with a suit before the court.
* Čl. 69 st. 1 tač. d: the council 'bira i razrješava dekana/direktora i prodekane'.
* Čl. 72 st. 2, 4–6 (appointment): the council elects the dean and sends the rector the draft decision; the rector must sign a
  lawful one, may refuse with reasons, and the senate then decides.
* Čl. 74 st. 2: 'Vijeće članice donosi odluku o razrješenju dekana/direktora i prije isteka perioda na koji je imenovan', on five
  grounds; st. 6: by a majority of all members; st. 7: 'Odluka vijeća članice je konačna', with a suit before the court; st. 8:
  the council appoints an acting dean at the same session; st. 9: the statute regulates the procedure and decisions more
  closely.

**Why it is no defect.** Two readings (`Reading`), and on neither is there a genuine conflict (`not_genuine`).
* `.composite`: čl. 70 st. 2 sends the reader to the procedure 'utvrđenoj ovim zakonom', which for a dismissal is čl. 74. The
  council decides, the rector issues the act on its decision, as čl. 72 st. 4–5 say of the appointment. Both bodies' acts are
  then done and both articles honoured (`no_collision_composite`). 'Konačna' says of each decision that it has no further
  appeal in the institution.
* `.rival`: each article names the one body whose decision ends the mandate. Then they collide in every early dismissal
  (`collide_rival`), but čl. 74 regulates the early dismissal on listed grounds and čl. 70 every appointment and dismissal of a
  dean: *lex specialis* settles the pair for the council (`settled_rival`).

What remains is that no rule says what follows if the rector does not act on the council's decision (čl. 72 st. 6 has no
counterpart for dismissal). That is a silence, possibly filled by the statute (čl. 74 st. 9), not a conflict.

Modelling choices.
* Situation: a decision on the office of dean of a university's faculty or academy. Čl. 74 also covers directors of institutes,
  whom čl. 70 does not; they are left out of the situation type, so for both norms alike.
* Conduct: whether the council adopts its decision, whether the rector issues his, and whose decision ends the mandate.
-/

namespace BihLaw.Findings.Bih0846

/-- A decision on the office of dean. -/
structure Matter where
  /-- An appointment; otherwise a dismissal. -/
  appointment : Bool
  /-- The period of appointment has not run out ('prije isteka perioda'). -/
  beforeExpiry : Bool
  /-- One of the grounds of čl. 74 st. 2 tač. a–e exists. -/
  listedGround : Bool
  /-- A majority of all council members voted for it by secret ballot (čl. 74 st. 6). -/
  majority : Bool
  deriving Repr

/-- The two bodies. -/
inductive Body where
  | council
  | rector
  deriving Repr, DecidableEq

/-- How the matter is decided. -/
structure Handling where
  councilDecides : Bool
  rectorIssues : Bool
  /-- Whose decision takes effect on the office. -/
  effective : Body
  deriving Repr

inductive Reading where
  /-- one procedure: the council decides, the rector issues the act -/
  | composite
  /-- each article gives its body alone the effective decision -/
  | rival
  deriving Repr, DecidableEq

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Čl. 70 st. 2, 6. Conditions encoded: every appointment and dismissal of a dean. Compliant: the rector issues the act on
the council's proposal; on the rival reading his decision is the effective one. -/
def rectorActs (r : Reading) : Norm Matter Handling :=
  { source := ksSource "čl. 70 st. 2, 6"
    scope := fun _ => True
    deontic := .duty fun _ c => c.councilDecides = true ∧ c.rectorIssues = true ∧
      (r = .rival → c.effective = .rector) }

/-- Čl. 74 st. 2, 6, 7. Conditions encoded: a dismissal before the period runs out, a listed ground, the majority. Compliant:
the council adopts the decision; on the rival reading it is the effective one. -/
def councilActs (r : Reading) : Norm Matter Handling :=
  { source := ksSource "čl. 74 st. 2, 6, 7"
    scope := fun s => s.appointment = false ∧ s.beforeExpiry = true ∧ s.listedGround = true ∧ s.majority = true
    deontic := .duty fun _ c => c.councilDecides = true ∧ (r = .rival → c.effective = .council) }

/-- One procedure: the council decides and the rector issues the act. Both articles are honoured in every matter. -/
theorem no_collision_composite (s : Matter) : ¬ Collide (rectorActs .composite) (councilActs .composite) s :=
  fun h => h.2.2 ⟨true, true, .rector⟩ ⟨⟨rfl, rfl, fun e => Reading.noConfusion e⟩, rfl, fun e => Reading.noConfusion e⟩

/-- A dean absent for over three months, dismissed by the council with the majority (čl. 74 st. 2 tač. d). -/
def absentDean : Matter := { appointment := false, beforeExpiry := true, listedGround := true, majority := true }

/-- Two rival final decisions: the raw collision. -/
theorem collide_rival : Collide (rectorActs .rival) (councilActs .rival) absentDean := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨⟨_, _, h1⟩, _, h2⟩
  have h := (h1 rfl).symm.trans (h2 rfl)
  exact Body.noConfusion h

/-- Čl. 74 governs strictly fewer matters than čl. 70: an appointment is outside it. -/
theorem more_specific (r : Reading) : MoreSpecific (councilActs r) (rectorActs r) :=
  ⟨fun _ _ => trivial, { absentDean with appointment := true }, trivial, fun h => Bool.noConfusion h.1⟩

/-- *Lex specialis* within one act: the early dismissal of čl. 74 over the general rule of čl. 70. -/
theorem settled_rival : Settled (councilActs .rival) (rectorActs .rival) :=
  settled_specialis_within_act rfl rfl rfl (more_specific _) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: on neither reading is there a genuine conflict. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict (rectorActs r) (councilActs r) := by
  intro ⟨s, h⟩
  cases r with
  | composite => exact no_collision_composite s h.1
  | rival => exact not_genuine_of_settled (Or.inr settled_rival) h

end BihLaw.Findings.Bih0846
