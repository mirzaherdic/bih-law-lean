import BihLaw.Findings.Bih2125

/-!
# BIH-4306: maintenance help in Posavina Canton for the owner of a registered car

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ) čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu
  materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju
  dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po zakonu obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da
  izvršavaju obavezu izdržavanja.' St. 2: the right is claimed where the person has residence.
* FZ čl. 23: 'Nesposobnim za rad, odnosno spriječenim u ostvarivanju prava na rad, u smislu ovog zakona, smatra se lice: 1) potpuno nesposobno za samostalni rad i
  privređivanje, 2) lice starije od 65 godina života, 3) žena za vrijeme trudnoće, porođaja i poslije porođaja, u skladu sa propisima o radu, 4) roditelji, … koji
  se stara o jednom ili više djece do jedne godine života, a nema članove porodice ni srodnike koje su po zakonu obavezni da ga izdržavaju …, 5) dijete do navršene 15
  godine života, a ako je na redovnom školovanju do navršene 27 godine života, 6) lice sa trajnim smetnjama …, 7) lice koje u porodici njeguje lice sa
  invaliditetom ili teško oboljelo lice, ukoliko je utvrđeno da je tom licu prijeko potrebna pomoć i njega od strane drugog lica.'
* Posavina Canton, Zakon o socijalnoj zaštiti (KZ) čl. 21: 'Pravo na pomoć za uzdržavanje nema samac niti član obitelji koji: … – ima u vlasništvu registrirano
  osobno vozilo, osim ako centar za socijali rad utvrdi da se vozilo koristi za potrebe prijevoza člana uže obitelji koji je osoba sa utvrđenim teškim
  invaliditetom.' The item was added by 7/09.

**FZ čl. 19 st. 2** ('uvjeti i postupak za sticanje tih prava …, ukoliko to nije uređeno ovim zakonom') is read as for BIH-2125, 2126 and 2127, with the grounds and the
counter-reading given in `BihLaw/Findings/Bih2125.lean`: FZ čl. 22 regulates the conditions, so the canton cannot add one that takes the right away. Nothing in KZ
calls for another reading: it is the same federal article and the same benefit, and KZ has no clause of its own on the federal conditions. An inference: on the
other reading nothing collides (`no_collision_if_minimum`).

**The maintenance help is the federal permanent allowance.** KZ čl. 167 has every beneficiary of the 'stalna novčana pomoć' under the canton's decision 3/03 examined for
the 'pomoć za uzdržavanje'; KZ has no other lasting aid for persons without means, and FZ čl. 27 st. 1 has the canton set the amount of that allowance. Against it: KZ gives
the help also to persons fit for work who find none. FZ čl. 12 st. 2 lets a canton widen the circle. If it were a further right (FZ čl. 19 st. 3), nothing would
collide (`no_collision_if_further_right`).

**A car is not income.** FZ item 2 asks for 'dovoljno prihoda'; KZ čl. 19 counts only what is received. The bar asks neither what the car is worth nor what it costs. If the
owner of a car were taken to have enough income, nothing would collide (`no_collision_if_car_shows_means`).

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4306

open BihLaw
open BihLaw.Findings.Bih2125 (federal)

/-- A person who claims maintenance help ('pomoć za uzdržavanje') in Posavina Canton, with the household. Shared with BIH-4307, 4308 and 4309. -/
structure Applicant where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- Permanent residence in a municipality of the canton (FZ čl. 22 st. 2, KZ čl. 11 st. 1). -/
  residentInCanton : Bool
  /-- Completed years of age. -/
  age : Nat
  /-- Wholly unfit for work, as established (FZ čl. 23 item 1, KZ čl. 25 third indent). -/
  whollyUnfit : Bool
  /-- Completed weeks of pregnancy, if pregnant; the birth is expected after 40. -/
  weeksPregnant : Option Nat
  /-- Childbirth and the time after it that the labour regulations protect (FZ čl. 23 item 3). -/
  birthOrAfter : Bool
  /-- Within two months after childbirth (KZ čl. 24 third indent). -/
  twoMonthsAfterBirth : Bool
  /-- A parent, step-parent or adopter who looks after a child under one year (FZ čl. 23 item 4, KZ čl. 24 third indent). -/
  caresForInfant : Bool
  /-- A parent who looks after three or more children up to seven (KZ čl. 24 third indent). -/
  threeSmallChildren : Bool
  /-- A parent who looks after a severely impaired or mentally ill child under parental care (KZ čl. 24 third indent). -/
  caresForOwnImpairedChild : Bool
  /-- In regular schooling (FZ čl. 23 item 5, KZ čl. 24 second indent). -/
  regularSchooling : Bool
  /-- Lasting impairments of physical and mental development (FZ čl. 23 item 6). -/
  lastingImpairment : Bool
  /-- Nurses, in the family, a disabled or gravely ill person who is found to need another's help (FZ čl. 23 item 7). -/
  nursesRelative : Bool
  /-- The household's monthly income that counts (FZ čl. 27, KZ čl. 19), in fening. -/
  income : Nat
  /-- The least monthly income of the household regarded as enough for maintenance (FZ čl. 25, KZ čl. 16), in fening. -/
  enough : Nat
  /-- There is a family member or relative obliged by law to maintain the person and able to do so (FZ čl. 22 st. 1 item 3, čl. 23 item 4). -/
  maintainedByFamily : Bool
  /-- Duly registered with the employment service (KZ čl. 23). -/
  registeredUnemployed : Bool
  /-- Turned down an offered job (KZ čl. 23). -/
  refusedJob : Bool
  /-- Has the chance to earn by temporary, seasonal or similar work, or other income (KZ čl. 23). -/
  couldEarnCasually : Bool
  /-- Owns a registered passenger car (KZ čl. 21). -/
  ownsRegisteredCar : Bool
  /-- The centre has found that the car carries a close family member with an established severe disability (KZ čl. 21). -/
  carForDisabledRelative : Bool
  /-- Owns or co-owns a flat, house or other building apart from the home (KZ čl. 21). -/
  ownsOtherBuilding : Bool
  /-- Gave property away or obtained means by selling it, and the period of KZ čl. 27 still runs. -/
  disposalPeriodRuns : Bool

inductive Act where
  /-- The federal permanent allowance is exercised: recognised on request and paid. -/
  | federalAllowance
  /-- A further aid of the canton's own is exercised; only for the control `no_collision_if_further_right`. -/
  | furtherAid
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o socijalnoj zaštiti"
    gazette := "Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25", article := article }

/-- What 'u skladu sa propisima o radu' does to the pregnancy of FZ čl. 23 item 3 (argued in `BihLaw/Findings/Bih4308.lean`; the other findings do not
depend on it). -/
inductive Item3 where
  /-- the whole pregnancy counts -/
  | wholePregnancy
  /-- only the time in which maternity leave can run: from 28 days before the expected birth (FBiH Zakon o radu čl. 62 st. 2) -/
  | leaveOnly
  deriving DecidableEq, Repr

def PregnancyCounts : Item3 → Applicant → Prop
  | .wholePregnancy, s => ∃ w, s.weeksPregnant = some w
  | .leaveOnly, s => ∃ w, s.weeksPregnant = some w ∧ 36 ≤ w

/-- FZ čl. 23, items 1 to 7 (quoted above). -/
def PreventedFromWork (r : Item3) (s : Applicant) : Prop :=
  s.whollyUnfit = true ∨ 65 < s.age ∨ (PregnancyCounts r s ∨ s.birthOrAfter = true) ∨
    (s.caresForInfant = true ∧ s.maintainedByFamily = false) ∨ (s.age < 15 ∨ (s.regularSchooling = true ∧ s.age < 27)) ∨
    s.lastingImpairment = true ∨ s.nursesRelative = true

/-- FZ čl. 22. Conditions encoded: the three of st. 1, the first read with čl. 23, residence in a municipality of the canton (st. 2), and `extra`, the conditions the
canton may add: none on the reading adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def allowanceWith (r : Item3) (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 22, 23"
    scope := fun s => (s.residentInCanton = true ∧ PreventedFromWork r s ∧ s.income < s.enough ∧ s.maintainedByFamily = false) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .federalAllowance }

/-- The reading adopted for FZ čl. 19 st. 2: FZ čl. 22 regulates the conditions. -/
def allowance (r : Item3) : Norm Applicant Act := allowanceWith r fun _ => True

theorem allowance_applies {r : Item3} {s : Applicant} (hr : s.residentInCanton = true) (hu : PreventedFromWork r s) (hi : s.income < s.enough)
    (hm : s.maintainedByFamily = false) (hc : s.convictedOfListedCrime = false) (he : s.sameRightElsewhere = false)
    (hb : s.citizen = true) : (allowance r).applies s := by
  refine ⟨⟨⟨hr, hu, hi, hm⟩, trivial⟩, ?_⟩
  intro e h
  simp only [allowance, allowanceWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp_all

/-- A rule of KZ that takes the maintenance help away ('nema pravo'): compliant is not to exercise `right`, the federal allowance on the reading adopted. -/
def bar (article : String) (scope : Applicant → Prop) (exceptions : List (Exception Applicant) := []) (right : Act := .federalAllowance) :
    Norm Applicant Act :=
  { source := cantonal article, scope := scope, exceptions := exceptions, deontic := .duty fun _ a => a ≠ right }

/-- Where the federal right and a cantonal bar on it both govern, the conflict is genuine: two legal orders, no clause that yields. -/
theorem genuine_of_applies {r : Item3} {s : Applicant} {article : String} {scope : Applicant → Prop} {exceptions : List (Exception Applicant)}
    (ha : (allowance r).applies s) (hb : (bar article scope exceptions).applies s) :
    GenuineConflict (allowance r) (bar article scope exceptions) :=
  ⟨s, ⟨ha, hb, .federalAllowance, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control for all four findings: if FZ čl. 22 were only a minimum to which the canton's bar is added, nothing would collide. -/
theorem no_collision_if_minimum (r : Item3) (b : Norm Applicant Act) (s : Applicant) :
    ¬ Collide (allowanceWith r fun s => ¬ b.applies s) b s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb

/-- Control for all four findings: if the maintenance help were a further right of the canton beside the federal allowance, its bars would not touch the federal right. -/
theorem no_collision_if_further_right (r : Item3) (article : String) (scope : Applicant → Prop) (exceptions : List (Exception Applicant))
    (s : Applicant) : ¬ Collide (allowance r) (bar article scope exceptions .furtherAid) s := by
  intro ⟨_, _, c, hp, hn⟩
  have hc : c = .federalAllowance := hp
  subst hc
  exact hn fun h => Act.noConfusion h

/-- KZ čl. 21, the item on cars (quoted above). Condition encoded: ownership of a registered passenger car. Exception: its own 'osim ako'. -/
def carBar : Norm Applicant Act :=
  bar "čl. 21 alineja 5" (fun s => s.ownsRegisteredCar = true) [{ source := cantonal "čl. 21 alineja 5", holds := fun s => s.carForDisabledRelative = true }]

/-- Witness: a man of 70 living alone in Orašje, without income and without relatives obliged and able to maintain him, who owns a registered car of little value. The
amount regarded as enough for a person living alone is the canton's base, 70 KM (decision applied from 1. 1. 2025, čl. 1; KZ čl. 16). -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, age := 70, whollyUnfit := false,
    weeksPregnant := none, birthOrAfter := false, twoMonthsAfterBirth := false, caresForInfant := false, threeSmallChildren := false,
    caresForOwnImpairedChild := false, regularSchooling := false, lastingImpairment := false, nursesRelative := false, income := 0, enough := 7000,
    maintainedByFamily := false, registeredUnemployed := false, refusedJob := false, couldEarnCasually := false, ownsRegisteredCar := true,
    carForDisabledRelative := false, ownsOtherBuilding := false, disposalPeriodRuns := false }

theorem witness_federal (r : Item3) : (allowance r).applies witness :=
  allowance_applies rfl (.inr (.inl (by decide))) (by decide) rfl rfl rfl rfl

/-- He is over 65 and meets the three federal conditions; the car carries no disabled relative, so the canton refuses the help. -/
theorem conflict (r : Item3) : GenuineConflict (allowance r) carBar := by
  refine genuine_of_applies (witness_federal r) ⟨rfl, ?_⟩
  intro e h
  simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at h
  subst h
  simp [witness]

/-- Control: if the owner of a car were taken to have enough income (FZ čl. 22 st. 1 item 2), nothing would collide. -/
theorem no_collision_if_car_shows_means (r : Item3) (s : Applicant) :
    ¬ Collide (allowanceWith r fun s => s.ownsRegisteredCar = false) carBar s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.ownsRegisteredCar = false := ha.1.2
  have h2 : s.ownsRegisteredCar = true := hb.1
  exact Bool.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih4306
