import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2867: a veterinary organisation that the Chamber has verified and the minister has not: may work (state Zakon o veterinarstvu u BiH čl. 63 st. 1) vs may not begin to work (FBiH Zakon o veterinarstvu čl. 82 st. 2)

Formalized in MH-2017. Acts: state Zakon o veterinarstvu u Bosni i Hercegovini (Službeni glasnik BiH 34/02; "ZVS"); FBiH Zakon o
veterinarstvu (Službene novine Federacije BiH 46/00; "ZVF"). No amendment of either was found.

* ZVS čl. 63 st. 1: 'Veterinarska organizacija može obavljati veterinarske djelatnosti kada veterinarska komora odlukom utvrdi da
  veterinarska organizacija ispunjava propisane uslove za određeni organizacioni oblik.' St. 2: 'Veterinarska komora dozvoljava
  veterinarskoj organizaciji obavljanje veterinarskih djelatnosti za koje, prema ovom zakonu, koncesija nije potrebna.' St. 3: 'Za
  obavljanje djelatnosti javne veterinarske službe veterinarska organizacija mora, osim odluke iz stava 1., dobiti i koncesiju …'
* ZVF čl. 82 st. 2: 'Veterinarska ustanova, odnosno veterinarska organizacija ne može početi sa radom dok organ nadležan za poslove
  veterinarstva, utvrđen ovim zakonom, ne donese rješenje o ispunjavanju propisanih uvjeta …' St. 3: the federal or the cantonal
  minister. For a veterinary station čl. 92 st. 2 says it again (the cantonal ministry). The Chamber only gives a prior opinion (st. 1).

**What collides.** Two bans, each lifted by its own body's decision, would add up: the founder obtains both. That is not how the state
law is written. It says when the organisation *may* work ('može … kada'), and where it wants more than the Chamber's decision it says
so: the concession of st. 3 ('osim odluke iz stava 1. … i'). For activities without a concession the Chamber 'dozvoljava' the work
(st. 2). So the decision is enough there, and ZVF forbids what ZVS allows while the minister has not decided. This is an inference from
the structure of čl. 63; the reading as one more condition is `no_collision_if_only_condition`.

**Objection.** ZVS čl. 82 tač. 22 lists among the tasks of the Office and the entity bodies 'izdavanje dozvola za obavljanje određenih
veterinarskih djelatnosti'. It gives a task and does not say which activities need a permit; the law names one itself (čl. 52 st. 3,
supply with medicines), and čl. 63 st. 2 gives the permission for the others to the Chamber. If tač. 22 reserved the minister's decision,
nothing would collide (`no_collision_if_permit_reserved`).

**Priority.** ZVS čl. 102 repeals other laws; čl. 99 orders the entities to align ZVF within a year, which is an order to the legislator
and no clause on which norm applies; čl. 98 st. 2 keeps bylaws only. Neither norm yields; two legal orders, so neither *posterior* nor
*specialis* orders them.
-/

namespace BihLaw.Findings.Bih2867

open BihLaw

/-- A veterinary organisation in the Federation that wants to begin work. -/
structure Organisation where
  /-- A 'veterinarska organizacija' under both laws: a station or a clinic (ZVF čl. 79 st. 1; ZVS čl. 3 tač. 56, čl. 62 st. 1). -/
  stationOrClinic : Bool
  /-- The Chamber found by decision that the prescribed conditions are met (ZVS čl. 63 st. 1). -/
  chamberDecision : Bool
  /-- It does activities of the public veterinary service, for which a concession is needed (ZVS čl. 52 st. 1, čl. 63 st. 3). -/
  publicService : Bool
  /-- It has that concession. -/
  concession : Bool
  /-- The minister competent under ZVF čl. 82 st. 3 (for a station also čl. 92 st. 2) adopted the decision that the conditions are met. -/
  ministerDecision : Bool
  deriving DecidableEq, Repr

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu",
    gazette := "Službene novine Federacije BiH 46/00", article }

/-- ZVS čl. 63 st. 3: for the public service a concession is needed 'osim odluke iz stava 1.'. -/
def concessionMissing : Exception Organisation :=
  { source := stateSrc "čl. 63 st. 3", holds := fun o => o.publicService = true ∧ o.concession = false }

/-- ZVS čl. 63 st. 1 and 2 (quoted above). Conduct: whether the organisation works.

Conditions encoded: a veterinary organisation; the Chamber's decision. Exception: st. 3. Allowed: working. -/
def stateMayWork : Norm Organisation Bool :=
  { source := stateSrc "čl. 63 st. 1"
    enacted := 20021130
    scope := fun o => o.stationOrClinic = true ∧ o.chamberDecision = true
    exceptions := [concessionMissing]
    deontic := .permission fun _ works => works = true }

/-- ZVF čl. 82 st. 2 and 3 (quoted above).

Condition encoded: a veterinary organisation. Compliant: no work before the competent minister's decision. -/
def fbihNoWorkBefore : Norm Organisation Bool :=
  { source := fbihSrc "čl. 82 st. 2, 3"
    enacted := 20001110
    scope := fun o => o.stationOrClinic = true
    deontic := .duty fun o works => works = true → o.ministerDecision = true }

/-- A new station for activities without a concession; the Chamber has verified it, the cantonal minister has not decided. -/
def witness : Organisation :=
  { stationOrClinic := true, chamberDecision := true, publicService := false, concession := false, ministerDecision := false }

/-- Wherever the Chamber has decided, no concession is missing and the minister has not decided, the two collide. -/
theorem collide_of (o : Organisation) (ho : o.stationOrClinic = true) (hc : o.chamberDecision = true)
    (hp : o.publicService = false ∨ o.concession = true) (hm : o.ministerDecision = false) :
    Collide stateMayWork fbihNoWorkBefore o := by
  refine ⟨⟨⟨ho, hc⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ho, true, rfl, ?_⟩
  · intro e he
    simp only [stateMayWork, List.mem_singleton] at he
    subst he
    intro ⟨h1, h2⟩
    cases hp with
    | inl h => exact Bool.noConfusion (h.symm.trans h1)
    | inr h => exact Bool.noConfusion (h2.symm.trans h)
  · intro h
    exact Bool.noConfusion (hm.symm.trans (h rfl))

/-- A new veterinary station gives treatment and advice for which no concession is needed. The Chamber has found by decision that it
meets the conditions; the cantonal minister has not decided. By the state law it may work, by the federal law it may not begin. -/
theorem conflict : GenuineConflict stateMayWork fbihNoWorkBefore :=
  ⟨witness, collide_of witness rfl rfl (Or.inl rfl) rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the minister's decision too, nothing collides. -/
theorem no_collision_with_both (o : Organisation) (h : o.ministerDecision = true) : ¬ Collide stateMayWork fbihNoWorkBefore o :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: without the Chamber's decision the state law allows nothing. -/
theorem no_collision_without_chamber (o : Organisation) (h : o.chamberDecision = false) :
    ¬ Collide stateMayWork fbihNoWorkBefore o :=
  fun ⟨⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.2)

/-- The reading not followed: čl. 63 st. 1 only forbids work without the Chamber's decision. -/
def stateOnlyCondition : Norm Organisation Bool :=
  { stateMayWork with
    scope := fun o => o.stationOrClinic = true
    exceptions := []
    deontic := .duty fun o works => works = true → o.chamberDecision = true }

/-- On that reading the two conditions add up: an organisation that waits for both honours both laws. -/
theorem no_collision_if_only_condition (o : Organisation) : ¬ Collide stateOnlyCondition fbihNoWorkBefore o :=
  fun ⟨_, _, h⟩ => h false ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- The other reading not followed: ZVS čl. 82 tač. 22 reserves a permit of the entity body beside the Chamber's decision. -/
def stateWithPermit : Norm Organisation Bool :=
  { stateMayWork with
    exceptions := [concessionMissing, { source := stateSrc "čl. 82 tač. 22", holds := fun o => o.ministerDecision = false }] }

/-- On that reading the state law allows no work before the minister's decision, and nothing collides. -/
theorem no_collision_if_permit_reserved (o : Organisation) : ¬ Collide stateWithPermit fbihNoWorkBefore o := by
  intro hc
  have h := hc.1.2 _ (List.Mem.tail _ (List.Mem.head _))
  cases hm : o.ministerDecision with
  | false => exact h hm
  | true =>
    obtain ⟨_, _, _, _, hn⟩ := hc
    exact hn fun _ => hm

end BihLaw.Findings.Bih2867
