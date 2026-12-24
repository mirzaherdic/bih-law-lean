import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0817: the location permit for a Ministry building in several municipalities: the municipal service that received the request (čl. 50 st. 2) and the Ministry (čl. 50 st. 3 tač. a)

Županija Zapadnohercegovačka, Zakon o prostornom uređenju (ZPU) and Zakon o građenju (ZG), both Narodne novine Županije
Zapadnohercegovačke 7/24, 23/25 (the amending laws applied in `corpus/`, no official consolidated text). ZPU čl. 50 is
text of 23/25, in force 29. 10. 2025. Formalized in MH-810; the shape of BIH-0547 (USK).

* ZPU čl. 50 st. 1: "Lokacijsku dozvolu izdaje gradska odnosno općinska služba uprave nadležna za poslove prostornog
  uređenja na čijem se području planira zahvat u prostoru (u daljnjem tekstu: nadležna gradska odnosno općinska služba),
  ako ovim ili posebnim zakonom nije drugačije određeno."
* st. 2: "Lokacijsku dozvolu za zahvate u prostoru koji se planiraju izvesti na području više općina izdaje nadležna
  gradska odnosno općinska služba, kojoj je podnesen zahtjev za izdavanje lokacijske dozvole, u suglasnosti s nadležnim
  službama ostalih jedinica lokalne samouprave na području kojih se planira zahvat u prostoru."
* st. 3: "Iznimno od stavka (1) ovog članka Ministarstvo, po pribavljenom mišljenju nadležne gradske odnosno općinske
  službe, izdaje lokacijsku dozvolu: a) za objekte za koje građevnu dozvolu izdaje Ministarstvo, …"
* st. 5: "Za pojedinačne zahvate u prostoru iz stavka (3) ovog članka Ministarstvo može prenijeti nadležnost za izdavanje
  lokacijske dozvole nadležnoj gradskoj odnosno općinskoj službi."
* ZG čl. 47 st. 1: "Ministarstvo izdaje građevnu dozvolu za sljedeće građevine a) … 1) regionalnu cestu … b) … 2)
  dalekovod od 35 do 220 kV …"

**The collision.** A regional road is planned through two municipalities. St. 2 has the service that received the request
issue the location permit; st. 3 tač. a has the Ministry issue it. Each names the one body that issues the one permit, so
no conduct honours both.

**Exceptions.** St. 3 is an exception from st. 1 only ("Iznimno od stavka (1)"); st. 2 names none. St. 5 is written as an
`Exception` of st. 3: once the Ministry has transferred its competence for the intervention, it no longer issues the permit.

**Priority.** One act, no clause between st. 2 and st. 3, and crossing conditions: a gas pipeline within one municipality is
under st. 3 only, a local road over a municipal boundary under st. 2 only.

**Readings not taken**, each of which removes the collision by a condition the text does not write:
* st. 3 reaches st. 2 too, because st. 2 speaks of the "nadležna gradska odnosno općinska služba" that st. 1 defines
  (`apart_if_st3_excepts_st2`);
* "za koje građevnu dozvolu izdaje Ministarstvo" leaves out buildings over several municipalities, because ZG čl. 46 st. 2
  gives their building permit to the service "koja je izdala lokacijsku dozvolu" (`apart_if_zg46_2_governs`). That rule
  presupposes that a municipal service issued the location permit, which is the question here; ZG čl. 47 st. 1 gives the
  listed buildings to the Ministry without that limit, and ZG čl. 46 st. 3 repeats the same exception from st. 1 only.

Not modelled: mining and geological works (st. 3 tač. b) and buildings whose building permit the Federal Ministry issues
(ZG čl. 47 st. 3); no request of either kind is in the situation type.
-/

namespace BihLaw.Findings.Bih0817

open BihLaw

/-- A request for a location permit for an intervention in space in the county. -/
structure Request where
  /-- "na području više općina" (čl. 50 st. 2) -/
  severalMunicipalities : Bool
  /-- a building "za koje građevnu dozvolu izdaje Ministarstvo" (čl. 50 st. 3 tač. a): of the list in ZG čl. 47, the
  Ministry not having transferred its building permit (ZG čl. 46 st. 4; made explicit in the cross-check, MH-1141) -/
  ministryBuilding : Bool
  /-- the Ministry transferred its competence for this intervention (čl. 50 st. 5) -/
  transferred : Bool

/-- The body that issues the location permit. -/
inductive Body where
  /-- the city or municipal service "kojoj je podnesen zahtjev" -/
  | serviceOfRequest
  | ministry
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- čl. 50 st. 2 (quoted above). Conditions encoded: the intervention is planned in the area of several municipalities. The
agreement of the other services is a step before the permit, not a condition of the rule. Compliant: the service that
received the request issues the permit. -/
def byService : Norm Request Body :=
  { source := src "čl. 50 st. 2",
    enacted := 20251029,
    scope := fun r => r.severalMunicipalities = true,
    deontic := .duty fun _ b => b = .serviceOfRequest }

/-- čl. 50 st. 3 tač. a (quoted above). Conditions encoded: a building whose building permit the Ministry issues. Exception:
st. 5, the competence transferred. The opinion of the municipal service is a step before the permit. Compliant: the
Ministry issues the permit. -/
def byMinistry : Norm Request Body :=
  { source := src "čl. 50 st. 3 tač. a",
    enacted := 20251029,
    scope := fun r => r.ministryBuilding = true,
    exceptions := [{ source := src "čl. 50 st. 5", holds := fun r => r.transferred = true }],
    deontic := .duty fun _ b => b = .ministry }

/-- A regional road through Široki Brijeg and Ljubuški. -/
def regionalRoad : Request := { severalMunicipalities := true, ministryBuilding := true, transferred := false }

/-- A local road over a municipal boundary. -/
def localRoad : Request := { severalMunicipalities := true, ministryBuilding := false, transferred := false }

/-- A regional gas pipeline within one municipality. -/
def pipeline : Request := { severalMunicipalities := false, ministryBuilding := true, transferred := false }

theorem collide : Collide byService byMinistry regionalRoad := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, fun b ⟨h1, h2⟩ => ?_⟩
  · intro e he
    simp [byMinistry] at he
    subst he
    exact Bool.noConfusion
  · have e : Body.serviceOfRequest = Body.ministry := h1.symm.trans h2
    exact Body.noConfusion e

/-- The witness in words: an investor files with the Široki Brijeg service a request for the location permit for a regional
road through Široki Brijeg and Ljubuški; the Ministry has transferred nothing. St. 2 governs it (several municipalities) and
has the Široki Brijeg service issue the permit; st. 3 tač. a governs it too (ZG čl. 47 st. 1 tač. a, a regional road) and
has the Ministry issue it. One act, crossing conditions, no clause on priority between the two. -/
theorem conflict : GenuineConflict byService byMinistry :=
  ⟨regionalRoad, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := localRoad) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := pipeline) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: once the Ministry has transferred its competence (st. 5), nothing collides. -/
theorem apart_if_transferred (r : Request) (h : r.transferred = true) : ¬ Collide byService byMinistry r :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton_self _, h⟩

/-- The reading not taken on which st. 3 is an exception from st. 2 too. -/
def byServiceExcepted : Norm Request Body :=
  { byService with
    exceptions := [{ source := src "čl. 50 st. 3 tač. a", holds := fun r => r.ministryBuilding = true }] }

theorem apart_if_st3_excepts_st2 (r : Request) : ¬ Collide byServiceExcepted byMinistry r := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_singleton_self _) hb.1

/-- The reading not taken on which the Ministry issues no building permit for a building over several municipalities (ZG
čl. 46 st. 2), so that tač. a does not reach it. -/
def byMinistryOneMunicipality : Norm Request Body :=
  { byMinistry with scope := fun r => r.ministryBuilding = true ∧ r.severalMunicipalities = false }

theorem apart_if_zg46_2_governs (r : Request) : ¬ Collide byService byMinistryOneMunicipality r := by
  intro ⟨ha, hb, _⟩
  have h1 : r.severalMunicipalities = true := ha.1
  have h2 : r.severalMunicipalities = false := hb.1.2
  rw [h1] at h2
  exact Bool.noConfusion h2

end BihLaw.Findings.Bih0817
