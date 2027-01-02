import BihLaw.Defeasible

/-!
# BIH-4451, cross-check (MH-3965): 30 % bodily damage, priority in employment

Written from the articles, before the first module was opened.

* Cantonal law čl. 128 st. 1: 'Civilna žrtva rata glede ovog zakona, je osoba kod koje je nastupilo tjelesno oštećenje od najmanje 40% zbog ratne povrede i ozljede …'; st. 2 the same
  for illness. Čl. 135 tač. 6: civilian victims of war have 'prioritetno zapošljavanje'. Čl. 147: 'Pravo na prioritetno zapošljavanje osvaruju civilne žrtve rata pod uvjetima i na način
  utvrđen Zakonom o zapošljavanju Županije.' (That law is not in the corpus.)
* Federal law čl. 10 st. 1 tač. a: the status is recognised 'osobi kod koje je nastupilo oštećenje organizma …, od minimalno 20% tjelesnog oštećenja usljed ratnih događaja … i eksplozije
  zaostalog ratnog materijala nakon završetka rata, pod uslovom da je u momentu stradanja bila civil'. Čl. 11 st. 1 tač. j: 'Civilne žrtve rata ostvaruju …
  prioritetno zapošljavanje'; st. 3: these rights 'regulišu se propisima kantona'. Čl. 20 st. 1: the status for damage to the body is to be asked for within six months of 17. 8. 2023; st. 2: not for leftover war material.

**No clause orders the two laws.** They are of two legal orders. The protection is a shared competence (federal čl. 3); the cantons 'utvrđuju, osiguravaju i proširuju obim prava
utvrđenih ovim zakonom' (čl. 4), which lets them add, and had six months to align their rules (čl. 56), an order to align and no priority clause. The cantonal law has no
clause giving way to federal law.

**The weak point** is whether both laws speak of one right. For it: the same names, the same first-instance body (the centre for social work, cantonal čl. 148, federal čl. 38), and federal
čl. 4, by which the cantons act on the rights of the federal law. Against it: the cantonal law speaks of rights 'utvrđena ovim Zakonom' (čl. 8, 132), its čl. 8 st. 1 takes them from
whoever uses such a right 'po drugim propisima', and federal čl. 6 st. 1 does the same. If the cantonal conditions bind only the grant of a separate cantonal right, a
decision under the federal law honours both; `honoured_if_separate_rights` proves it.

For this right the doubt is smaller than for the cash benefits: federal čl. 11 st. 3 leaves the priority to the rules of the cantons and none other, so a cantonal rule that keeps
the 30 % victim out leaves nothing of the federal right. The definition 'glede ovog zakona' alone would not collide with the federal status; the priority tied to it does. Federal čl. 11
st. 3 read as leaving also the circle of holders to the canton is proved as a second control; čl. 10 and 4 speak against it.
-/

namespace BihLaw.Findings.Bih4451CrossCheck

def cantonalSource (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
  gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
  article := article

def federalSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 60/23"
  article := article

/-- How the harm arose. -/
inductive Cause where
  /-- Federal čl. 10 st. 1 tač. a 'ratnih događaja'; cantonal čl. 128 st. 1 tač. 2. -/
  | warEvent
  /-- Torture, unlawful detention; cantonal tač. 1. -/
  | detention
  /-- 'eksplozije zaostalog ratnog materijala nakon završetka rata'; cantonal tač. 3. -/
  | leftoverMaterial
  /-- Anything else. -/
  | other
  deriving DecidableEq

/-- What čl. 6, 12, 13 and 14 of the federal law and čl. 132 of the cantonal one ask about the applicant. -/
structure Applicant where
  bihCitizen : Bool
  /-- Residence in the canton, so also in the Federation. -/
  residesInCanton : Bool
  /-- Federal čl. 12 st. 2: whole months of residence in the Federation before the request. -/
  monthsInFederation : Nat
  /-- Federal čl. 13 st. 1 (cantonal čl. 133, 165): a final conviction for the offences named there. -/
  barredByConviction : Bool
  /-- Federal čl. 14 st. 1: serving a prison sentence of six months or more. -/
  servingSixMonths : Bool
  /-- Federal čl. 6 st. 1: uses or can use the same right under other rules. -/
  sameRightElsewhere : Bool

structure Case where
  person : Applicant
  /-- Percentage of bodily damage. -/
  damage : Nat
  cause : Cause
  civilian : Bool
  /-- Day of the request for the status, YYYYMMDD. -/
  requested : Nat

/-- The decision on the request; `cantonalRight` tells a right granted under the cantonal law from one under the federal law (used by the control only). -/
structure Decision where
  granted : Bool
  cantonalRight : Bool

/-- Cantonal čl. 128 st. 1 and 2: at least 40 % damage by injury or illness from a listed cause. -/
def meetsCantonal (s : Case) : Prop := 40 ≤ s.damage ∧ s.cause ≠ .other

instance (s : Case) : Decidable (meetsCantonal s) := inferInstanceAs (Decidable (_ ∧ _))

/-- Federal čl. 10 st. 1 tač. a with čl. 8. -/
def federalVictim (s : Case) : Prop := 20 ≤ s.damage ∧ s.cause ≠ .other ∧ s.civilian = true

/-- Federal čl. 20: by 17. 2. 2024, or without limit for leftover war material. -/
def inTime (s : Case) : Prop := s.cause = .leftoverMaterial ∨ s.requested ≤ 20240217

/-- Federal čl. 6 st. 1: 'ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa'; čl. 13 st. 1; čl. 14 st. 1. -/
def federalExceptions : List (Exception Case) :=
  [{ source := federalSource "čl. 6 st. 1"
     holds := fun s => s.person.sameRightElsewhere = true },
   { source := federalSource "čl. 13 st. 1"
     holds := fun s => s.person.barredByConviction = true },
   { source := federalSource "čl. 14 st. 1"
     holds := fun s => s.person.servingSixMonths = true }]

/-- Federal čl. 12 st. 1 and 2: a citizen of BiH with residence in the Federation, for at least six months before the request. -/
def federalApplicant (p : Applicant) : Prop :=
  p.bihCitizen = true ∧ p.residesInCanton = true ∧ 6 ≤ p.monthsInFederation

/-- Federal čl. 11 st. 1 tač. j with čl. 8, 10, 12 and 20: the victim has priority in employment. -/
def federal : Norm Case Decision where
  source := federalSource "čl. 10 st. 1 tač. a; čl. 11 st. 1 tač. j"
  scope := fun s => federalApplicant s.person ∧ federalVictim s ∧ inTime s
  exceptions := federalExceptions
  deontic := .permission fun _ d => d.granted = true

/-- Cantonal čl. 128, 135 tač. 6 and 147, for citizens with residence in the canton (čl. 132 st. 1): priority only for a civilian victim of war as defined. -/
def cantonal : Norm Case Decision where
  source := cantonalSource "čl. 128 st. 1 i 2; čl. 135 tač. 6; čl. 147"
  scope := fun s => s.person.bihCitizen = true ∧ s.person.residesInCanton = true
  deontic := .duty fun s d => d.granted = true → meetsCantonal s

/-- A citizen of BiH long resident in the canton, with no bar. -/
def person : Applicant :=
  { bihCitizen := true, residesInCanton := true, monthsInFederation := 120, barredByConviction := false, servingSixMonths := false
    sameRightElsewhere := false }

/-- A civilian with 30 % damage from shelling, who asked for the status in January 2024. -/
def witness : Case :=
  { person := person, damage := 30, cause := .warEvent, civilian := true, requested := 20240115 }

/-- The same damage from a mine that went off later; the request has no time limit. -/
def witnessMine : Case := { witness with cause := .leftoverMaterial, requested := 20250601 }

theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by simp [federal, cantonal, federalSource, cantonalSource]) (fun h => h) (fun h => h)

/-- **BIH-4451.** A civilian with 30 % damage has priority under the federal law; the cantonal law keeps it for 40 % and more. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨true, false⟩, rfl, ?_⟩, unsettled⟩
  · simp [federal, federalApplicant, federalVictim, inTime, witness, person]
  · simp [federal, federalExceptions, witness, person]
  · simp [cantonal, witness, person]
  · simp [cantonal, witness, person]
  · intro h
    exact absurd (h rfl) (by decide)

/-- The same for leftover war material. -/
theorem conflict_mine : GenuineConflictAt federal cantonal witnessMine := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨true, false⟩, rfl, ?_⟩, unsettled⟩
  · simp [federal, federalApplicant, federalVictim, inTime, witnessMine, witness, person]
  · simp [federal, federalExceptions, witnessMine, witness, person]
  · simp [cantonal, witnessMine, witness, person]
  · simp [cantonal, witnessMine, witness, person]
  · intro h
    exact absurd (h rfl) (by decide)

/-- Control: the cantonal conditions read as binding only the grant of a separate cantonal right. -/
def cantonalOwnRight : Norm Case Decision :=
  { cantonal with deontic := .duty fun s d => d.granted = true → d.cantonalRight = true → meetsCantonal s }

/-- Control: the federal permission read as a grant under the federal law only. -/
def federalOwnRight : Norm Case Decision :=
  { federal with deontic := .permission fun _ d => d.granted = true ∧ d.cantonalRight = false }

/-- Control: on that reading nothing collides, in any case. -/
theorem honoured_if_separate_rights (s : Case) : ¬ Collide federalOwnRight cantonalOwnRight s := by
  intro ⟨_, _, d, hd, hn⟩
  exact hn fun _ hc => by simp [hd.2] at hc

/-- Control: whoever meets the cantonal conditions is refused by neither law. -/
theorem honoured_if_cantonal_conditions_met (s : Case) (h : meetsCantonal s) : ¬ Collide federal cantonal s := by
  intro ⟨_, _, d, _, hn⟩
  exact hn fun _ => h

/-- Control: were čl. 11 st. 3 to leave the circle of holders to the canton, the federal right would reach only those the canton names. -/
def federalIfCantonChooses : Norm Case Decision :=
  { federal with scope := fun s => federal.scope s ∧ meetsCantonal s }

theorem honoured_if_canton_chooses (s : Case) : ¬ Collide federalIfCantonChooses cantonal s := by
  intro ⟨ha, _, d, _, hn⟩
  exact hn fun _ => ha.1.2

end BihLaw.Findings.Bih4451CrossCheck
