import BihLaw.Defeasible

/-!
# BIH-2125: a year of residence for the permanent allowance in Kanton Sarajevo

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ; Službene novine Federacije BiH
  36/99 to 16/23) čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su
  nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova
  porodice koji su po zakonu obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja.'
  St. 2: 'Pravo na pomoć iz stava 1. ovog člana ostvaruje se kod nadležnog organa općine na čijem području lice i porodica imaju prebivalište.'
* Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ; Službene novine Kantona Sarajevo
  38/14 to 13/25) čl. 7 st. 1: 'Prava po osnovu ovog zakona mogu ostvariti osobe koje neposredno prije podnošenja zahtjeva imaju prebivalište
  najmanje godinu dana u Kantonu Sarajevo (…), ukoliko ovim zakonom nije drugačije propisano.'

**The reading of FZ čl. 19 st. 2** (one for BIH-2125, 2126, 2127 and 2132, decided in MH-1570). 'Propisom kantona utvrđuju se iznosi novčanih i
drugih davanja, iz stava 1. ovog člana, uvjeti i postupak za sticanje tih prava i njihovo korištenje, ukoliko to nije uređeno ovim zakonom.' The
canton sets the conditions of a right only as far as the federal law does not. Where a federal article itself says under which conditions a right
belongs to a person, the conditions of acquiring it are regulated and the canton cannot add one that takes the right away. Grounds:

* čl. 22 st. 1 gives the right ('Pravo … imaju … pod sljedećim uvjetima') and counts the conditions; it does not say 'najmanje' or 'i druge uvjete';
* where the federal law wants cantonal conditions it says so: čl. 26 st. 3 for the care allowance ('Uvjeti i postupak … uređuju se propisom
  kantona'); for the permanent allowance čl. 27 st. 1 leaves the canton the amount and the income that counts, not conditions;
* on the other reading the words 'ukoliko to nije uređeno ovim zakonom' would limit nothing as to conditions;
* čl. 8: the cantons regulate more closely ('bliže uređuju') 'u skladu sa … ovim zakonom'.

Against it: čl. 27 st. 2 has the cantons set 'povoljniji uvjeti u sticanju prava' for persons with disabilities, which presupposes cantonal
conditions for the others (they exist for the rights whose conditions the federal law leaves open). If čl. 22 were only a minimum, the federal right
would belong only to those who also meet the cantonal conditions, and nothing would collide (`no_collision_if_minimum`).

**Priority.** Two legal orders; no clause by which the federal law yields to a cantonal condition once the matter is regulated. The dates do not matter.
-/

namespace BihLaw.Findings.Bih2125

open BihLaw

/-- A person, with the household, who claims the permanent allowance ('stalna novčana pomoć'). Shared with BIH-2126 and BIH-2127. -/
structure Applicant where
  /-- A citizen of BiH (FZ čl. 7 st. 4, KZ čl. 6). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2; KZ čl. 8 is narrower). -/
  sameRightElsewhere : Bool
  /-- Residence ('prebivalište') in a municipality of Kanton Sarajevo at the time of the request (FZ čl. 22 st. 2). -/
  residentInCanton : Bool
  /-- Full months of that residence immediately before the request. -/
  monthsResident : Nat
  /-- Had residence in the canton on 30. 4. 1992 and has the established status of a returnee (KZ čl. 7 st. 2). -/
  returneeOf1992 : Bool
  /-- A displaced person who meets the conditions of KZ čl. 25. -/
  displaced : Bool
  /-- Unfit for work or prevented from exercising the right to work: one of the cases of FZ čl. 23. -/
  unfitForWork : Bool
  /-- The household's income per month that counts (FZ čl. 27, KZ čl. 9 to 12), in fening. -/
  income : Nat
  /-- The least income of the household regarded as enough for maintenance (FZ čl. 25, KZ čl. 18), in fening. -/
  enough : Nat
  /-- There is a family member obliged by law to maintain the person and able to do so (FZ čl. 22 st. 1 item 3, KZ čl. 20). -/
  maintainedByFamily : Bool
  /-- Owns real property (KZ čl. 21 st. 1). -/
  ownsRealProperty : Bool
  /-- The person or household obtained funds by selling property or gave property away, and the period of KZ čl. 21 st. 2 still runs. -/
  disposalPeriodRuns : Bool
  /-- The person or a member of the household owns a company (KZ čl. 22). -/
  ownsCompany : Bool
  /-- That company is in bankruptcy or liquidation (KZ čl. 22). -/
  companyInBankruptcyOrLiquidation : Bool
  /-- The person or a member of the household has a registered craft or kindred activity (KZ čl. 22). -/
  registeredCraft : Bool

inductive Act where
  /-- The right to the permanent allowance is exercised: recognised on request and paid. -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

/-- FZ čl. 22 (quoted above). Conditions encoded: the three of st. 1, residence in a municipality of the canton (st. 2), and `extra`, the conditions
a canton may add on the reading taken: none on the reading adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def allowanceWith (extra : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 22"
    scope := fun s => (s.residentInCanton = true ∧ s.unfitForWork = true ∧ s.income < s.enough ∧ s.maintainedByFamily = false) ∧ extra s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: FZ čl. 22 regulates the conditions. -/
def allowance : Norm Applicant Act := allowanceWith fun _ => True

/-- When the federal right governs a situation on the reading adopted. -/
theorem allowance_applies {s : Applicant} (hr : s.residentInCanton = true) (hu : s.unfitForWork = true) (hi : s.income < s.enough)
    (hm : s.maintainedByFamily = false) (hc : s.convictedOfListedCrime = false) (he : s.sameRightElsewhere = false)
    (hb : s.citizen = true) : allowance.applies s := by
  refine ⟨⟨⟨hr, hu, hi, hm⟩, trivial⟩, ?_⟩
  intro e h
  simp only [allowance, allowanceWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp_all

/-- KZ čl. 7 st. 1 (quoted above). It reaches the permanent allowance: the canton's law sets its amount, conditions and procedure (KZ čl. 1, 18 to 22).
Condition encoded: residence in the canton (whoever has none has no residence of a year either, but is outside FZ čl. 22 st. 2 there).
Compliant: the right is exercised only after a year of residence. Exceptions: KZ čl. 7 st. 2 and čl. 25. -/
def yearOfResidence : Norm Applicant Act :=
  { source := cantonal "čl. 7 st. 1"
    scope := fun s => s.residentInCanton = true
    exceptions :=
      [ { source := cantonal "čl. 7 st. 2", holds := fun s => s.returneeOf1992 = true },
        { source := cantonal "čl. 25", holds := fun s => s.displaced = true } ]
    deontic := .duty fun s a => a = .exercise → 12 ≤ s.monthsResident }

/-- Witness: a citizen of 70 without relatives and with an income of 100 KM a month, where 300 KM are regarded as enough, who moved from Zenica to
Ilidža six months ago and has residence only there. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, monthsResident := 6,
    returneeOf1992 := false, displaced := false, unfitForWork := true, income := 10000, enough := 30000, maintainedByFamily := false,
    ownsRealProperty := false, disposalPeriodRuns := false, ownsCompany := false, companyInBankruptcyOrLiquidation := false,
    registeredCraft := false }

/-- The three federal conditions are met and the person has residence in the canton, so the federal law gives the right; the canton refuses it
until a year has passed. -/
theorem conflict : GenuineConflict allowance yearOfResidence :=
  ⟨witness, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl,
      ⟨rfl, by intro e h; simp only [yearOfResidence, List.mem_cons, List.not_mem_nil, or_false] at h
               rcases h with h | h <;> subst h <;> simp [witness]⟩,
      .exercise, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if FZ čl. 22 were only a minimum, so that the right belonged to those who also meet the canton's condition, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) :
    ¬ Collide (allowanceWith fun s => 12 ≤ s.monthsResident) yearOfResidence s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- Control: after a year of residence nothing collides. -/
theorem no_collision_after_a_year (s : Applicant) (h : 12 ≤ s.monthsResident) : ¬ Collide allowance yearOfResidence s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih2125
