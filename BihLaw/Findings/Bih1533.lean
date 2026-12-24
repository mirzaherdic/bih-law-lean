import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1533: representativeness of a union at an employer of the Federation: the cantonal ministry decides (K10 čl. 129 st. 5) vs the federal one (ZR čl. 20 st. 6)

Formalized in MH-1061. The conflict rests on an open term: whether 'drugim zakonom' in čl. 1 of the cantonal law reaches the federal
special law. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o reprezentativnosti sindikata
i udruženja poslodavaca (Službene novine Federacije BiH 103/21; "ZR").

* K10 čl. 129 st. 4: the employer decides within 15 days. St. 5: 'Ako poslodavac u roku iz stavka 4. ovoga članka ne utvrdi reprezentativnost
  sindikata ili ukoliko sindikat smatra da mu reprezentativnost nije utvrđena sukladno ovom zakonu, o reprezentativnosti sindikata kod
  poslodavca može, na zahtjev sindikata, odlučivati županijsko ministarstvo mjerodavno za rad.'
* K10 čl. 5: 'Poslodavac, u smislu ovoga zakona, je fizička ili pravna osoba koja radniku daje posao na temelju ugovora o radu.'
* K10 čl. 123 st. 1, 2 and 4: a procedure takes place only where several unions work at the employer and have made no agreement.
* ZR čl. 20 st. 4: the employer decides within 30 days. St. 5: otherwise 'može, na zahtjev tog sindikata, da odlučuje federalno odnosno
  kantonalno ministarstvo nadležno za rad'. St. 6: 'U slučajevima iz stava (5) ovog člana federalno ministarstvo nadležno za rad odlučuje kada se
  radi o utvrđivanju reprezentativnosti kod poslodavaca u kojima Vlada Federacije Bosne i Hercegovine vrši ovlaštenja na osnovu državnog
  kapitala iz nadležnosti Federacije, u federalnim organima uprave, upravnim organizacijama, pravnim licima s javnim ovlaštenjima na teritoriji
  Federacije, kao i javnim ustanovama i javnim preduzećima čiji je osnivač Federacija.' St. 7: '… kantonalno ministarstvo nadležno za rad
  odlučuje kada se radi o utvrđivanju reprezentativnosti kod svih drugih poslodavaca prema mjestu sjedišta poslodavca.'

**The federal prohibition.** St. 6 and 7 divide all the cases of st. 5 between the two ministries: the cantonal one decides at 'svih drugih'
employers, so not at those of st. 6. This is why the pair differs from BIH-1328 (two Governments, neither article excluding the other).

**The cantonal power.** 'Može, na zahtjev sindikata, odlučivati' gives the ministry the power to decide once the union asks. The federal st. 5 has
the same words, and there st. 6 and 7 treat it as a power that has to be divided. The cantonal law names no employer it leaves out: čl. 5
covers every one. That it tacitly leaves out the Federation's own employers was weighed and not taken: the article takes its words from the
FBiH Zakon o radu, but nothing in it points to such a limit.

**K10 čl. 171 st. 2: the articles stand.** Čl. 122–136 'prestat će važiti donošenjem posebnog propisa'. ZR (in force 30. 12. 2021) is older than
K10 (adopted 29. 7. 2022, in force 21. 9. 2022). The words speak of an event after the cantonal law, and čl. 175 orders requests under
čl. 129 and 130 within six months of its entry into force: had ZR counted, that duty would have had no object on its first day. A
regulation adopted later is encoded as an exception (`ended`; control `no_collision_once_ended`).

**Čl. 1 of ZR: it does not yield.** As in MH-1001 (`BihLaw/Findings/Bih1320.lean`), a cantonal general labour law is no 'drugi zakon' for the
federal one: ZR sets the conditions for the area of a canton itself (čl. 7 st. 2, 8, 14 st. 2, 15) and leaves the cantonal ministry only the
decision (čl. 20 st. 7, 21 st. 2). A special law is an exception (`specialLaw`).

**Čl. 1 of K10: left open.** MH-1001 decided only that the federal *general* labour law is not a 'drugi zakon' there, and that the clause covers
special laws. ZR is a special law on this very subject. For the cantonal rule standing beside it: čl. 171 st. 2 is the law's own rule on
its relation to a special regulation and ends the articles only by a later one. Against: the words 'drugim zakonom' have no limit, and
čl. 171 shows the rules were meant to last only until a special regulation exists. The text does not decide it, so it is an `OpenTerm`
(the same decision as in the sibling batch, MH-1060, BIH-1528 to 1531). Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a union's request to the cantonal ministry about an employer in the canton. Conduct: whether that ministry decides on it.
* The time limits of the two laws differ (15 and 30 days); each norm carries its own.
-/

namespace BihLaw.Findings.Bih1533

/-- The employers ZR čl. 20 st. 6 lists, and all others (st. 7). -/
inductive Employer where
  /-- 'poslodavaca u kojima Vlada Federacije … vrši ovlaštenja na osnovu državnog kapitala' -/
  | federalStateCapital
  /-- 'federalnim organima uprave, upravnim organizacijama' -/
  | federalAdministration
  /-- 'pravnim licima s javnim ovlaštenjima na teritoriji Federacije' -/
  | publicPowersInFederation
  /-- 'javnim ustanovama i javnim preduzećima čiji je osnivač Federacija' -/
  | foundedByFederation
  /-- 'svih drugih poslodavaca' (st. 7) -/
  | other
  deriving Repr, DecidableEq

/-- A union's request to the cantonal ministry about an employer seated in Kanton 10. -/
structure Case where
  employer : Employer
  /-- The employer gives work under employment contracts (K10 čl. 5). -/
  employsUnderContract : Bool
  /-- Several unions work there and have no agreement on who is representative (K10 čl. 123 st. 4). -/
  severalUnionsNoAgreement : Bool
  /-- Days since the union asked the employer for a decision. -/
  daysSinceRequest : Nat
  /-- The employer established the representativeness. -/
  establishedByEmployer : Bool
  /-- 'sindikat smatra da mu reprezentativnost nije utvrđena' in accordance with the law (both). -/
  unionDisputesDecision : Bool
  /-- The union asked the ministry ('na zahtjev sindikata'). -/
  unionAskedMinistry : Bool
  /-- A special regulation on representativeness was adopted after the cantonal law (K10 čl. 171 st. 2). -/
  laterSpecialRegulation : Bool
  /-- A special law regulates the matter otherwise (ZR čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- What the cantonal ministry does with the request. -/
inductive Conduct where
  | decides
  | leavesToFederalMinistry
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def zrSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
    gazette := "Službene novine Federacije BiH 103/21", article }

/-- K10 čl. 1: the law governs 'ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno'. Held to be met when the federal
special law 103/21 is not such another law, so that the cantonal rules on representativeness apply beside it. -/
def notOtherwiseProvided : OpenTerm Case :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := k10Src "čl. 1"
    decidedBy := "the body applying the cantonal law (the cantonal ministry of labour, the employer), under court review"
    why := "the law does not say whether the special federal law on representativeness, older than it, is such another law" }

/-- K10 čl. 171 st. 2: 'Odredbe čl. 122. - 136. ovoga zakona prestat će važiti donošenjem posebnog propisa o reprezentativnosti
sindikata i udruge poslodavaca.' Read as a regulation adopted after the cantonal law (reasons above). -/
def ended : Exception Case := { source := k10Src "čl. 171 st. 2", holds := fun s => s.laterSpecialRegulation = true }

/-- ZR čl. 1: 'ako drugim zakonom nije drugačije određeno', read as a special law, not as a cantonal general labour law. -/
def specialLaw : Exception Case := { source := zrSrc "čl. 1", holds := fun s => s.specialLaw = true }

/-- K10 čl. 129 st. 5 with st. 4, čl. 5 and 123 (quoted above).

Conditions encoded: čl. 1 (open term); an employer of čl. 5; several unions without agreement; no decision in 15 days, or one the union
disputes; the union's request. Exception: čl. 171 st. 2. Allowed: the cantonal ministry decides. -/
def cantonalPower : Norm Case Conduct :=
  { source := k10Src "čl. 129 st. 5"
    enacted := 20220921
    scope := fun s => notOtherwiseProvided.Holds s ∧ s.employsUnderContract = true ∧ s.severalUnionsNoAgreement = true ∧
      ((15 < s.daysSinceRequest ∧ s.establishedByEmployer = false) ∨ s.unionDisputesDecision = true) ∧ s.unionAskedMinistry = true
    exceptions := [ended]
    deontic := .permission fun _ c => c = .decides }

/-- ZR čl. 20 st. 6 with st. 4, 5 and 7 (quoted above).

Conditions encoded: an employer of the list of st. 6; no decision in 30 days, or one the union disputes; the union's request. Exception:
čl. 1. Compliant: the cantonal ministry leaves the decision to the federal one. -/
def federalReserved : Norm Case Conduct :=
  { source := zrSrc "čl. 20 st. 6"
    enacted := 20211230
    scope := fun s => s.employer ≠ .other ∧
      ((30 < s.daysSinceRequest ∧ s.establishedByEmployer = false) ∨ s.unionDisputesDecision = true) ∧ s.unionAskedMinistry = true
    exceptions := [specialLaw]
    deontic := .duty fun _ c => c = .leavesToFederalMinistry }

/-- A public institution founded by the Federation; two unions; forty days without a decision. -/
def witness : Case :=
  { employer := .foundedByFederation, employsUnderContract := true, severalUnionsNoAgreement := true, daysSinceRequest := 40,
    establishedByEmployer := false, unionDisputesDecision := false, unionAskedMinistry := true, laterSpecialRegulation := false,
    specialLaw := false }

theorem collision (h : Determined [notOtherwiseProvided] witness) : Collide cantonalPower federalReserved witness := by
  refine ⟨⟨⟨h _ (List.mem_singleton.2 rfl), rfl, rfl, Or.inl ⟨by decide, rfl⟩, rfl⟩, ?_⟩,
    ⟨⟨by decide, Or.inl ⟨by decide, rfl⟩, rfl⟩, ?_⟩, .decides, rfl, ?_⟩
  · simp [cantonalPower, ended, witness]
  · simp [federalReserved, specialLaw, witness]
  · intro h'; cases h'

/-- Two unions work at a public institution founded by the Federation and seated in Livno, with no agreement between them. One asked the
employer for a decision, got none in forty days, and turns to the cantonal ministry. **If** the federal special law is no 'drugi zakon' in
čl. 1 of the cantonal law, the cantonal law lets that ministry decide; the federal law gives the decision to the federal ministry. -/
theorem conflict (h : Determined [notOtherwiseProvided] witness) : GenuineConflict cantonalPower federalReserved :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: at every other employer the two laws name the same ministry (ZR čl. 20 st. 7), and nothing collides. -/
theorem no_collision_at_other_employers (s : Case) (h : s.employer = .other) : ¬ Collide cantonalPower federalReserved s :=
  fun hc => hc.2.1.1.1 h

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal rule gives way and nothing collides. -/
theorem compatible_if_other_law (s : Case) (h : ¬ notOtherwiseProvided.Holds s) : ¬ Collide cantonalPower federalReserved s :=
  fun hc => h hc.1.1.1

/-- Control, the reading of K10 čl. 171 st. 2 not taken: after a special regulation that counts, nothing collides. -/
theorem no_collision_once_ended (s : Case) (h : s.laterSpecialRegulation = true) : ¬ Collide cantonalPower federalReserved s :=
  not_collide_of_defeated_left ⟨ended, by simp [cantonalPower], h⟩

end BihLaw.Findings.Bih1533
