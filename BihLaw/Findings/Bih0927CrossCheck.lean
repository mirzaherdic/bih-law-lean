import BihLaw.Defeasible

/-!
# BIH-0927, cross-check (MH-1193)

Second formalization, written without reading `BihLaw.Findings.Bih0927` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1193 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-prostornom-uredjenju/` (ZPU: Narodne novine Hercegovačko-neretvanske
županije 4/04, 4/14, 16/25) and `…/zakon-o-gradnji/` (ZG: 4/13, 16/25).

**The texts.**

* ZPU čl. 58 st. 7: "Iznimno, privremene građevine (gradilišna naselja koja se podižu prilikom gradnje velikih i kompleksnih
  građevina) mogu se zadržati ako se uklapaju u buduće korištenje prostora, posebice izgrađena infrastruktura, o čemu će tijelo
  nadležno za uređenje prostora donijeti posebno rješenje." It departs from st. 4, by which the investor must remove a temporary
  building when its term expires. St. 2: a temporary building is one put up "za potrebe gradilišta i/ili za primjenu odgovarajuće
  tehnologije građenja".
* ZG čl. 47 st. 8: "Prije izdavanja uporabne dozvole sve privremene građevine izgrađene u okviru pripremnih radova, oprema
  gradilišta, … moraju biti uklonjeni, a zemljište na području gradilišta … dovedeno u uredno stanje, u skladu sa uvjetima
  utvrđenim u urbanističkoj suglasnosti i odobrenju za gradnju."
* ZG čl. 2 tač. 6: a temporary building is one for the site, for the building technology, or for fairs and events; tač. 9: preparatory
  works include works "za potrebe organiziranja gradilišta i omogućavanja primjene odgovarajuće tehologije gradnje".
* ZG čl. 75 st. 1 tač. e: the inspector orders the removal of temporary buildings not removed under čl. 47 st. 8.

**Readings.**

* A site settlement is put up to organise the site, so it is built 'u okviru pripremnih radova' (ZG čl. 2 tač. 9), with or without
  the separate permit of ZG čl. 43 st. 2.
* 'Zadržati … u buduće korištenje prostora' means keeping it after the building works, so also when the use permit is issued.
* 'U skladu sa uvjetima utvrđenim u urbanističkoj suglasnosti …' says how the land is put in order; it does not
  make the removal optional. The decision of čl. 58 st. 7 is a separate one ('posebno rješenje'), and the consent itself orders removal
  (ZPU čl. 58 st. 4). So it is not a `yields` clause.
* The decision does not take the settlement out of čl. 47 st. 8: that paragraph looks at how the buildings were built ('izgrađene u
  okviru pripremnih radova'). Where the ZG lets a provisional building become permanent it says so and asks for a permit (čl. 41 st. 2).
* 'Velike i kompleksne građevine' and 'uklapaju u buduće korištenje prostora' are open terms, for the spatial-planning body.

**Priority.** The ZPU is in force from 16. 6. 2004, the ZG from 15. 5. 2013: an earlier special permission against a later general
duty. ZG čl. 90 ends only the earlier Zakon o gradnji (5/04), and the ZPU was amended after it with čl. 58 st. 7 left in place.
-/

namespace BihLaw.Findings.Bih0927CrossCheck

open BihLaw

/-- What a temporary building was put up for (ZPU čl. 58 st. 2 and 3; ZG čl. 2 tač. 6). -/
inductive Purpose where
  /-- needs of the site: a settlement for its workers -/
  | siteSettlement
  /-- needs of the site: any other building (a store, a hut) -/
  | otherSiteBuilding
  /-- the technology of building -/
  | technology
  /-- fairs, public events -/
  | event
  deriving DecidableEq, Repr

/-- A temporary building, and the building at whose construction it was put up, for which the use permit is to be issued. -/
structure Situation where
  purpose : Purpose
  /-- the spatial-planning body has adopted the 'posebno rješenje' on keeping it -/
  specialDecision : Bool
  deriving DecidableEq, Repr

/-- What the investor does with the temporary building by the time the use permit is issued. -/
inductive Conduct where
  | removed
  | kept
  deriving DecidableEq, Repr

def zpu : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article := "čl. 58 st. 7" }

def zg : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article := "čl. 47 st. 8" }

def largeAndComplex : OpenTerm Situation where
  term := "velikih i kompleksnih građevina"
  source := zpu
  decidedBy := "tijelo nadležno za uređenje prostora"
  why := "The act gives no size or measure of complexity."

def fitsFutureUse : OpenTerm Situation where
  term := "ako se uklapaju u buduće korištenje prostora"
  source := zpu
  decidedBy := "tijelo nadležno za uređenje prostora"
  why := "The fit with the future use of the area is assessed case by case, in the special decision."

/-- ZPU čl. 58 st. 7: a site settlement put up for a large and complex building may be kept if it fits the future use of the
area and the body has so decided. -/
def mayKeep : Norm Situation Conduct where
  source := zpu
  enacted := 20040616
  scope s := s.purpose = .siteSettlement ∧ largeAndComplex.Holds s ∧ fitsFutureUse.Holds s ∧ s.specialDecision = true
  deontic := .permission fun _ c => c = .kept

/-- ZG čl. 47 st. 8: 'sve privremene građevine izgrađene u okviru pripremnih radova', that is those for the site or the
technology of building (čl. 2 tač. 9), are removed before the use permit. -/
def mustRemove : Norm Situation Conduct where
  source := zg
  enacted := 20130515
  scope s := s.purpose = .siteSettlement ∨ s.purpose = .otherSiteBuilding ∨ s.purpose = .technology
  deontic := .duty fun _ c => c = .removed

/-- The permission is strictly narrower: a store on the site falls only under the duty. -/
theorem special : PrevailsBy .specialis mayKeep mustRemove := by
  refine ⟨rfl, rfl, fun _ h => Or.inl h.1, ⟨.otherSiteBuilding, false⟩, Or.inr (Or.inl rfl), ?_⟩
  intro h
  cases h.1

/-- The Zakon o gradnji is the later act. -/
theorem later : PrevailsBy .posterior mustRemove mayKeep :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The workers' settlement of a large building, with the decision that it stays. -/
def damSettlement : Situation := { purpose := .siteSettlement, specialDecision := true }

/-- **Witness**: the workers' settlement at the site of a large hydropower plant, which the spatial-planning body has decided to
keep because it fits the future use of the area. ZPU čl. 58 st. 7 allows keeping it; ZG čl. 47 st. 8 requires all temporary
buildings of the preparatory works to be gone before the use permit is issued. Both hold if the body has determined the two open
terms so. The earlier norm is the special one and the later norm the general one, so neither settles the other. -/
theorem conflict (h : Determined [largeAndComplex, fitsFutureUse] damSettlement) : GenuineConflict mayKeep mustRemove := by
  refine ⟨damSettlement, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (by simp), h _ (by simp), rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inl rfl), .kept, rfl, ?_⟩, unsettled_specialis_posterior special later⟩
  intro hc
  cases hc

/-- Control: without the special decision nothing collides, and the settlement is removed under both laws. -/
theorem no_collision_without_decision {s : Situation} (h : s.specialDecision = false) : ¬ Collide mayKeep mustRemove s := by
  intro hc
  have h2 := hc.1.1.2.2.2
  rw [h] at h2
  cases h2

end BihLaw.Findings.Bih0927CrossCheck
