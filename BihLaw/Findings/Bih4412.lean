import BihLaw.Findings.Bih4411

/-!
# BIH-4412: maintenance aid in Kanton 10 for the mother of a baby who turns down a job

* FZ čl. 22 st. 1 (quoted in `BihLaw/Findings/Bih2125.lean`, with the reading of FZ čl. 19 st. 2 that is used here too) gives the permanent allowance to persons
  '1) … nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po
  zakonu obavezni da ih izdržavaju ili …, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja'.
* FZ čl. 23: 'Nesposobnim za rad, odnosno spriječenim u ostvarivanju prava na rad, u smislu ovog zakona, smatra se lice: 1) potpuno nesposobno za samostalni rad i
  privređivanje, 2) lice starije od 65 godina života, 3) žena za vrijeme trudnoće, porođaja i poslije porođaja, …, 4) roditelji, … koji se stara o jednom ili više djece
  do jedne godine života, a nema članove porodice ni srodnike koje su po zakonu obavezni da ga izdržavaju ili ako ih ima, da ta lica nisu u mogućnosti …,
  5) dijete do navršene 15 godine života, a ako je na redovnom školovanju do navršene 27 godine života, 6) lice sa trajnim smetnjama …, 7) lice koje u porodici njeguje
  lice sa invaliditetom ili teško oboljelo lice …'
* KZ čl. 25: 'Pravo na pomoć za uzdržavanje nema samac niti član obitelji koji: • može sam sebe uzdržavati …' KZ čl. 27: 'Smatra se da … osoba može sama sebe
  uzdržavati ako je uredno prijavljena kod službe za zapošljavanje te odbije ponuđeno zaposlenje neovisno o stručnoj spremi, odnosno ako ima prilike makar
  privremenim, sezonskim, povremenim ili sličnim poslovima ostvariti sredstva …' KZ čl. 28 exempts from čl. 27: the wholly unfit, a child of 15 to 18 or to the end of
  regular schooling, regular students to 26, persons with lasting impairments, and who looks after a disabled or gravely ill relative.

**The maintenance aid is the federal permanent allowance**: FZ čl. 27 st. 1 has the canton set its amount, and KZ čl. 19 gives the aid 'na način i pod uvijetima
propisanim ovim i Federalnim Zakonom'. 'Ovim i Federalnim' asks for the conditions of both laws; it does not carry FZ čl. 23 into the list of KZ čl. 28. As
adopted in 5/98 that list named 'trudnicu nakon 12 tjedana trudnoće i rodilju do 2 mjeseca nakon poroda, te roditelja koji čuva i odgaja dijete do godinu dana
života'; 6/23 deleted these words. On the other reading nothing collides (`no_collision_if_federal_cases_exempt`).

**The offered job is no other source of means** that would take her out of the federal right: FZ čl. 23 item 4 itself counts the carer of a baby as prevented from working.
-/

namespace BihLaw.Findings.Bih4412

open BihLaw
open BihLaw.Findings.Bih2125 (federal Act)
open BihLaw.Findings.Bih4411 (cantonal)

/-- A person who claims the maintenance aid ('pomoć za uzdržavanje'), with the household. Shared with BIH-4413. -/
structure Applicant where
  /-- A citizen of BiH (FZ čl. 7 st. 4, KZ čl. 15). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- Permanent residence in a municipality of Kanton 10 before the request (FZ čl. 22 st. 2, KZ čl. 15). -/
  residentInCanton : Bool
  /-- Completed years of age. -/
  age : Nat
  /-- Counted as an older woman by KZ čl. 30 from 60 on. -/
  female : Bool
  /-- Wholly unfit for independent work and earning, as established (FZ čl. 23 item 1, KZ čl. 30 third indent). -/
  whollyUnfit : Bool
  /-- Pregnancy, childbirth and the time after it under the labour regulations (FZ čl. 23 item 3). -/
  maternityTime : Bool
  /-- A parent, step-parent or adopter who looks after a child under one year (FZ čl. 23 item 4). -/
  caresForInfant : Bool
  /-- In regular schooling or regular studies (FZ čl. 23 item 5, KZ čl. 28). -/
  regularSchooling : Bool
  /-- Lasting impairments of physical and mental development (FZ čl. 23 item 6, KZ čl. 28). -/
  lastingImpairment : Bool
  /-- Looks after a disabled or gravely ill member of the family who needs another person's help (FZ čl. 23 item 7, KZ čl. 28). -/
  caresForIll : Bool
  /-- The household's monthly income that counts, in fening. -/
  income : Nat
  /-- The least monthly income of the household regarded as enough for maintenance (FZ čl. 25, KZ čl. 20), in fening. -/
  enough : Nat
  /-- There is a family member or relative obliged by law to maintain the person and able to do so (FZ čl. 22 st. 1 item 3, čl. 23 item 4). -/
  maintainedByFamily : Bool
  /-- Duly registered with the employment service (KZ čl. 27). -/
  registeredUnemployed : Bool
  /-- Turned down an offered job (KZ čl. 27). -/
  refusedJob : Bool
  /-- Has the chance to earn by temporary, seasonal or similar work (KZ čl. 27). -/
  couldEarnCasually : Bool
  /-- Owns property (KZ čl. 26). -/
  ownsProperty : Bool
  /-- The property belongs to a child and the centre has exempted it (KZ čl. 26 st. 2). -/
  exemptedChildProperty : Bool
  /-- Gave property away or obtained means by selling it, and the period of KZ čl. 32 still runs. -/
  disposalPeriodRuns : Bool

/-- FZ čl. 23, items 1 to 7 (quoted above). -/
def PreventedFromWork (s : Applicant) : Prop :=
  s.whollyUnfit = true ∨ 65 < s.age ∨ s.maternityTime = true ∨ (s.caresForInfant = true ∧ s.maintainedByFamily = false) ∨
    s.age < 15 ∨ (s.regularSchooling = true ∧ s.age < 27) ∨ s.lastingImpairment = true ∨ s.caresForIll = true

/-- FZ čl. 22. Conditions encoded: the three of st. 1, the first read with čl. 23, residence in a municipality of the canton (st. 2), and `extra`, the conditions
the canton may add: none on the reading adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def allowanceWith (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 22, 23"
    scope := fun s => (s.residentInCanton = true ∧ PreventedFromWork s ∧ s.income < s.enough ∧ s.maintainedByFamily = false) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted (that of BIH-2125): FZ čl. 22 regulates the conditions. -/
def allowance : Norm Applicant Act := allowanceWith fun _ => True

theorem allowance_applies {s : Applicant} (hr : s.residentInCanton = true) (hu : PreventedFromWork s) (hi : s.income < s.enough)
    (hm : s.maintainedByFamily = false) (hc : s.convictedOfListedCrime = false) (he : s.sameRightElsewhere = false)
    (hb : s.citizen = true) : allowance.applies s := by
  refine ⟨⟨⟨hr, hu, hi, hm⟩, trivial⟩, ?_⟩
  intro e h
  simp only [allowance, allowanceWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp_all

/-- KZ čl. 28, with čl. 30 on who is wholly unfit for work. -/
def exempt28 : List (Exception Applicant) :=
  [ { source := cantonal "čl. 28 alineja 1, čl. 30"
      holds := fun s => s.whollyUnfit = true ∨ 65 < s.age ∨ (s.female = true ∧ 60 < s.age) ∨ s.age < 15 },
    { source := cantonal "čl. 28 alineja 2", holds := fun s => 15 ≤ s.age ∧ (s.age < 18 ∨ s.regularSchooling = true) },
    { source := cantonal "čl. 28 alineja 3", holds := fun s => s.regularSchooling = true ∧ s.age < 26 },
    { source := cantonal "čl. 28 alineja 4", holds := fun s => s.lastingImpairment = true },
    { source := cantonal "čl. 28 alineja 5", holds := fun s => s.caresForIll = true } ]

/-- KZ čl. 25 first indent with čl. 27 (quoted above). Conditions encoded: registered as unemployed and an offered job turned down, or the chance of casual earnings.
Compliant: the right is not exercised. Exceptions: KZ čl. 28, and `more`, further exemptions tried in the control. -/
def jobRefusedWith (more : List (Exception Applicant)) : Norm Applicant Act :=
  { source := cantonal "čl. 25, 27"
    scope := fun s => (s.registeredUnemployed = true ∧ s.refusedJob = true) ∨ s.couldEarnCasually = true
    exceptions := more ++ exempt28
    deontic := .duty fun _ a => a ≠ .exercise }

def jobRefused : Norm Applicant Act := jobRefusedWith []

/-- Witness: a single mother of 24 with a child of five months, in Tomislavgrad for a year, without income and without relatives able to maintain her. The cantonal
aid for unemployed mothers asks for three years of residence, so she does not have it. With the base of 160 KM, 224 KM are regarded as enough for her and the
child (KZ čl. 20: 100% and 40%). She is registered with the employment service and turns down a job in a shop to look after the child. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, age := 24, female := true,
    whollyUnfit := false, maternityTime := false, caresForInfant := true, regularSchooling := false, lastingImpairment := false, caresForIll := false,
    income := 0, enough := 22400, maintainedByFamily := false, registeredUnemployed := true, refusedJob := true, couldEarnCasually := false,
    ownsProperty := false, exemptedChildProperty := false, disposalPeriodRuns := false }

/-- The federal law counts her as prevented from working and gives the right; the canton deems her able to support herself and refuses it. -/
theorem conflict : GenuineConflict allowance jobRefused := by
  refine ⟨witness, ⟨allowance_applies rfl (by simp [PreventedFromWork, witness]) (by decide) rfl rfl rfl rfl, ⟨.inl ⟨rfl, rfl⟩, ?_⟩,
      .exercise, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e h
  simp only [jobRefused, jobRefusedWith, exempt28, List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h | h | h <;> subst h <;> simp [witness]

/-- Control: if FZ čl. 22 were only a minimum to which the canton's bar is added, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) : ¬ Collide (allowanceWith fun s => ¬ jobRefused.applies s) jobRefused s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb

/-- Control: if the reference of KZ čl. 19 to the conditions of the federal law exempted from čl. 27 everyone whom FZ čl. 23 counts as prevented from working,
nothing would collide. -/
theorem no_collision_if_federal_cases_exempt (s : Applicant) :
    ¬ Collide allowance (jobRefusedWith [{ source := cantonal "čl. 19", holds := PreventedFromWork }]) s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.Mem.head _) ha.1.1.2.1

end BihLaw.Findings.Bih4412
