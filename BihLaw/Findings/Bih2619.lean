import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2619 (rejected): posts in the institutions of BiH with increased insurance period: determined by the Council of Ministers (KU čl. 23 st. 5) vs by the FBiH ministry (FBiH ZPIO čl. 33 st. 1) or the RS minister (RS ZPIO čl. 34 st. 1)

Formalized in MH-2664.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), concluded by the Council of Ministers and three unions:
* čl. 23 st. 5: 'Radna mjesta na kojima se staž osiguranja računa s uvećanim trajanjem utvrđuje Vijeće ministara Bosne i Hercegovine na prijedlog institucije Bosne i Hercegovine, a na osnovu analize i
  mišljenja o ispunjenosti uslova …' St. 7 leaves out employees whose increased period a special law regulates.
* čl. 52: 'Ovaj ugovor je obavezan za strane koje su ga potpisale, kao i za strane koje mu naknadno pristupe.'

Zakon o radu u institucijama Bosne i Hercegovine ("ZoR"):
* čl. 91 st. 3: 'Kolektivni ugovor obavezan je za strane koje su ga zaključile ili koje su mu naknadno pristupile.'
* čl. 104 st. 1: until a state law, for pension insurance 'primjenjivat će se zakoni i drugi propisi entiteta i Brčko Distrikta … prema mjestu prebivališta zaposlenika'.

FBiH Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26):
* čl. 33 st. 1: the posts and the degree of increase 'izuzev radnih mjesta iz člana 34. ovog zakona, pravilnikom utvrđuje Federalno ministarstvo rada i socijalne politike'. St. 3: posts not in the rulebook
  'utvrđuju se po prijedlogu poslodavca, inspektora rada ili sindikata, a na osnovu analize i mišljenja …'. Čl. 34: posts may also be regulated by 'drugim kantonalnim, federalnim ili državnim zakonom'.

RS Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11, 82/13, 96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24):
* čl. 34 st. 1: 'Radna mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem i stepen uvećanja staža po tom osnovu rješenjem utvrđuje ministar.' St. 2: the employer may file the request.

Reading: whose conduct each norm governs. KU binds its parties, so čl. 23 st. 5 tells the Council of Ministers to draw up its list; it does not bind an entity's pension fund, which counts the insurance period and
follows its own law. That law forbids nobody to draw up a list and gives the employer the proposal to the ministry (FBiH čl. 33 st. 3, RS čl. 34 st. 2), with the same analysis KU asks for. The Council's list
and the entity's determination can both be made. This is an inference; the readings under which they collide are controls.

Conduct: `true` when the actor treats the post as one with increased insurance period (the Council by listing it, the fund by counting it).
-/

namespace BihLaw.Findings.Bih2619

open BihLaw

inductive Actor where
  | councilOfMinisters
  /-- the pension fund of the entity where the employee lives -/
  | pensionFund
  deriving DecidableEq, Repr

inductive Entity where
  | fbih
  | rs
  deriving DecidableEq, Repr

/-- A post in an institution of BiH, and whose conduct is judged. -/
structure Post where
  actor : Actor
  /-- the employee's residence (ZoR čl. 104 st. 1) -/
  residence : Entity
  /-- the institution proposed it, with the analysis and opinion that its conditions are met -/
  proposedWithAnalysis : Bool
  /-- the entity's ministry or minister determined it -/
  entityDetermined : Bool
  /-- a special law regulates the increased period for it (KU čl. 23 st. 7; FBiH čl. 34) -/
  specialLaw : Bool
  deriving DecidableEq, Repr

def kuSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article := "čl. 23 st. 5" }

def entityAct : String := "Zakon o penzijskom i invalidskom osiguranju"

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := entityAct,
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article := "čl. 33 st. 1" }

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := entityAct,
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article := "čl. 34 st. 1" }

/-- KU čl. 23 st. 5 with st. 7 and čl. 52 (quoted above).

Conditions: the Council of Ministers acts, on a proposal with the analysis, and no special law regulates the post. Allowed: it lists the post. -/
def agreement : Norm Post Bool :=
  { source := kuSource
    scope := fun p => p.actor = .councilOfMinisters ∧ p.proposedWithAnalysis = true ∧ p.specialLaw = false
    deontic := .permission fun _ c => c = true }

/-- FBiH ZPIO čl. 33 st. 1 with čl. 34 (quoted above).

Conditions: the fund counts the period of an employee living in FBiH; no other law regulates the post. Compliant: it counts it as increased only if the ministry determined the post. -/
def fbihLaw : Norm Post Bool :=
  { source := fbihSource
    scope := fun p => p.actor = .pensionFund ∧ p.residence = .fbih ∧ p.specialLaw = false
    deontic := .duty fun p c => c = true → p.entityDetermined = true }

/-- RS ZPIO čl. 34 st. 1 (quoted above).

Conditions: the fund counts the period of an employee living in RS. Compliant: as increased only if the minister determined the post. A post a special law regulates is left out, as KU leaves it out. -/
def rsLaw : Norm Post Bool :=
  { source := rsSource
    scope := fun p => p.actor = .pensionFund ∧ p.residence = .rs ∧ p.specialLaw = false
    deontic := .duty fun p c => c = true → p.entityDetermined = true }

/-- No situation falls under both: the agreement speaks to the Council of Ministers, the entity law governs what the fund counts. -/
theorem not_genuine_fbih : ¬ GenuineConflict agreement fbihLaw := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact Actor.noConfusion (ha.1.1.symm.trans hl.1.1)

theorem not_genuine_rs : ¬ GenuineConflict agreement rsLaw := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact Actor.noConfusion (ha.1.1.symm.trans hl.1.1)

/-- Control, a reading not taken: KU čl. 23 st. 5 also entitles the fund to count a listed post as increased. -/
def agreementReachesFund : Norm Post Bool :=
  { agreement with scope := fun p => p.proposedWithAnalysis = true ∧ p.specialLaw = false }

theorem conflict_if_list_binds_fund_fbih : GenuineConflict agreementReachesFund fbihLaw :=
  ⟨{ actor := .pensionFund, residence := .fbih, proposedWithAnalysis := true, entityDetermined := false, specialLaw := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem conflict_if_list_binds_fund_rs : GenuineConflict agreementReachesFund rsLaw :=
  ⟨{ actor := .pensionFund, residence := .rs, proposedWithAnalysis := true, entityDetermined := false, specialLaw := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading not taken: the entity law forbids any other body to determine such posts, the Council of Ministers too. -/
def fbihLawExclusive : Norm Post Bool :=
  { fbihLaw with scope := fun p => p.residence = .fbih ∧ p.specialLaw = false }

theorem conflict_if_power_exclusive : GenuineConflict agreement fbihLawExclusive :=
  ⟨{ actor := .councilOfMinisters, residence := .fbih, proposedWithAnalysis := true, entityDetermined := false, specialLaw := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2619
