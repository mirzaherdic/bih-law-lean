import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0128: Central Bank of BiH and the Entities: it may hold deposits of the Entities if they wish (Zakon o Centralnoj banci čl. 2 st. 3 tač. g) vs it shall not act as banker of the FBiH or RS without a joint decision of both Entities (čl. 52 st. 4)

Zakon o Centralnoj banci Bosne i Hercegovine (Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05,
76/06, 32/07, as consolidated in corpus/). Formalized in MH-336.

The law: 'Osnovni zadaci Centralne banke koji se izvršavaju pod nadležnošću njenog Upravnog vijeća su: …
g. da prima depozite od Bosne i Hercegovine i komercijalnih banaka radi ispunjenja zahtjeva za obaveznim
rezervama. Centralna banka može držati i depozite Entiteta i drugih javnih institucija, kao i druge
rezerve komercijalnih banaka, ukoliko to one žele;' (čl. 2 st. 3 tač. g); 'Centralna banka neće djelovati
kao bankarski ili fiskalni agent bilo Federacije Bosne i Hercegovine ili Republike Srpske, ukoliko ne
postoji zajednička odluka oba Entiteta.' (čl. 52 st. 4, in chapter VII 'Odnosi Centralne banke s drugim
javnim institucijama', after st. 1: 'Centralna banka će raditi kao bankar i fiskalni agent Bosne i
Hercegovine …').

Modelling choices.
* Reading of 'bankarski … agent'. Holding a government's deposits is the core of acting as its banker:
  čl. 52 st. 1 makes the Central Bank 'bankar i fiskalni agent' of the State, and čl. 54 st. 1 describes
  the work for the institutions of BiH and the public agencies the competent ministry designates as
  accepting their deposits and paying out on their orders ('Kao depozitar, Centralna banka prima depozite
  i vrši isplate …'). So holding the FBiH's deposits is acting as the FBiH's banker. (Čl. 54 st. 1 reaches
  the Entities' own agencies only if the State ministry designates them, čl. 74 tač. c; it does not
  concern the Entities themselves.) The reconciling reading (holding a deposit is not 'acting as banker')
  would leave čl. 52 st. 4 with little but fiscal-agent work; it is noted, not taken.
* 'ukoliko to one žele' is feminine plural and may grammatically refer only to the institutions and
  commercial banks; it is encoded as a condition for the Entities too, which only narrows the
  permission and does not touch the witness (the Entity asks).
* Situation: a request to the Central Bank to hold deposits, or to act otherwise for a public body.
  Fields: whether the body is an Entity (FBiH or RS) or another public institution, whether it wishes
  its deposits held, and whether a joint decision of both Entities exists.
* Conduct: what the Central Bank does for the body: holds its deposits, acts as fiscal agent, or nothing.
* Čl. 2 st. 3 tač. g as a permission to hold the deposits; čl. 52 st. 4 as a duty not to act as banker
  or fiscal agent of an Entity without the joint decision.
* Priority: one act (consolidated), so posterior does not order them; neither names the other; the
  conditions cross (tač. g covers other public institutions and an Entity with a joint decision, čl. 52
  st. 4 also fiscal-agent work an Entity asks for without wishing to deposit):
  `unsettled_within_act_of_incomparable`. That čl. 2 lists tasks and čl. 52 regulates relations with
  public institutions in detail is an argument a court may use to read tač. g as subject to čl. 52 st. 4;
  the act itself does not say so, and the framework's *lex specialis* needs one norm's conditions to be
  strictly narrower, which neither is.
-/

namespace BihLaw.Findings.Bih0128

/-- A public body's request to the Central Bank. -/
structure Case where
  /-- The body is an Entity: the Federation of BiH or Republika Srpska. -/
  entity : Bool
  /-- The body is another public institution. -/
  otherPublic : Bool
  /-- The body wishes the Central Bank to hold its deposits (čl. 2 st. 3 tač. g, 'ukoliko to one žele'). -/
  wishesDeposit : Bool
  /-- A joint decision of both Entities exists (čl. 52 st. 4). -/
  jointDecision : Bool
  deriving Repr

/-- Conduct: what the Central Bank does for the body. -/
inductive Service where
  | holdDeposits
  | fiscalAgency
  | none
  deriving Repr, DecidableEq

/-- Holding a body's deposits and acting as its fiscal agent are acting as its banker or fiscal agent
(čl. 52 st. 1, 4; čl. 54 st. 1). -/
def Service.bankerOrFiscalAgent : Service → Bool
  | .holdDeposits => true
  | .fiscalAgency => true
  | .none => false

def zakonSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- Čl. 2 st. 3 tač. g: "Centralna banka može držati i depozite Entiteta i drugih javnih institucija, kao i
druge rezerve komercijalnih banaka, ukoliko to one žele;"

Conditions encoded: an Entity or another public institution that wishes its deposits held. Allowed:
holding the deposits. -/
def mayHoldDeposits : Norm Case Service :=
  { source := zakonSource "čl. 2 st. 3 tač. g"
    scope := fun s => (s.entity = true ∨ s.otherPublic = true) ∧ s.wishesDeposit = true
    deontic := .permission fun _ c => c = .holdDeposits }

/-- Čl. 52 st. 4: "Centralna banka neće djelovati kao bankarski ili fiskalni agent bilo Federacije Bosne i
Hercegovine ili Republike Srpske, ukoliko ne postoji zajednička odluka oba Entiteta."

Conditions encoded: the body is an Entity and there is no joint decision of both Entities. Compliant: the
Central Bank does not act as its banker or fiscal agent. -/
def notBankerWithoutJointDecision : Norm Case Service :=
  { source := zakonSource "čl. 52 st. 4"
    scope := fun s => s.entity = true ∧ s.jointDecision = false
    deontic := .duty fun _ c => c.bankerOrFiscalAgent = false }

/-- Witness: the FBiH Government alone asks the Central Bank to hold the Federation's deposits; Republika
Srpska has made no joint decision. -/
def witness : Case := { entity := true, otherPublic := false, wishesDeposit := true, jointDecision := false }

/-- Both Entities decided jointly and the FBiH wishes to deposit: under čl. 2 st. 3 tač. g only. -/
def withJointDecision : Case :=
  { entity := true, otherPublic := false, wishesDeposit := true, jointDecision := true }

/-- The FBiH asks the Central Bank to act as its fiscal agent, not to hold deposits, without a joint
decision: under čl. 52 st. 4 only. -/
def fiscalAgentOnly : Case :=
  { entity := true, otherPublic := false, wishesDeposit := false, jointDecision := false }

theorem collide : Collide mayHoldDeposits notBankerWithoutJointDecision witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.holdDeposits, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: the Federation of BiH alone asks the Central Bank to keep its deposits; there is
no joint decision of both Entities. Čl. 2 st. 3 tač. g allows the Central Bank to hold the deposits of an
Entity that wishes it; čl. 52 st. 4 forbids it to act as the Federation's banker without a joint decision,
and holding a government's deposits is acting as its banker. One act; neither provision names the other;
their conditions cross (tač. g also covers other public institutions and an Entity with a joint decision,
čl. 52 st. 4 also fiscal-agent work): the conflict is genuine. -/
theorem conflict : GenuineConflict mayHoldDeposits notBankerWithoutJointDecision :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := withJointDecision) ⟨Or.inl rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := fiscalAgentOnly) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0128
