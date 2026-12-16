import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0128, cross-check (MH-337)

Second formalization, written without reading `BihLaw.Findings.Bih0128` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-centralnoj-banci-bosne-i-hercegovine/` (1/97 with 29/02, 8/03, 13/03, 14/03,
9/05 and 76/06 applied by the project; 32/07 assumed to adopt 8/03 unchanged, see `meta.json`).

**The texts** (Zakon o Centralnoj banci Bosne i Hercegovine, Službeni glasnik BiH 1/97, 29/02, 8/03,
13/03, 14/03, 9/05, 76/06, 32/07).

* čl. 2 st. 3: "Osnovni zadaci Centralne banke koji se izvršavaju pod nadležnošću njenog Upravnog
  vijeća su: … g. da prima depozite od Bosne i Hercegovine i komercijalnih banaka radi ispunjenja
  zahtjeva za obaveznim rezervama. Centralna banka može držati i depozite Entiteta i drugih javnih
  institucija, kao i druge rezerve komercijalnih banaka, ukoliko to one žele;"
* čl. 52 st. 1: "Centralna banka će raditi kao bankar i fiskalni agent Bosne i Hercegovine i javnih
  agencija koje Predsjedništvo Bosne i Hercegovine odredi, …"
* čl. 52 st. 4: "Centralna banka neće djelovati kao bankarski ili fiskalni agent bilo Federacije Bosne
  i Hercegovine ili Republike Srpske, ukoliko ne postoji zajednička odluka oba Entiteta."

**The collision.** The Federation of BiH wishes to keep a deposit with the Central Bank; there is no
joint decision of both Entities that the Central Bank act as an Entity's banker (Republika Srpska
has not agreed). čl. 2 st. 3 tač. g allows the Central Bank to hold the Federation's deposit. Holding
an Entity's deposits is acting as that Entity's banker, which čl. 52 st. 4 forbids without the joint
decision (`conflict`).

**Readings.**

* *Holding deposits is acting as banker.* The law does not define "bankar" or "bankarski agent";
  čl. 52 st. 1 sets the Central Bank up as the banker of BiH, and čl. 2 st. 3 tač. g has it receive
  deposits of BiH. Keeping a government's deposits is the core of being its banker, so holding an
  Entity's deposit is read as acting as its "bankarski agent" (`actsAsBanker`). Read "bankarski agent"
  as something narrower (an agent for transactions only), the collision would go; that reading has
  no support in the text, which pairs it with st. 1's "bankar".
* *"ukoliko to one žele".* Grammatically "one" (feminine plural) agrees with "javnih institucija" or
  "komercijalnih banaka", not with "Entiteta" (masculine). The permission is nonetheless encoded with
  the Entity's wish as a condition (`entityWishes`): a deposit is a contract the depositor enters,
  so the Central Bank can hold an Entity's deposit only where the Entity wants it, whatever "one"
  refers to. Adding the condition only narrows the permission; the witness meets it.
* *"ukoliko ne postoji zajednička odluka".* A condition of st. 4 itself, so in its scope
  (`jointDecision = false`).
* *No reconciling rule.* Both are provisions of one law, with no clause on priority (čl. 3 "osim ako
  nije drugačije određeno ovim zakonom" concerns instructions to the Central Bank, not these
  provisions). Their conditions cross: tač. g applies with a joint decision too, and st. 4 applies to
  an Entity that wants no deposit (where it still forbids acting as banker or fiscal agent), so
  neither is the special one: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0128CrossCheck

open BihLaw

/-- The Central Bank and one Entity. -/
structure Situation where
  /-- the Entity is the Federation of BiH or Republika Srpska -/
  entity : Bool
  /-- the Entity wishes to keep deposits with the Central Bank -/
  entityWishes : Bool
  /-- there is a joint decision of both Entities that the Central Bank act as banker or fiscal agent -/
  jointDecision : Bool
  deriving Repr, DecidableEq

/-- What the Central Bank does for the Entity. -/
structure Conduct where
  /-- holds the Entity's deposits -/
  holdsDeposits : Bool
  /-- other services of a banker or fiscal agent (accounts, payments, debt service, …) -/
  otherAgentServices : Bool
  deriving Repr, DecidableEq

/-- Acting as the Entity's banker or fiscal agent: holding its deposits (read as acting as banker,
see the module doc) or any other such service. -/
def actsAsBanker (c : Conduct) : Prop :=
  c.holdsDeposits = true ∨ c.otherAgentServices = true

def cbbh (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- In force on 20 June 1997 (čl. 76; the Central Bank's note). -/
def enactedCbbh : Nat := 19970620

/-- čl. 2 st. 3 tač. g: "Centralna banka može držati i depozite Entiteta …, ukoliko to one žele".
Conditions: an Entity, which wishes to deposit. Permission: to hold its deposits. -/
def mayHoldDeposits : Norm Situation Conduct :=
  { source := cbbh "čl. 2 st. 3 tač. g", enacted := enactedCbbh,
    scope := fun s => s.entity = true ∧ s.entityWishes = true,
    deontic := .permission fun _ c => c.holdsDeposits = true }

/-- čl. 52 st. 4: "Centralna banka neće djelovati kao bankarski ili fiskalni agent bilo Federacije
Bosne i Hercegovine ili Republike Srpske, ukoliko ne postoji zajednička odluka oba Entiteta."
Conditions: an Entity, no joint decision. Duty: not to act as its banker or fiscal agent. -/
def notBankerOfEntity : Norm Situation Conduct :=
  { source := cbbh "čl. 52 st. 4", enacted := enactedCbbh,
    scope := fun s => s.entity = true ∧ s.jointDecision = false,
    deontic := .duty fun _ c => ¬ actsAsBanker c }

/-- The Federation wants to keep a deposit with the Central Bank; Republika Srpska has not joined in
a decision. -/
def witness : Situation := { entity := true, entityWishes := true, jointDecision := false }

/-- With a joint decision: under tač. g only. -/
def withJointDecision : Situation := { witness with jointDecision := true }

/-- An Entity that wants no deposit, without a joint decision: under st. 4 only. -/
def noWish : Situation := { witness with entityWishes := false }

theorem unsettled :
    ¬ Settled mayHoldDeposits notBankerOfEntity ∧ ¬ Settled notBankerOfEntity mayHoldDeposits :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := withJointDecision) ⟨rfl, rfl⟩ (fun ⟨_, h⟩ => Bool.noConfusion h))
    (not_moreSpecific_of (t := noWish) ⟨rfl, rfl⟩ (fun ⟨_, h⟩ => Bool.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The Federation wishes to keep a deposit with the Central Bank and there is no joint decision of
both Entities. čl. 2 st. 3 tač. g allows the Central Bank to hold it; holding it is acting as the
Federation's banker, which čl. 52 st. 4 forbids without a joint decision. -/
theorem conflict : GenuineConflict mayHoldDeposits notBankerOfEntity :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨{ holdsDeposits := true, otherAgentServices := false }, rfl, fun h => h (Or.inl rfl)⟩⟩,
    unsettled⟩

end BihLaw.Findings.Bih0128CrossCheck
