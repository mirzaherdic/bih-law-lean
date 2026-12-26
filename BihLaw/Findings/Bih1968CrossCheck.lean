import BihLaw.Defeasible

/-!
# BIH-1968, cross-check (MH-1754)

Second formalization, written without reading `BihLaw.Findings.Bih1968` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1754 and the
texts in `corpus/`.

**Canton**, čl. 45 st. 1: "Posebnom odlukom vijeća, a na prijedlog načelnika, mogu se na mjesnu zajednicu prenijeti određeni stručni poslovi iz samoupravnog djelokruga jedinice lokalne samouprave, a
koji su od neposrednog interesa za prava i obaveze građana, kao što su: …". St. 2: the funds 'za obavljanje povjerenih poslova iz stava 1.' are secured in the municipal budget ('prenijeti' and 'povjeriti'
are one thing here). A transfer of such tasks without the mayor's proposal is outside what the article allows; no other article of the law allows it (čl. 15 is about institutions, companies and other
legal persons the municipality founded, and a general rule beside čl. 45).

**Federation**, čl. 30: "Odlukom vijeća jedinice lokalne samouprave može se svim ili pojedinim mjesnim zajednicama povjeriti obavljanje određenih poslova iz izvornog djelokruga lokalne samouprave, uz
osiguranje za to potrebnih sredstava." Two conditions: the council's decision and the funds. The mayor's power to propose decisions (federal čl. 15 st. 1, 'predlaže odluke i druge opće akte vijeću') is
not exclusive in its words and is not repeated in čl. 30.

**The reading.** The cantonal words 'a na prijedlog načelnika' are read as a condition of the transfer, as their place beside the council's decision shows. If they only described the usual course, the
council could act without a proposal and nothing would collide (`no_collision_if_proposal_optional`).

**Priority.** The norms belong to two legal orders and neither article gives way to the other. Federal čl. 58 st. 2 orders the cantons to align their laws, and st. 4 ends contrary provisions of
cantonal laws 'stupanjem na snagu ovog zakona' (7. 9. 2006). The cantonal law is later (in force 28. 5. 2011), so st. 4 did not end the article; it is no clause on later laws, and is not encoded.
Federal čl. 8 st. 2 keeps the municipality's own powers from being limited 'osim u slučajevima i u okvirima utvrđenim ustavom i zakonom'; it is no clause in favour of the canton either.
-/

namespace BihLaw.Findings.Bih1968CrossCheck

open BihLaw

/-- The cantonal law, as published (no amendment found). -/
def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- The federal framework law, 49/06 with 51/09 (which adds only the spent čl. 60a). -/
def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- A task the council considers giving to a local community. -/
structure Situation where
  /-- the municipality lies in Unsko-sanski kanton -/
  inCanton : Bool
  /-- the task is from the municipality's own scope (canton 'samoupravni djelokrug', federal 'izvorni djelokrug') -/
  ownScope : Bool
  /-- it is a professional task ('stručni poslovi', canton) -/
  professional : Bool
  /-- it is of direct interest for citizens' rights and obligations (canton) -/
  directInterest : Bool
  deriving Repr, DecidableEq

/-- What is done with the task. -/
structure Conduct where
  /-- the task is given to the local community -/
  entrusted : Bool
  /-- by a (special) decision of the council -/
  councilDecision : Bool
  /-- on the mayor's proposal -/
  mayorProposed : Bool
  /-- with the funds secured in the municipal budget -/
  fundsSecured : Bool
  deriving Repr, DecidableEq

/-- Canton čl. 45: such a task is transferred only by the council's special decision, on the mayor's proposal, with the funds in the budget. -/
def cantonal : Norm Situation Conduct :=
  { source := usk "čl. 45 st. 1"
    enacted := 20110528
    scope := fun s => s.inCanton = true ∧ s.ownScope = true ∧ s.professional = true ∧ s.directInterest = true
    deontic := .duty fun _ c => c.entrusted = true → c.councilDecision = true ∧ c.mayorProposed = true ∧ c.fundsSecured = true }

/-- Federal čl. 30: any task of the own scope may be entrusted by the council's decision with the funds secured. -/
def federal : Norm Situation Conduct :=
  { source := zpls "čl. 30"
    enacted := 20060907
    scope := fun s => s.ownScope = true
    deontic := .permission fun _ c => c.entrusted = true ∧ c.councilDecision = true ∧ c.fundsSecured = true }

/-- The keeping of certain records, an example of čl. 45 st. 1 ('vođenje određenih evidencija'), in a municipality of the canton. -/
def witness : Situation := { inCanton := true, ownScope := true, professional := true, directInterest := true }

/-- The council entrusts the task on a councillor's motion, without the mayor's proposal, with the funds secured: allowed by the federal article, not by the cantonal one. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨⟨rfl, by simp [federal]⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, by simp [cantonal]⟩, ?_⟩, unsettled_of_order_ne (by simp [cantonal, federal, usk, zpls]) (fun h => h) (fun h => h)⟩
  refine ⟨{ entrusted := true, councilDecision := true, mayorProposed := false, fundsSecured := true }, ⟨rfl, rfl, rfl⟩, fun h => ?_⟩
  exact absurd (h rfl).2.1 (by decide)

/-- The other reading of the cantonal words: the proposal is the usual course and no condition. -/
def cantonalProposalOptional : Norm Situation Conduct :=
  { cantonal with deontic := .duty fun _ c => c.entrusted = true → c.councilDecision = true ∧ c.fundsSecured = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_proposal_optional : ¬ GenuineConflict federal cantonalProposalOptional :=
  fun ⟨_, hc, _⟩ => hc.2.2.elim fun _ h => h.2 fun _ => h.1.2

end BihLaw.Findings.Bih1968CrossCheck
