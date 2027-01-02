import BihLaw.Defeasible

/-!
# BIH-4464, cross-check (MH-3965): the time for the request after a mine injury

Written from the articles, before the first module was opened.

* Cantonal law čl. 149: persons injured in the circumstances of čl. 128 'dužne su uz zahtjev za priznavanje prava priložiti medicinsku dokumentaciju o liječenju neposredno nakon ranjavanja …, a
  osobe iz članka 128. stavak 1. točka 3. i 4. u roku od 3 (tri) mjeseca od dana nastanka povrede'. The records go with the request, so the time is one for the request.
* Federal law čl. 20 st. 1: 'Krajnji rok za podnošenje zahtjeva za ostvarivanje statusa … po osnovu oštećenja organizma je šest mjeseci od dana stupanja na snagu ovog zakona.' St. 2: 'Rok iz stava
  (1) ovog člana ne odnosi se na osobe kod kojih je oštećenje organizma nastalo kao posljedica zaostalog ratnog materijala nakon završetka rata.' Čl. 12 st. 2: who 'može podnijeti' the request.

**No clause orders the two laws.** They are of two legal orders. The protection is a shared competence (federal čl. 3); the cantons 'utvrđuju, osiguravaju i proširuju obim prava
utvrđenih ovim zakonom' (čl. 4), which lets them add, and had six months to align their rules (čl. 56), an order to align and no priority clause. The cantonal law has no
clause giving way to federal law.

**The weak point** is whether both laws speak of one right. For it: the same names, the same first-instance body (the centre for social work, cantonal čl. 148, federal čl. 38), and federal
čl. 4, by which the cantons act on the rights of the federal law. Against it: the cantonal law speaks of rights 'utvrđena ovim Zakonom' (čl. 8, 132), its čl. 8 st. 1 takes them from
whoever uses such a right 'po drugim propisima', and federal čl. 6 st. 1 does the same. If the cantonal conditions bind only the grant of a separate cantonal right, a
decision under the federal law honours both; `honoured_if_separate_rights` proves it.

A second weak point: čl. 20 st. 2 names the limit it lifts, so alone it is a waiver of st. 1 and allows nothing against another act (`docs/method/conflicts.md`, "A waiver of the act's own
duty"). The permission modelled here is the right to file of čl. 12 st. 2, whose only time limit is čl. 20 st. 1. `honoured_if_waiver_only` proves the other reading.
-/

namespace BihLaw.Findings.Bih4464CrossCheck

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
  damage : Nat
  cause : Cause
  civilian : Bool

/-- The request with the medical records: the month after the injury in which it is handed in (1 = the first), its day, and under which law a right is asked for. -/
structure Filing where
  month : Nat
  day : Nat
  cantonalRight : Bool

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

/-- Federal čl. 20 st. 1: for a status by damage to the body the last day is 17. 2. 2024; st. 2: 'ne odnosi se na osobe kod kojih je oštećenje organizma nastalo kao posljedica
zaostalog ratnog materijala nakon završetka rata'. -/
def federalTimeKept (s : Case) (f : Filing) : Prop := s.cause = .leftoverMaterial ∨ f.day ≤ 20240217

/-- Federal čl. 12 st. 2 ('Zahtjev za ostvarivanje prava po ovom zakonu može podnijeti …') with čl. 8 st. 2, 10 st. 1 tač. a and 20: the victim may hand in the request on any
day the act's only time limit leaves open. -/
def federal : Norm Case Filing where
  source := federalSource "čl. 12 st. 2; čl. 20 st. 1 i 2"
  scope := fun s => federalApplicant s.person ∧ 20 ≤ s.damage ∧ s.cause ≠ .other ∧ s.civilian = true
  exceptions := federalExceptions
  deontic := .permission fun s f => federalTimeKept s f

/-- Cantonal čl. 149, second part, with čl. 128 st. 1 tač. 3: at least 40 % damage from leftover war material, residence in the canton (čl. 132). Required: the request with the records
in the first three months. Tač. 4 (sabotage) has the same limit and is left out. -/
def cantonal : Norm Case Filing where
  source := cantonalSource "čl. 149; čl. 128 st. 1 tač. 3"
  scope := fun s => s.person.bihCitizen = true ∧ s.person.residesInCanton = true ∧ 40 ≤ s.damage ∧ s.cause = .leftoverMaterial
  deontic := .duty fun _ f => f.month ≤ 3

/-- A citizen of BiH long resident in the canton, with no bar. -/
def person : Applicant :=
  { bihCitizen := true, residesInCanton := true, monthsInFederation := 120, barredByConviction := false, servingSixMonths := false
    sameRightElsewhere := false }

/-- A civilian with 60 % damage from a mine left from the war. -/
def witness : Case := { person := person, damage := 60, cause := .leftoverMaterial, civilian := true }

theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by simp [federal, cantonal, federalSource, cantonalSource]) (fun h => h) (fun h => h)

/-- **BIH-4464.** Injured in January 2025, the victim files at the end of June, in the sixth month: allowed by the federal law, late under the cantonal one. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨⟨by simp [federal, federalApplicant, witness, person], ?_⟩, ⟨by simp [cantonal, witness, person], ?_⟩, ⟨6, 20250620, false⟩, Or.inl rfl, ?_⟩,
    unsettled⟩
  · simp [federal, federalExceptions, witness, person]
  · simp [cantonal]
  · show ¬ 6 ≤ 3
    decide

/-- Control: čl. 20 st. 2 read as a mere waiver of st. 1, so that the federal law only sets a time limit and gives no freedom. -/
def federalLimitOnly : Norm Case Filing := { federal with deontic := .duty fun s f => federalTimeKept s f }

/-- Control: then a request in the first three months honours both laws, in every case of the cantonal rule. -/
theorem honoured_if_waiver_only (s : Case) : ¬ Collide federalLimitOnly cantonal s := by
  intro ⟨_, hb, h⟩
  exact h ⟨1, 0, false⟩ ⟨Or.inr (by decide), show 1 ≤ 3 by decide⟩

/-- Control: the cantonal time limit read as binding only a request for a separate cantonal right, and the federal freedom only one for the federal right. -/
theorem honoured_if_separate_rights (s : Case) :
    ¬ Collide { federal with deontic := .permission fun s f => federalTimeKept s f ∧ f.cantonalRight = false }
      { cantonal with deontic := .duty fun _ f => f.cantonalRight = true → f.month ≤ 3 } s := by
  intro ⟨_, _, f, hf, hn⟩
  exact hn fun hc => by simp [hf.2] at hc

end BihLaw.Findings.Bih4464CrossCheck
