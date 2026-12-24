import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0680, cross-check (MH-1107)

Second formalization, written without reading `BihLaw.Findings.Bih0680` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1107 and the text in `corpus/`.

**Tuzlanski kanton**, Закон о здравственој заштити (12/25, 2/26), čl. 60 st. 8: "Предсједника и чланове управног одбора
здравствене установе из става (4) овог члана именује и разрјешава вијеће ЈЛС, на приједлог начелника/ градоначелника.
Уколико начелник/градоначелник не достави приједлог општинском/градском вијећу у року од 30 дана од истека мандата
управног одбора, оснивач општинско/градско вијеће ће извршити именовање чланова управног одбора на приједлог Комисије
за избор и именовања општинског/градског вијећа, …". St. 4: institutions "у власништву ЈЛС".

**FBiH**, Zakon o zdravstvenoj zaštiti (46/10, 75/13), čl. 64 st. 8: "Predsjednika i članove upravnog odbora zdravstvene
ustanove iz stava 5. ovog člana imenuje i razrješava opštinsko vijeće, na prijedlog opštinskog načelnika." St. 5:
institutions "u svojini opštine". No other proposer, and no rule for a silent municipal head.

**Readings.**
* 'opština' is read literally in the federal norm: the witness is a municipality, so nothing turns on whether a city
  is covered.
* "ће извршити именовање" is a duty of the council. A late proposal of the municipal head would let one appointment
  carry both proposals, so whether the head has made one by the time of the vote is a fact of the situation, and the
  conflict is claimed only where there is none (`compatible_after_late_proposal`).
* TK čl. 222 ("До доношења мреже здравствене дјелатности, здравствене установе настављају радити по ранијим
  прописима") may, read broadly, keep the earlier rules in force until the network is adopted. It is encoded as an
  exception; the witness lies after the adoption, so the result does not rest on that reading.
* FBiH čl. 64 st. 16 and 17 (rules on government appointments; the rules on institutions "ako ovim zakonom nije
  drugačije određeno") name no other proposer and do not yield to cantonal law. čl. 53 st. 7 lets cantons regulate more
  closely only the founding of institutions, not their boards.
-/

namespace BihLaw.Findings.Bih0680CrossCheck

open BihLaw

inductive Owner where
  /-- "opština" -/
  | municipality
  /-- "grad", the other unit of local self-government -/
  | city
  | canton
  | cantonsAndFederation
  | federation
  | privatePerson
  deriving DecidableEq, Repr

/-- The board of one health institution is to be appointed. -/
structure Situation where
  owner : Owner
  /-- the institution is in Tuzlanski kanton (TK čl. 1) -/
  inTuzlaCanton : Bool
  /-- days since "истек мандата управног одбора" -/
  daysSinceTermExpired : Nat
  /-- the municipal head or mayor sent a proposal within the 30 days -/
  proposedInTime : Bool
  /-- a proposal of the municipal head or mayor exists when the council votes, in time or late -/
  headProposalExists : Bool
  /-- the network of health activity has been adopted (TK čl. 222) -/
  networkAdopted : Bool
  deriving DecidableEq, Repr

/-- What the council does. -/
inductive Conduct where
  | appointNobody
  | appointOnHeadsProposal
  | appointOnCommissionsProposal
  /-- one appointment proposed by both -/
  | appointOnBothProposals
  deriving DecidableEq, Repr

def tkLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о здравственој заштити Тузланског кантона"
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- TK čl. 222, on its broad reading. -/
def untilNetwork : Exception Situation :=
  { source := tkLaw "čl. 222", holds := fun s => s.networkAdopted = false }

/-- TK čl. 60 st. 8, second sentence, with st. 4: owned by a local self-government unit; no proposal within 30 days of
the expiry of the board's term. The council must appoint on its commission's proposal. -/
def councilOnCommissionsProposal : Norm Situation Conduct :=
  { source := tkLaw "čl. 60 st. 8"
    enacted := 20250821
    scope := fun s => s.inTuzlaCanton = true ∧ (s.owner = .municipality ∨ s.owner = .city) ∧
      30 < s.daysSinceTermExpired ∧ s.proposedInTime = false
    exceptions := [untilNetwork]
    deontic := .duty fun _ c => c = .appointOnCommissionsProposal ∨ c = .appointOnBothProposals }

/-- FBiH čl. 64 st. 8 with st. 5: owned by a municipality. Whoever is appointed is appointed on the municipal head's
proposal, which must exist. Not appointing is not counted against this norm. -/
def councilOnHeadsProposal : Norm Situation Conduct :=
  { source := fbihLaw "čl. 64 st. 8"
    enacted := 20100810
    scope := fun s => s.owner = .municipality
    deontic := .duty fun s c => c = .appointNobody ∨
      (s.headProposalExists = true ∧ (c = .appointOnHeadsProposal ∨ c = .appointOnBothProposals)) }

/-- A municipal health centre in Tuzlanski kanton: the board's term expired 31 days ago and the municipal head has
proposed nobody. -/
def witness : Situation :=
  { owner := .municipality, inTuzlaCanton := true, daysSinceTermExpired := 31, proposedInTime := false
    headProposalExists := false, networkAdopted := true }

theorem collide : Collide councilOnCommissionsProposal councilOnHeadsProposal witness := by
  refine ⟨⟨by simp [councilOnCommissionsProposal, witness], ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp [councilOnCommissionsProposal] at he
    subst he
    simp [untilNetwork, witness]
  · intro c
    cases c <;> simp [witness]

/-- In the witness the cantonal law obliges the council to appoint on its commission's proposal; the federal law allows
an appointment only on the municipal head's proposal, and there is none. Two legal orders, no yielding clause. -/
theorem conflict : GenuineConflict councilOnCommissionsProposal councilOnHeadsProposal :=
  ⟨witness, collide,
    unsettled_of_order_ne (by simp [councilOnCommissionsProposal, councilOnHeadsProposal, tkLaw, fbihLaw])
      (fun h => h) (fun h => h)⟩

/-- Control: once the head proposes, though late, an appointment proposed by both honours both norms. -/
theorem compatible_after_late_proposal (s : Situation) (h : s.headProposalExists = true) :
    ¬ Collide councilOnCommissionsProposal councilOnHeadsProposal s :=
  fun hc => hc.2.2 .appointOnBothProposals ⟨Or.inr rfl, Or.inr ⟨h, Or.inr rfl⟩⟩

/-- Control: on the 30th day the cantonal rule does not apply yet. -/
theorem no_collide_day_30 :
    ¬ Collide councilOnCommissionsProposal councilOnHeadsProposal { witness with daysSinceTermExpired := 30 } :=
  fun hc => absurd hc.1.1.2.2.1 (Nat.lt_irrefl 30)

end BihLaw.Findings.Bih0680CrossCheck
