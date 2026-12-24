import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0925: building in an urban area with a detailed plan: no urban planning consent need be asked for (HNK Zakon o prostornom uređenju čl. 51 st. 5) vs the consent enclosed with every request for a building permit (HNK Zakon o gradnji čl. 33 st. 2 tač. a, st. 3 tač. a)

Hercegovačko-neretvanski kanton: Zakon o prostornom uređenju (ZPU, Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14,
16/25) and Zakon o gradnji (ZG, 4/13, 16/25); the amending laws applied in `corpus/`, no official consolidations. None of the
provisions used here was amended. Formalized in MH-893.

* ZPU čl. 51 st. 5: 'Iznimno od odredbi stavka 1. ovoga članka, zahtjev za izdavanjem urbanističke suglasnosti ne mora se
  podnositi za građevinu koja se namjerava graditi u urbanim cjelinama gdje su donijeti detaljni planovi uređenja prostora iz
  članka 8. ovoga Zakona ali je investitor dužan od nadležnog tijela uprave odnosno službe pribaviti ovjeren izvadak iz plana i
  urbanističko-tehničke uvjete za gradnju na odnosnom zemljištu.'
* ZG čl. 33 st. 2: 'Zahtjevu za izdavanje odobrenja za gradnju prilaže se: a) urbanistička suglasnost izdana sukladno odredbama
  Zakona o prostornom uređenju HNŽ/K …'; st. 3 repeats item a) for 'individualnu stambenu gradnju do neto 200 m2'.
* ZG čl. 37 st. 5: the request is refused if it is not completed (tač. a).

**The collision.** The investor who uses ZPU čl. 51 st. 5 has a certified extract from the plan and the urban-technical conditions,
and no consent: a consent is issued only on a request (ZPU čl. 51 st. 1, čl. 60 st. 1). ZG čl. 33 asks for the consent.

**One rule in two items.** ZG čl. 33 st. 2 and st. 3 are two lists of enclosures, for two classes that together are every
request; the item on the consent is the same in both. It is written here as one norm, 'every request encloses the consent'. Taken
alone, st. 3 (own houses up to 200 m²) crosses ZPU čl. 51 st. 5, and *lex posterior* would settle that pair for the ZG
(`settled_for_house_item_alone`): the finding rests on reading the two items as one general rule.

**Priority.** Among the requests for a permit, ZPU čl. 51 st. 5 covers those in areas with a detailed plan, ZG čl. 33 all: the
earlier law is the special one, the later the general one, and no clause of either names the other.

**The situation type** holds requests for a permit for a new building only. Left out: buildings that need no permit (ZG čl. 30),
where ZG čl. 33 asks nothing (were they counted in the scope of ZPU čl. 51 st. 5, that rule would no longer be the narrower one, as
in `settled_for_house_item_alone`; the two rules are compared on the question both answer, what a request for a permit needs);
restoring a building damaged by a disaster (ZG čl. 41 st. 3, no consent); reconstruction (ZG čl. 64 st. 3, a list of its own).

**The reading that reconciles them** (`apart_if_imported`): 'izdana sukladno odredbama Zakona o prostornom uređenju' brings in ZPU
čl. 51 st. 5, so the consent is enclosed only where the ZPU asks for one. Not taken: the words qualify a consent that was issued;
the item has no 'ako je potrebna', which the same list writes where it means it (tač. g 'ako je potreban', tač. f 'u slučajevima iz
članka 28.', tač. i 'kada je posebnim zakonom izričito propisana ta obveza'); and ZG čl. 24 st. 2, 36 and 37 st. 5 tač. c check every
main design against the consent, with nothing in its place where there is none. It is the main doubt of the finding.
-/

namespace BihLaw.Findings.Bih0925

open BihLaw

/-- A request for a building permit for a new building in the canton. -/
structure Request where
  /-- 'u urbanim cjelinama' -/
  urbanUnit : Bool
  /-- 'gdje su donijeti detaljni planovi uređenja prostora iz članka 8.' (a regulation plan or an urban project) -/
  detailedPlan : Bool
  /-- a building of ZPU čl. 53 st. 2, for which the request goes to the Ministry (čl. 51 st. 2) -/
  ministryConsent : Bool
  /-- land acquired by auction or direct agreement, for which a consent in principle is obtained first (ZPU čl. 51 st. 3; added in
  the cross-check, MH-1193) -/
  landByAuction : Bool
  /-- 'individualna stambena gradnja do neto 200 m2, koja služi investitoru za vlastite potrebe' (ZG čl. 33 st. 3) -/
  ownHouse : Bool

/-- What the investor does. -/
structure Conduct where
  /-- asks for an urban planning consent -/
  asksForConsent : Bool
  /-- obtains the certified extract from the plan and the urban-technical conditions -/
  hasExtract : Bool
  /-- encloses an urban planning consent with the request for the permit -/
  enclosesConsent : Bool

/-- ZPU čl. 51 st. 5 (quoted above). Conditions encoded: a building in an urban unit where a detailed plan has been adopted; and,
since the paragraph departs from st. 1 only, not a building whose consent the Ministry issues (st. 2), nor one on land acquired
by auction or direct agreement (st. 3). Allowed: not asking for the
consent, the extract and the urban-technical conditions having been obtained. -/
def noRequestNeeded : Norm Request Conduct :=
  { source := { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
                gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article := "čl. 51 st. 5" }
    enacted := 20040616
    scope := fun r => r.urbanUnit = true ∧ r.detailedPlan = true ∧ r.ministryConsent = false ∧
      r.landByAuction = false
    deontic := .permission fun _ c => c.asksForConsent = false ∧ c.hasExtract = true }

def zgSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article := article }

/-- Enclosing a consent 'izdana sukladno odredbama Zakona o prostornom uređenju': it is issued on the investor's request (ZPU čl. 51
st. 1 'Zahtjev … podnosi investitor', čl. 60 st. 1), so the investor has asked for it. -/
def Encloses (c : Conduct) : Prop := c.enclosesConsent = true ∧ c.asksForConsent = true

/-- ZG čl. 33 st. 2 tač. a and st. 3 tač. a (quoted above), the one item of both lists. Conditions encoded: none beyond the situation
type, every request being under st. 2 or st. 3. Compliant: an urban planning consent is enclosed. -/
def encloseConsent : Norm Request Conduct :=
  { source := zgSource "čl. 33 st. 2 tač. a, st. 3 tač. a"
    enacted := 20130515
    scope := fun _ => True
    deontic := .duty fun _ c => Encloses c }

/-- A residential block on a parcel covered by a regulation plan. -/
def block : Request :=
  { urbanUnit := true, detailedPlan := true, ministryConsent := false, landByAuction := false, ownHouse := false }

/-- The same block where no detailed plan has been adopted. -/
def blockWithoutPlan : Request := { block with detailedPlan := false }

/-- The conduct ZPU čl. 51 st. 5 allows. -/
def extractOnly : Conduct := { asksForConsent := false, hasExtract := true, enclosesConsent := false }

theorem specialis : PrevailsBy .specialis noRequestNeeded encloseConsent :=
  ⟨rfl, rfl, fun _ _ => trivial, blockWithoutPlan, trivial, fun h => Bool.noConfusion h.2.1⟩

theorem posterior : PrevailsBy .posterior encloseConsent noRequestNeeded :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The two collide at every request ZPU čl. 51 st. 5 covers. -/
theorem collide (r : Request) (h : noRequestNeeded.scope r) : Collide noRequestNeeded encloseConsent r :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    extractOnly, ⟨rfl, rfl⟩, fun hc => Bool.noConfusion hc.2⟩

/-- The witness in words: an investor asks for a permit for a residential block in Mostar on a parcel covered by an adopted
regulation plan. ZPU čl. 51 st. 5 frees the investor from asking for an urban planning consent; the extract from the plan and the
urban-technical conditions are obtained and enclosed. ZG čl. 33 st. 2 tač. a requires the consent with the request. The earlier law is
the special one, the later the general one, so neither rule settles the pair. -/
theorem conflict : GenuineConflict noRequestNeeded encloseConsent :=
  ⟨block, collide block ⟨rfl, rfl, rfl, rfl⟩, unsettled_specialis_posterior specialis posterior⟩

/-- Control: where no detailed plan has been adopted nothing collides. -/
theorem apart_without_plan (r : Request) (h : r.detailedPlan = false) : ¬ Collide noRequestNeeded encloseConsent r := by
  intro ⟨ha, _⟩
  have hp := ha.1.2.1
  rw [h] at hp
  exact Bool.noConfusion hp

/-- The importing reading: ZG čl. 33 asks for the consent only where the ZPU does. -/
def encloseConsentImported : Norm Request Conduct :=
  { encloseConsent with
    exceptions := [{ source := noRequestNeeded.source, holds := noRequestNeeded.scope }] }

/-- On the importing reading nothing collides: the finding depends on not taking it. -/
theorem apart_if_imported (r : Request) : ¬ Collide noRequestNeeded encloseConsentImported r := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1

/-- ZG čl. 33 st. 3 tač. a taken alone, as a rule on own houses up to 200 m². -/
def houseItemAlone : Norm Request Conduct :=
  { encloseConsent with source := zgSource "čl. 33 st. 3 tač. a", scope := fun r => r.ownHouse = true }

/-- Taken alone, the house item crosses ZPU čl. 51 st. 5 (the block is no house), and the later law prevails: the finding rests on
reading the item of st. 2 and st. 3 as one rule for every request. -/
theorem settled_for_house_item_alone : Settled houseItemAlone noRequestNeeded := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 block ⟨rfl, rfl, rfl, rfl⟩ : false = true)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih0925
