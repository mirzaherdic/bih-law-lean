import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0511, cross-check (MH-587)

Second formalization, written without reading `BihLaw.Findings.Bih0511` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Bylaw.** Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20):

* čl. 39: a third party who considers that the seizure of the debtor's property infringes its ownership or
  another real right "može, prije pokretanja postupka pred nadležnim sudom, podnijeti zahtjev za potraživanje
  UIO";
* čl. 40 st. 1: "Odluku o zahtjevu za potraživanje prava treće strane donosi šef grupe za prinudnu naplatu u
  formi rješenja u roku od 60 dana od dana prijema zahtjeva."
* čl. 40 st. 2: "Protiv rješenja iz stava (1) ovog člana nije dozvoljena žalba, ali se može pokrenuti parnični
  postupak pred Sudom Bosne i Hercegovine."
* čl. 6 st. 2: "Na odluke šefa organizacione jedinice za prinudnu naplatu dozvoljena je žalba osim na odluku o
  zahtjevu za potraživanje prava treće strane propisanu odredbom člana 40. stav (1) ovog Pravilnika."

The duty encoded: no appeal lies against the decision on a third-party claim (an appeal lodged is not
admissible).

**Law.** Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13), čl. 136: "Protiv
svakog prvostepenog rješenja koje donese UIO ili radnji koje utiču na pravni status lica, izuzev razreza koji
su sačinjeni umjesto poreznih prijava indirektnih poreza koje nisu dostavljene u zakonom ostavljenom roku, može
se podnijeti žalba u roku od 15 dana od dana uručenja rješenja, osim ako ovim ili bilo kojim drugim zakonom koji
se odnosi na indirektne poreze nije drugačije propisano."

* The clause 'osim ako ovim ili bilo kojim drugim zakonom koji se odnosi na indirektne poreze nije drugačije
  propisano' is a `yields` clause, to **laws** on indirect taxes (state laws). The Pravilnik is a bylaw, so
  the law does not yield to it.
* Zakon o postupku prinudne naplate indirektnih poreza (Službeni glasnik BiH 89/05, 62/11), such a law:
  - čl. 22 st. 1: "Zakon o postupku indirektnog oporezivanja primjenjuje se kod sankcija i upravnih radnji, s
    ograničenjima i izuzecima koji su propisani ovim zakonom." This brings the enforcement procedure's acts
    under čl. 136, also where the addressee (a third party) is not a taxpayer (ZPIO čl. 4 st. 2 names the
    persons obliged to pay; čl. 136 itself speaks of "svakog prvostepenog rješenja" and of acts affecting
    "pravni status lica");
  - čl. 22 st. 2: "Protiv naloga za prinudnu naplatu, pisane izjave o zapljeni i odluke o prodaji ne može se
    uložiti žalba." The exceptions of that law: three acts, not the decision on a third-party claim. Encoded
    as an `Exception` of čl. 136.
  - čl. 8 (third-party claims) says nothing on appeal.

So the law allows an appeal within 15 days of service against the first-instance decision on a third-party
claim; the bylaw forbids it.

**Conduct.** Whether an appeal is lodged (and admitted), and the day after service on which it is lodged.

Ranks differ, neither yields to the other: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0511CrossCheck

open BihLaw

/-- Kinds of first-instance acts of the UIO that matter here. -/
inductive ActKind where
  /-- nalog za prinudnu naplatu -/
  | enforcementOrder
  /-- pisana izjava o zapljeni -/
  | seizureStatement
  /-- odluka o prodaji -/
  | saleDecision
  /-- rješenje o zahtjevu za potraživanje prava treće strane (Pravilnik čl. 40 st. 1) -/
  | thirdPartyClaimDecision
  /-- a different first-instance decision -/
  | other
  deriving Repr, DecidableEq

structure Situation where
  /-- a first-instance decision (rješenje) of the UIO -/
  firstInstanceUIO : Bool
  /-- an assessment made in place of an indirect-tax return not filed in time (excluded by ZPIO čl. 136) -/
  assessmentInLieuOfReturn : Bool
  kind : ActKind
  deriving Repr, DecidableEq

structure Conduct where
  /-- an appeal against the decision is lodged and admitted -/
  appeal : Bool
  /-- day after service of the decision on which it is lodged -/
  day : Nat
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

def zppn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 89/05, 62/11", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- ZPPN čl. 22 st. 2: no appeal against the enforcement order, the written statement of seizure and the
sale decision. -/
def noAppealEnforcementActs : Exception Situation :=
  { source := zppn "čl. 22 st. 2",
    holds := fun s => s.kind = .enforcementOrder ∨ s.kind = .seizureStatement ∨ s.kind = .saleDecision }

/-- ZPIO čl. 136, read with ZPPN čl. 22 st. 1: appeal "u roku od 15 dana od dana uručenja rješenja" against
"svakog prvostepenog rješenja koje donese UIO", except assessments in lieu of a return. Yields to laws on
indirect taxes ('osim ako ovim ili bilo kojim drugim zakonom … nije drugačije propisano'): the state laws.
Exception: ZPPN čl. 22 st. 2. -/
def lawPermission : Norm Situation Conduct :=
  { source := zpio "čl. 136",
    scope := fun s => s.firstInstanceUIO = true ∧ s.assessmentInLieuOfReturn = false,
    exceptions := [noAppealEnforcementActs],
    yields := fun src => src.jurisdiction = .state ∧ src.rank = .law,
    deontic := .permission fun _ c => c.appeal = true ∧ c.day ≤ 15 }

/-- Pravilnik čl. 40 st. 2 (with čl. 6 st. 2): "Protiv rješenja iz stava (1) ovog člana nije dozvoljena
žalba". Condition: the decision on a third-party claim. Duty: no appeal. -/
def bylawDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 40 st. 2",
    scope := fun s => s.firstInstanceUIO = true ∧ s.kind = .thirdPartyClaimDecision,
    deontic := .duty fun _ c => c.appeal = false }

/-- The decision of the head of the enforcement group on a third party's ownership claim (čl. 40 st. 1). -/
def witness : Situation :=
  { firstInstanceUIO := true, assessmentInLieuOfReturn := false, kind := .thirdPartyClaimDecision }

theorem law_applies : lawPermission.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawPermission, List.mem_singleton] at he
  subst he
  simp [noAppealEnforcementActs, witness]

theorem bylaw_applies : bylawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- An appeal lodged on day 10 is allowed by the law and barred by the bylaw. -/
theorem clash (s : Situation) : Deontic.Clash lawPermission.deontic bylawDuty.deontic s :=
  ⟨⟨true, 10⟩, ⟨rfl, by decide⟩, fun h => nomatch h⟩

theorem unsettled : ¬ Settled lawPermission bylawDuty ∧ ¬ Settled bylawDuty lawPermission := by
  refine unsettled_of_rank_ne (by decide) ?_ (fun h => h)
  intro ⟨_, h⟩
  exact absurd h (by decide)

/-- The witness: the head of the enforcement group decides, by a first-instance rješenje, a third party's
claim that the seized property is its own (Pravilnik čl. 40 st. 1). The law allows an appeal within 15 days
against every first-instance UIO decision (ZPIO čl. 136), and the only exceptions a law on indirect taxes
makes for enforcement acts are the three acts of ZPPN čl. 22 st. 2; the bylaw says no appeal is allowed
(čl. 40 st. 2). The law yields only to laws, not to the bylaw: genuine. -/
theorem conflict : GenuineConflict lawPermission bylawDuty :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash witness⟩, unsettled⟩

/-- Control: against a written statement of seizure the law itself (ZPPN čl. 22 st. 2) bars appeal, so the
appeal permission does not govern it. -/
theorem seizure_statement_excepted :
    ¬ lawPermission.applies { witness with kind := .seizureStatement } :=
  Norm.not_applies_of_defeated ⟨noAppealEnforcementActs, List.mem_singleton.2 rfl, Or.inr (Or.inl rfl)⟩

end BihLaw.Findings.Bih0511CrossCheck
