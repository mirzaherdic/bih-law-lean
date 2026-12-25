import BihLaw.Defeasible

/-!
# BIH-1903, second formalization (MH-1730): who requests the personal number of a foreigner with permanent residence

Written without sight of the first module. Texts read in `corpus/`: Zakon o jedinstvenom matičnom broju (whole); Zakon o strancima
čl. 3, 6, 47, 86–88, 94, 145; Zakon o azilu čl. 72; Pravilnik o načinu određivanja JMB stranim državljanima (39/02, 2/09, whole).

* **Number law**, čl. 32 st. 1: "JMB za strane državljane se dodjeljuje na zahtjev organa koji je utvrdio status stranog državljanina
  u skladu sa članom 30. ovog zakona." St. 2 makes that body file it.
* **Aliens law**, čl. 87 st. 1: "O zahtjevu za odobrenje stalnog boravka odlučuje nadležna organizaciona jedinica Službe".
* **Rulebook**, čl. 3 st. 1: the Ministry assigns the number "na zahtjev nadležnog kantonalnog ministarstva unutrašnjih poslova
  Federacije …, centra javne bezbjednosti Ministarstva unutarnjih poslova Republike Srpske i nadležnog organa … u Brčko Distriktu … na
  čijem području strani državljanin ima priznati status iz točke 1. članka 2. Pravilnika", that is, permanent residence.

**One number, one request.** 'Dodjeljuje se na zahtjev' names the request the assignment rests on, so the conduct is the body whose
request that is.

**Čl. 3 st. 2 of the rulebook** has the request 'sa dokazom o statusu' filed by 'nadležni organ koji je taj status odredio'. St. 1
defined 'nadležni organi' as the three interior authorities, so st. 2 speaks of them, as fitted a time when they decided on the status.
Read loosely, as any body that decided, st. 2 would agree with the law and disagree with st. 1; it would not remove st. 1.

**The number law's čl. 36** applies its rules for citizens (čl. 3: the interior authorities) only where its chapter on foreigners has
no special rule; čl. 32 is one.
-/

namespace BihLaw.Findings.Bih1903CrossCheck

/-- The statuses of čl. 30 st. 1 of the number law and čl. 2 of the rulebook. -/
inductive Status where
  | permanentResidence
  | refugee
  | stateless
  deriving DecidableEq

/-- Where the foreigner has the status. -/
inductive Area where
  | federation
  | republikaSrpska
  | brcko
  deriving DecidableEq

/-- The bodies that may request the number. -/
inductive Body where
  /-- Služba za poslove sa strancima -/
  | service
  | ministryOfSecurity
  | cantonalInteriorMinistry
  | publicSecurityCentreRS
  | brckoAuthority
  deriving DecidableEq

/-- A foreigner whose status was granted and who has no personal number yet. -/
structure Foreigner where
  status : Status
  area : Area
  /-- the body that decided on the status -/
  decidedBy : Body

/-- The interior authority of the area (rulebook čl. 3 st. 1). -/
def interiorAuthority : Area → Body
  | .federation => .cantonalInteriorMinistry
  | .republikaSrpska => .publicSecurityCentreRS
  | .brcko => .brckoAuthority

/-- Zakon o strancima čl. 87 st. 1: the Service decides on permanent residence. -/
def DecidedUnderAliensLaw (s : Foreigner) : Prop := s.status = .permanentResidence → s.decidedBy = .service

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o jedinstvenom matičnom broju"
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15"
    article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o načinu određivanja jedinstvenog matičnog broja stranim državljanima"
    gazette := "Službeni glasnik BiH 39/02, 2/09"
    article := article }

/-- Čl. 32 st. 1. Condition: a foreigner with a status of čl. 30 st. 1, which every `Foreigner` has. Conduct: the body on whose
request the number is assigned. -/
def onDecidersRequest : Norm Foreigner Body :=
  { source := numberLaw "čl. 32 st. 1"
    scope := fun _ => True
    deontic := .duty fun s b => b = s.decidedBy }

/-- Čl. 3 st. 1. Condition: permanent residence ('status iz točke 1. članka 2.'). -/
def onInteriorAuthoritysRequest : Norm Foreigner Body :=
  { source := rulebook "čl. 3 st. 1"
    scope := fun s => s.status = .permanentResidence
    deontic := .duty fun s b => b = interiorAuthority s.area }

/-- A bylaw against a law, and neither text gives way. -/
theorem unsettled :
    ¬ Settled onDecidersRequest onInteriorAuthoritysRequest ∧ ¬ Settled onInteriorAuthoritysRequest onDecidersRequest :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- They collide for every foreigner whose permanent residence was decided under the aliens law, in every part of the country. -/
theorem conflict_everywhere (s : Foreigner) (hs : s.status = .permanentResidence) (hd : DecidedUnderAliensLaw s) :
    GenuineConflictAt onDecidersRequest onInteriorAuthoritysRequest s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl hs, ?_⟩, unsettled⟩
  intro b ⟨h1, h2⟩
  have h : Body.service = interiorAuthority s.area := (hd hs).symm.trans (h1.symm.trans h2)
  revert h
  cases s.area <;> decide

/-- A foreigner in a canton to whom the Service granted permanent residence. -/
def witness : Foreigner := { status := .permanentResidence, area := .federation, decidedBy := .service }

/-- **Čl. 3 st. 1 of the rulebook against čl. 32 st. 1 of the number law with čl. 87 st. 1 of the aliens law.** The Service decided on
the witness's permanent residence, so the law has the number assigned on the Service's request; the rulebook on the request of
the cantonal ministry of the interior. -/
theorem conflict : GenuineConflict onDecidersRequest onInteriorAuthoritysRequest :=
  ⟨witness, conflict_everywhere witness rfl (fun _ => rfl)⟩

/-! ## Controls -/

/-- If the interior authority of the area itself decided on the status, the two agree: the clash comes with the aliens law. -/
theorem no_collision_if_interior_authority_decided (s : Foreigner) (h : s.decidedBy = interiorAuthority s.area) :
    ¬ Collide onDecidersRequest onInteriorAuthoritysRequest s :=
  fun hc => hc.2.2 s.decidedBy ⟨rfl, h⟩

/-- Refugees and stateless persons are outside čl. 3 st. 1. -/
theorem no_collision_for_other_statuses (s : Foreigner) (h : s.status ≠ .permanentResidence) :
    ¬ Collide onDecidersRequest onInteriorAuthoritysRequest s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih1903CrossCheck
