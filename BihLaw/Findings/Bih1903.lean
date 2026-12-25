import BihLaw.Defeasible

/-!
# BIH-1903: request for the personal number of a foreigner with permanent residence: by the body that decided on the status, the Service (state Zakon o jedinstvenom matičnom broju čl. 32 st. 1, Zakon o strancima čl. 87 st. 1) vs by the cantonal or entity interior authority or Brčko's (rulebook 39/02 čl. 3 st. 1)

Proved in MH-1392. State Zakon o jedinstvenom matičnom broju (ZJMB; Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15), Zakon o strancima (ZS; 88/15, 34/21,
63/23), Pravilnik o načinu određivanja jedinstvenog matičnog broja stranim državljanima (39/02, 2/09; IDDEEA's copy, not compared with the gazette's pages).

* ZJMB čl. 30 st. 1 tač. 1: a foreigner with 'odobren stalni boravak u BiH' gets a number. Čl. 32 st. 1, 2: 'JMB za strane državljane se dodjeljuje na zahtjev organa koji
  je utvrdio status stranog državljanina …'; that body 'dužan je da … podnese zahtjev'.
* ZS čl. 87 st. 1: 'O zahtjevu za odobrenje stalnog boravka odlučuje nadležna organizaciona jedinica Službe'.
* Rulebook čl. 3 st. 1: the ministry assigns the number 'na zahtjev nadležnog kantonalnog ministarstva unutrašnjih poslova Federacije Bosne i Hercegovine, centra javne
  bezbjednosti Ministarstva unutarnjih poslova Republike Srpske i nadležnog organa koji funkcionalno djeluje kao državna institucija u Brčko Distriktu … (u
  daljnjem tekstu: nadležni organi) na čijem području strani državljanin ima priznati status iz točke 1. članka 2.' St. 2: the request 'podnosi nadležni organ
  koji je taj status odredio.'

**The readings it rests on.**
1. *St. 2 does not bring in the Service.* 'Nadležni organ' is the term st. 1 defines, and the definition lists interior authorities only. Where one of them decided on the
   status, law and rulebook name the same body (`agree_when_listed_body_decided`); the rulebook presupposes that case. Read as pointing to whoever decides today,
   st. 2 would agree with the law (`no_clash_if_competence_followed`).
2. *One body files.* The number is assigned on one request: ZJMB čl. 32 st. 5 speaks of 'organu koji je podnio zahtjev', the rulebook čl. 4 st. 2, 3 of the competent body
   that is told the number and tells the foreigner. A second request by a body that did not decide on the status is provided for by neither act.
3. *The rulebook still applies.* No act repealing it was found; 2/09 changed the names of acts and of the ministry in it and left čl. 3 st. 1's list alone.

Refugees and stateless persons (ZJMB čl. 30 st. 1 tač. 2, 3) and children are outside the rulebook's st. 1, which names only the status of čl. 2 tač. 1.
-/

namespace BihLaw.Findings.Bih1903

open BihLaw

/-- Bodies that may have decided on the status or may file the request. -/
inductive Body where
  /-- Služba za poslove sa strancima -/
  | foreignersService
  | cantonalInterior
  | rsSecurityCentre
  | brckoAuthority
  deriving DecidableEq, Repr

/-- The 'nadležni organi' of the rulebook's čl. 3 st. 1. -/
def Body.listed : Body → Bool
  | .foreignersService => false
  | _ => true

/-- The status of ZJMB čl. 30 st. 1. -/
inductive Status where
  | permanentResidence
  | refugee
  | stateless
  deriving DecidableEq, Repr

/-- A foreigner whose status has been decided and who has no personal number yet. -/
structure Foreigner where
  status : Status
  /-- the body that decided on the status -/
  decidedBy : Body
  deriving DecidableEq, Repr

/-- Conduct: the body on whose request the ministry assigns the number. -/
structure Assignment where
  requestedBy : Body
  deriving DecidableEq, Repr

/-- ZJMB čl. 32 st. 1, 2 with čl. 30 st. 1 (quoted above). Condition: one of the three statuses (every situation). The request comes from the body that decided on it. -/
def law : Norm Foreigner Assignment :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
        gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article := "čl. 32 st. 1" }
    enacted := 20020328
    scope := fun _ => True
    deontic := .duty fun f a => a.requestedBy = f.decidedBy }

/-- Rulebook čl. 3 st. 1 (quoted above). Condition: permanent residence ('status iz točke 1. članka 2.'). The request comes from one of the listed authorities. -/
def rulebook : Norm Foreigner Assignment :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu određivanja jedinstvenog matičnog broja stranim državljanima",
        gazette := "Službeni glasnik BiH 39/02, 2/09", article := "čl. 3 st. 1" }
    enacted := 20021224
    scope := fun f => f.status = .permanentResidence
    deontic := .duty fun _ a => a.requestedBy.listed = true }

/-- The body that decides on permanent residence today: ZS čl. 87 st. 1 (quoted above). -/
def decidesPermanentResidence : Body := .foreignersService

/-- Witness: the Service has granted a foreigner permanent residence. The law has the number assigned on the Service's request, the rulebook on that of an interior
authority, which the Service is not. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨⟨.permanentResidence, decidesPermanentResidence⟩,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, fun a h => by
      have h1 : a.requestedBy = .foreignersService := h.1
      have h2 : a.requestedBy.listed = true := h.2
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

/-- Control: where a listed authority decided on the status, its request meets both provisions. -/
theorem agree_when_listed_body_decided (f : Foreigner) (hf : f.decidedBy.listed = true) : ¬ Collide law rulebook f :=
  fun ⟨_, _, h⟩ => h ⟨f.decidedBy⟩ ⟨rfl, hf⟩

/-- The reading **not** taken: st. 2 ('koji je taj status odredio') names whichever body decides on the status at the time. -/
def rulebookFollowsCompetence : Norm Foreigner Assignment :=
  { rulebook with deontic := .duty fun f a => a.requestedBy = f.decidedBy }

theorem no_clash_if_competence_followed (f : Foreigner) : ¬ Collide law rulebookFollowsCompetence f :=
  fun ⟨_, _, h⟩ => h ⟨f.decidedBy⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1903
