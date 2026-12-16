import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0125: reliance on a third party in a high-risk country: allowed for the obliged entity's own subsidiary only if it applies equivalent measures and is supervised by local authorities (AML law čl. 23 st. 2) vs allowed for its own branches and subsidiaries there if they follow group policies, 'izuzetno od' st. 3 (čl. 23 st. 5): rejected

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24). Read
with the Pravilnik o provođenju Zakona … (Službeni glasnik BiH 8/26). Examined in MH-338.

The texts. 'U smislu ovog zakona, treća lica su obveznici, navedeni u članu 5. tač. a), b), c), f) i r) ovog
zakona, njihove organizacije, udruženja ili druge institucije ili lica koja se nalaze u državi ili drugoj
zemlji: a) koji primjenjuju zahtjeve identifikacije i praćenja klijenta i zahtjeve na vođenju evidencije koji
su isti ili strožiji u odnosu na zahtjeve koji su u primjeni u BiH; b) čiju usklađenost poslovanja sa
zahtjevima sprečavanja pranja novca i finansiranja terorističkih aktivnosti nadziru redovno i kontinuirano
nadležni organi u zemljama sjedišta, …' (čl. 23 st. 1). 'Obveznicima iz stava (1) ovog člana Zakona nije
dopušteno da se oslanjaju na treća lica sa sjedištem u visokorizičnim zemljama iz člana 86. stav (1) tačka a),
izuzev ako je treće lice podružnica, društvo kćeri u većinskom vlasništvu obveznika, pri čemu se u potpunosti
treće lice pridržava politika i postupaka unutar grupe, tako da: a) [the same as st. 1 tač. a] b) [the same
as st. 1 tač. b]' (st. 2). 'Treća lica navedena u stavu (1) ovog člana neće uključivati pružaoce usluga
vanjskog izvora.' (st. 3). 'Izuzetno od odredbi stava (3), obveznik može povjeriti obavljanje poslova trećeg
lica vlastitim filijalama i podružnicama koje se nalaze u zemljama iz člana 86. stav (1) tačka a) ovog zakona
pod uslovom da se u potpunosti pridržavaju politika i postupaka grupe.' (st. 5). 'Obveznik je dužan prethodno
provjeriti da li treće lice kojem će povjeriti provođenje mjera identifikacije i praćenja klijenta ispunjava
uslove propisane ovim zakonom.' (čl. 24 st. 2). Pravilnik čl. 19 st. 2: 'Obveznici mjere identifikacije mogu
povjeriti samo trećim licima za koja su se uvjerili da primjenjuju mjere identifikacije i praćenja koje su
istovjetne ili strožije … i da su predmet adekvatnog nadzora primjene ovih mjera.'

Why rejected.
* St. 1 defines who third parties are 'u smislu ovog zakona': only persons that apply equivalent measures
  (tač. a) and whose compliance the competent authorities of their seat supervise (tač. b). St. 5 lets the
  obliged entity entrust 'obavljanje poslova trećeg lica', the tasks of a third party, to its own branches and
  subsidiaries; whoever performs them is a third party in the law's sense, and the obliged entity must check
  beforehand that it meets the law's conditions (čl. 24 st. 2; the Pravilnik, čl. 19 st. 2, repeats both
  conditions). St. 5 lifts only st. 3 (an own branch or subsidiary that is an outsourcing provider is not
  thereby excluded), as its 'Izuzetno od odredbi stava (3)' says; it does not lift st. 1.
* Read so, st. 5 reaches an own branch or majority-owned subsidiary in a high-risk country that follows the
  group's policies, applies equivalent measures and is supervised in its country: exactly the case st. 2's
  exception allows. The two never govern the same situation (`compatible`). 'Vlastitim … podružnicama' (its
  own subsidiaries) is read as st. 2's 'društvo kćeri u većinskom vlasništvu obveznika'; a company the
  obliged entity only partly owns is not its own.
* The finding's reading, st. 5's sole condition being the group's policies, would collide with st. 2 for a
  subsidiary nobody supervises locally (`literal_collides`), and the collision would be genuine: the scopes
  cross and st. 5's express clause names st. 3, not st. 2 (`literal_genuine`). That reading ignores the
  definition in st. 1.
-/

namespace BihLaw.Findings.Bih0125

/-- How the person relied on is related to the obliged entity. -/
inductive Relation where
  /-- Its own branch, or a subsidiary in its majority ownership (st. 2 'podružnica, društvo kćeri u
  većinskom vlasništvu obveznika'; st. 5 'vlastitim filijalama i podružnicama'). -/
  | ownBranchOrSubsidiary
  /-- Any other person. -/
  | other
  deriving Repr, DecidableEq

/-- A person an obliged entity of čl. 23 st. 1 (a bank, for instance) considers relying on for the
identification and monitoring of a client. -/
structure Person where
  /-- Its seat is in a country on the list of čl. 86 st. 1 tač. a. -/
  highRiskSeat : Bool
  relation : Relation
  /-- It fully follows the group's policies and procedures. -/
  groupPolicies : Bool
  /-- It applies identification, monitoring and record-keeping requirements equal to or stricter than those
  applied in BiH (st. 1 tač. a, st. 2 tač. a). -/
  equivalentMeasures : Bool
  /-- The competent authorities of its seat supervise its AML compliance regularly and continuously (st. 1
  tač. b, st. 2 tač. b). -/
  locallySupervised : Bool
  deriving Repr

/-- Conduct: whether the obliged entity relies on the person (entrusts it with a third party's tasks). -/
abbrev Relies := Bool

def amlSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

/-- St. 2's exception (written in the same sentence, so part of its conditions). -/
def st2Exception (p : Person) : Prop :=
  p.relation = .ownBranchOrSubsidiary ∧ p.groupPolicies = true ∧ p.equivalentMeasures = true ∧
    p.locallySupervised = true

/-- Čl. 23 st. 2: "Obveznicima iz stava (1) ovog člana Zakona nije dopušteno da se oslanjaju na treća lica sa
sjedištem u visokorizičnim zemljama iz člana 86. stav (1) tačka a), izuzev ako je treće lice podružnica,
društvo kćeri u većinskom vlasništvu obveznika, pri čemu se u potpunosti treće lice pridržava politika i
postupaka unutar grupe, tako da: a) … b) …".

Conditions encoded: seat in a high-risk country and not the exception. Compliant: no reliance. -/
def noHighRisk : Norm Person Relies :=
  { source := amlSource "čl. 23 st. 2"
    scope := fun p => p.highRiskSeat = true ∧ ¬ st2Exception p
    deontic := .duty fun _ c => c = false }

/-- Čl. 23 st. 5 read with st. 1: "Izuzetno od odredbi stava (3), obveznik može povjeriti obavljanje poslova
trećeg lica vlastitim filijalama i podružnicama koje se nalaze u zemljama iz člana 86. stav (1) tačka a) ovog
zakona pod uslovom da se u potpunosti pridržavaju politika i postupaka grupe."

Conditions encoded: an own branch or subsidiary in a high-risk country following the group's policies, and,
as performing a third party's tasks, a third party in the sense of st. 1 (tač. a and b). Allowed: reliance. -/
def entrustOwn : Norm Person Relies :=
  { source := amlSource "čl. 23 st. 5, st. 1"
    scope := fun p => p.highRiskSeat = true ∧ p.relation = .ownBranchOrSubsidiary ∧
      p.groupPolicies = true ∧ p.equivalentMeasures = true ∧ p.locallySupervised = true
    deontic := .permission fun _ c => c = true }

/-- Why rejected: wherever st. 5 (read with st. 1) allows reliance, st. 2's exception holds, so st. 2 does
not forbid it. -/
theorem compatible (p : Person) : ¬ Collide entrustOwn noHighRisk p := by
  intro ⟨⟨⟨_, hr, hg, he, hs⟩, _⟩, ⟨⟨_, hx⟩, _⟩, _⟩
  exact hx ⟨hr, hg, he, hs⟩

/-- The reading not taken: st. 5 with the group's policies as its sole condition. -/
def entrustOwnLiteral : Norm Person Relies :=
  { source := amlSource "čl. 23 st. 5"
    scope := fun p => p.highRiskSeat = true ∧ p.relation = .ownBranchOrSubsidiary ∧ p.groupPolicies = true
    deontic := .permission fun _ c => c = true }

/-- The finding's case: a subsidiary in a high-risk country that follows the group's policies and applies
equivalent measures, but which no local authority supervises. -/
def unsupervisedSubsidiary : Person :=
  { highRiskSeat := true, relation := .ownBranchOrSubsidiary, groupPolicies := true,
    equivalentMeasures := true, locallySupervised := false }

/-- A supervised subsidiary (for the comparison of scopes). -/
def supervisedSubsidiary : Person := { unsupervisedSubsidiary with locallySupervised := true }

/-- An unrelated person in a high-risk country (for the comparison of scopes). -/
def unrelated : Person := { unsupervisedSubsidiary with relation := .other }

theorem literal_collides : Collide entrustOwnLiteral noHighRisk unsupervisedSubsidiary :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h.2.2.2⟩,
    ⟨true, rfl, fun e => Bool.noConfusion e⟩⟩

/-- On that reading the collision would be genuine: one act, the scopes cross, and st. 5's express clause
names st. 3, not st. 2. -/
theorem literal_genuine : GenuineConflict entrustOwnLiteral noHighRisk :=
  ⟨unsupervisedSubsidiary, literal_collides,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := supervisedSubsidiary) ⟨rfl, rfl, rfl⟩
        (fun h => h.2 ⟨rfl, rfl, rfl, rfl⟩))
      (not_moreSpecific_of (t := unrelated) ⟨rfl, fun h => Relation.noConfusion h.1⟩
        (fun h => Relation.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0125
