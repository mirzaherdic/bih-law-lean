import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1050: who appoints and dismisses the director of the Zeničko-dobojski kanton health insurance institute: the governing board with the Government's consent (Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje čl. 15 st. 1 alineja 11) vs the Government (čl. 17, as replaced by 2/98)

Formalized in MH-917.

Text: Službene novine Zeničko-dobojskog kantona 11/97 with 2/98 and 11/98 applied in `corpus/` (no official consolidated
text). In 11/97 the two provisions agreed (čl. 17: 'imenuje Upravni odbor na prijedlog ministra, uz saglasnost Vlade').
2/98 čl. 6 replaced čl. 17; 2/98 čl. 8 opened čl. 15 too, to change 'Pravila' into 'Statut', and left alineja 11.

**Does the law still govern?** Yes. FBiH Zakon o zdravstvenom osiguranju čl. 128 ended on 2 January 1998 the application of
the regulations 'koji su uređivali' health insurance. The same act has each canton's institute founded (čl. 15), gives the
institutes staff and assets (čl. 120, 121) and has them adopt statutes (čl. 123), so it presupposes the acts that found
them; and the Assembly amended this law as one in force on 20 February and 7 August 1998.

**Does the later text of čl. 17 settle the pair?** Not by a rule of the framework: *lex posterior* orders two acts, and
these are two provisions of one consolidated act, both kept by the legislature that amended both articles in 1998. A court
may still prefer čl. 17 as the later expression of the legislature's will; that is a way of repairing the act, and the
finding says so.

**Reading of 'imenuje i razriješava' in čl. 15 (`Reading`).** The theorem rests on `.appointment`: the board's act is the
appointment. Čl. 15 uses 'predlaže' where the board only proposes (alineja 3), gives the proposal of the director to the
minister, and in 11/97 the same verb in čl. 17 meant the appointment itself. On `.preparatory` (the board's decision only
prepares the Government's act) nothing collides: `no_collision_preparatory`.

Modelling choices.
* Situation: the director is to be appointed or dismissed and the minister of health has made a proposal ('na prijedlog
  ministra' in both). The acting director of čl. 24 (1997) is outside both provisions.
* Conduct: which organ issues the act, whether the board has decided and whether the Government has consented. One
  appointment is one act of one organ (as in BIH-0292). Consent to another organ's act is not an appointment.
-/

namespace BihLaw.Findings.Bih1050

open BihLaw

/-- The institute's director is to be appointed or dismissed. -/
structure Case where
  /-- The cantonal minister of health has made the proposal ('na prijedlog ministra'). -/
  ministerProposed : Bool
  deriving Repr

inductive Organ where
  | governingBoard
  | government
  deriving DecidableEq, Repr

/-- How the director is appointed or dismissed. -/
structure Act where
  /-- The organ that issues the act of appointment or dismissal. -/
  issuedBy : Organ
  /-- The governing board has taken a decision on it. -/
  boardDecided : Bool
  /-- The Government has consented to the board's decision. -/
  governmentConsents : Bool
  deriving Repr

/-- What the board's 'imenuje i razriješava' in čl. 15 is. -/
inductive Reading where
  /-- the act of appointment or dismissal -/
  | appointment
  /-- a decision that prepares another organ's act -/
  | preparatory
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje",
    gazette := "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98", article }

/-- Čl. 15 st. 1 alineja 11: "Upravni odbor Zavoda: … imenuje i razriješava direktora Zavoda na prijedlog ministra zdravlja
uz saglasnost Vlade". Condition: the minister's proposal. Compliant on `.appointment`: the board issues the act, with the
Government's consent. -/
def board (r : Reading) : Norm Case Act :=
  { source := src "čl. 15 st. 1 alineja 11"
    enacted := 19970826
    scope := fun s => s.ministerProposed = true
    deontic := .duty fun _ c => match r with
      | .appointment => c.issuedBy = .governingBoard ∧ c.governmentConsents = true
      | .preparatory => c.boardDecided = true ∧ c.governmentConsents = true }

/-- Čl. 17 (2/98 čl. 6, in force 20 February 1998): "Direktora Zavoda imenuje i razrješava Vlada Kantona na prijedlog
ministra". Condition: the minister's proposal. Compliant: the Government issues the act. -/
def government : Norm Case Act :=
  { source := src "čl. 17"
    enacted := 19980220
    scope := fun s => s.ministerProposed = true
    deontic := .duty fun _ c => c.issuedBy = .government }

/-- The two collide whenever the minister has made a proposal. -/
theorem collide_of (s : Case) (h : s.ministerProposed = true) : Collide (board .appointment) government s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  exact Organ.noConfusion (h1.1.symm.trans h2)

/-- The witness in words: the director's post is vacant and the minister of health proposes a candidate. Čl. 15 has the
governing board appoint, the Government consenting; čl. 17 has the Government appoint. One act, one author. Both provisions
are of one act and govern the same cases, and neither refers to the other: no priority rule decides. -/
theorem conflict : GenuineConflict (board .appointment) government :=
  ⟨⟨true⟩, collide_of ⟨true⟩ rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if the board's decision only prepares the Government's act, both can always be honoured. -/
theorem no_collision_preparatory (s : Case) : ¬ Collide (board .preparatory) government s := by
  intro ⟨_, _, h⟩
  exact h ⟨.government, true, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih1050
