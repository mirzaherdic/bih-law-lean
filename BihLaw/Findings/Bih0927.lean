import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0927: a construction-site settlement kept by special decision (HNK Zakon o prostornom uređenju čl. 58 st. 7) vs all temporary buildings of the preparatory works removed before the use permit (HNK Zakon o gradnji čl. 47 st. 8)

Hercegovačko-neretvanski kanton: Zakon o prostornom uređenju (ZPU, Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14,
16/25) and Zakon o gradnji (ZG, 4/13, 16/25); the amending laws applied in `corpus/`, no official consolidations. Neither provision
was amended. Formalized in MH-893.

* ZPU čl. 58 st. 7: 'Iznimno, privremene građevine (gradilišna naselja koja se podižu prilikom gradnje velikih i kompleksnih
  građevina) mogu se zadržati ako se uklapaju u buduće korištenje prostora, posebice izgrađena infrastruktura, o čemu će tijelo
  nadležno za uređenje prostora donijeti posebno rješenje.'
* ZG čl. 47 st. 8: 'Prije izdavanja uporabne dozvole sve privremene građevine izgrađene u okviru pripremnih radova, oprema gradilišta,
  … moraju biti uklonjeni, a zemljište … dovedeno u uredno stanje, u skladu sa uvjetima utvrđenim u urbanističkoj suglasnosti i
  odobrenju za gradnju.'
* ZG čl. 75 st. 1 tač. e: the inspector orders the removal of the temporary buildings not removed under čl. 47 st. 8.

**The same buildings.** A site settlement is a temporary building of both acts (ZPU čl. 58 st. 2 and ZG čl. 2 tač. 6: 'za potrebe
gradilišta'), and putting it up is part of the preparatory works (ZG čl. 2 tač. 9: 'izvođenje drugih radova za potrebe organiziranja
gradilišta'). So the situation type holds the temporary buildings of the preparatory works of a building for which the use permit is
to be issued, and ZG čl. 47 st. 8 covers them all ('sve').

**Priority.** ZPU čl. 58 st. 7 (2004) is the narrower rule, ZG čl. 47 st. 8 (2013) the later one; no clause names the other. 'Iznimno'
departs from the removal rules of its own article (st. 4–5).

**Open terms.** 'velikih i kompleksnih građevina' and 'uklapaju u buduće korištenje prostora' are left to the planning body, which
decides them by the special decision; the theorem takes both as determined for the witness.

**The reading that reconciles them** (`apart_if_no_longer_temporary`): a settlement kept by the decision is no longer temporary, so
ZG čl. 47 st. 8 does not reach it. Not taken: ZPU čl. 58 st. 7 itself speaks of keeping 'privremene građevine'; ZG čl. 47 st. 8 asks how
they were built ('izgrađene u okviru pripremnih radova'), not what they are to become; and where the ZG lets a building put up for a
time stay, it says so and asks for a permit (čl. 41 st. 2: 'Ako je potrebno da ta građevina ostane kao stalna za nju se mora naknadno
osigurati odobrenje za gradnju'). It is the main doubt of the finding.

The closing words of ZG čl. 47 st. 8 ('u skladu sa uvjetima utvrđenim u urbanističkoj suglasnosti …') do not help: they govern the state of
the land, and the consent for a temporary building itself carries the duty to remove it (ZPU čl. 58 st. 4).
-/

namespace BihLaw.Findings.Bih0927

open BihLaw

/-- A temporary building put up in the preparatory works of a building for which the use permit is to be issued. -/
structure Temporary where
  /-- it is a 'gradilišno naselje', its infrastructure included -/
  siteSettlement : Bool
  /-- the planning body has issued the 'posebno rješenje' that it may be kept -/
  decisionToKeep : Bool

/-- What happens to it before the use permit is issued. -/
inductive Conduct where
  | kept
  | removed
  deriving DecidableEq

def zpu : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article := "čl. 58 st. 7" }

/-- 'velikih i kompleksnih građevina' -/
def largeAndComplex : OpenTerm Temporary :=
  { term := "velikih i kompleksnih građevina"
    source := zpu
    decidedBy := "the body competent for spatial planning, by the special decision of čl. 58 st. 7"
    why := "neither act gives a size or a criterion for the building the site settlement serves" }

/-- 'uklapaju u buduće korištenje prostora' -/
def fitsFutureUse : OpenTerm Temporary :=
  { term := "uklapaju u buduće korištenje prostora"
    source := zpu
    decidedBy := "the body competent for spatial planning, by the special decision of čl. 58 st. 7"
    why := "whether a settlement fits the future use of the area is that body's assessment of the plan and the place" }

/-- ZPU čl. 58 st. 7 (quoted above). Conditions encoded: a site settlement; put up for a large and complex building (open term); it fits
the future use of the area (open term); the special decision has been issued. Allowed: keeping it. -/
def mayKeep : Norm Temporary Conduct :=
  { source := zpu
    enacted := 20040616
    scope := fun t => t.siteSettlement = true ∧ largeAndComplex.Holds t ∧ fitsFutureUse.Holds t ∧ t.decisionToKeep = true
    deontic := .permission fun _ c => c = .kept }

/-- ZG čl. 47 st. 8 (quoted above). Conditions encoded: none beyond the situation type ('sve privremene građevine izgrađene u okviru
pripremnih radova'). Compliant: it is removed before the use permit is issued. -/
def mustRemove : Norm Temporary Conduct :=
  { source := { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
                gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article := "čl. 47 st. 8" }
    enacted := 20130515
    scope := fun _ => True
    deontic := .duty fun _ c => c = .removed }

/-- The site settlement of a hydropower plant, which the planning body has decided may be kept. -/
def settlement : Temporary := { siteSettlement := true, decisionToKeep := true }

/-- A store for building material on the site. -/
def materialStore : Temporary := { siteSettlement := false, decisionToKeep := false }

theorem specialis : PrevailsBy .specialis mayKeep mustRemove :=
  ⟨rfl, rfl, fun _ _ => trivial, materialStore, trivial, fun h => Bool.noConfusion h.1⟩

theorem posterior : PrevailsBy .posterior mustRemove mayKeep :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The two collide wherever ZPU čl. 58 st. 7 lets a settlement be kept. -/
theorem collide (t : Temporary) (h : mayKeep.scope t) : Collide mayKeep mustRemove t :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    .kept, rfl, fun hc => Conduct.noConfusion hc⟩

/-- The witness in words: for the building of a hydropower plant the investor put up a site settlement with roads and a water supply. The
planning body decided under ZPU čl. 58 st. 7 that it fits the future use of the area and may be kept. The plant is finished and the use
permit is to be issued; ZG čl. 47 st. 8 requires all temporary buildings of the preparatory works to be removed first. The earlier law is
the special one, the later the general one. -/
theorem conflict (h : Determined [largeAndComplex, fitsFutureUse] settlement) : GenuineConflict mayKeep mustRemove :=
  ⟨settlement,
    collide settlement ⟨rfl, h _ (List.Mem.head _), h _ (List.Mem.tail _ (List.Mem.head _)), rfl⟩,
    unsettled_specialis_posterior specialis posterior⟩

/-- Control: without the special decision nothing collides, and the settlement must go. -/
theorem apart_without_decision (t : Temporary) (h : t.decisionToKeep = false) : ¬ Collide mayKeep mustRemove t := by
  intro ⟨ha, _⟩
  have hd := ha.1.2.2.2
  rw [h] at hd
  exact Bool.noConfusion hd

/-- The reading not taken: a building kept by the special decision is no longer temporary. -/
def mustRemoveStillTemporary : Norm Temporary Conduct :=
  { mustRemove with exceptions := [{ source := zpu, holds := fun t => t.decisionToKeep = true }] }

theorem apart_if_no_longer_temporary (t : Temporary) : ¬ Collide mayKeep mustRemoveStillTemporary t := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton_self _) ha.1.2.2.2

end BihLaw.Findings.Bih0927
