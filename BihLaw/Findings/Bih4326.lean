import BihLaw.Defeasible

/-!
# BIH-4326: property and the permanent allowance in Zeničko-dobojski kanton

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ; Službene novine Federacije BiH 36/99 to 16/23)
  čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni za rad, odnosno
  spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po zakonu obavezni da ih
  izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti da izvršavaju obavezu izdržavanja.' St. 2: 'Pravo na pomoć iz stava 1. ovog člana ostvaruje se
  kod nadležnog organa općine na čijem području lice i porodica imaju prebivalište.'
* Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ; consolidated text 4/25) čl. 25
  st. 2: 'Pravo na materijalnu pomoć, osim uvjeta propisanih ovim Zakonom ne može ostvariti lice koje je vlasnik, odnosno posjednik nekretnina (…) koja
  svojom veličinom prelazi potrebu domaćinstva, odnosno čijom bi se prodajom ili davanjem u zakup mogla ostvariti sredstva potrebna za izdržavanje, te bi
  se po osnovu te imovine izdržavanje moglo obezbjediti ugovorom o doživotnom izdržavanju, što u svakom konkretnom slučaju procjenjuje Centar za socijalni
  rad, odnosno nadležna općinska/gradska služba za upravu'. St. 3: a house or flat of at most 40 m² for a household of one, and 5 m² more for each further
  member, is no obstacle. St. 4: 'Lica ili domaćinstva koja su ostvarila sredstva prodajom imovine ili su svoju imovinu darovala, nemaju pravo na
  materijalnu pomoć za vremenski period u kojem iznos pomoći odgovora visini cijene postignute prodajom, odnosno darovanjem imovine.'

**'Materijalna pomoć' in KZ čl. 25 includes the permanent allowance.** KZ čl. 20 puts it first under 'Novčana i druga materijalna pomoć', and čl. 25 st. 1
explains a condition of that very allowance (čl. 21 b). 'Druga materijalna pomoć' is the narrower term, of čl. 20 c) and 33.

**The reading of FZ čl. 19 st. 2** is the one of BIH-2125, 2126, 2127 and 2132 (Kanton Sarajevo), and it holds here. 'Propisom kantona utvrđuju se iznosi
novčanih i drugih davanja, iz stava 1. ovog člana, uvjeti i postupak za sticanje tih prava i njihovo korištenje, ukoliko to nije uređeno ovim zakonom.'
Where a federal article itself says under which conditions a right belongs to a person, those conditions are regulated and the canton cannot add one that
takes the right away. It is a reading of the federal law, the same for every canton, and nothing in KZ speaks against it: KZ čl. 21 repeats the three
federal conditions, and čl. 25 st. 2 calls its bar one beside them ('osim uvjeta propisanih ovim Zakonom'). On the other reading (čl. 22 only a minimum)
nothing collides: `no_collision_if_minimum`.

**Property is not income.** KZ čl. 24 lists what counts as income; property is not in the list, and neither st. 2 nor st. 4 of čl. 25 counts an amount.

**Priority.** Two legal orders, and no clause by which the federal law yields once the matter is regulated. The dates do not matter.
-/

namespace BihLaw.Findings.Bih4326

open BihLaw

/-- A person resident in a municipality of Zeničko-dobojski kanton, with the household, who claims the permanent allowance ('stalna novčana pomoć').
Shared with BIH-4327. -/
structure Applicant where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1 (KZ čl. 6 st. 1). -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2, KZ čl. 6 st. 2). -/
  sameRightElsewhere : Bool
  /-- Residence ('prebivalište') in a municipality of the canton (FZ čl. 22 st. 2). -/
  residentInCanton : Bool
  /-- Unfit for work or prevented from exercising the right to work: one of the cases of FZ čl. 23. -/
  unfitForWork : Bool
  /-- The household's income per month that counts (FZ čl. 27, KZ čl. 24), in fening. -/
  income : Nat
  /-- The least income of the household regarded as enough for maintenance (FZ čl. 25, KZ čl. 25 st. 1), in fening. -/
  enough : Nat
  /-- There is a family member obliged by law to maintain the person and able to do so (FZ čl. 22 st. 1 item 3, KZ čl. 21 c). -/
  maintainedByFamily : Bool
  /-- Members of the household. -/
  members : Nat
  /-- Owns or holds real property (KZ čl. 25 st. 2). -/
  hasRealProperty : Bool
  /-- It is a house or flat; its living space in m² (KZ čl. 25 st. 3). -/
  homeOnly : Bool
  homeArea : Nat
  /-- The person or household obtained funds by selling property or gave property away (KZ čl. 25 st. 4). -/
  soldOrGaveAway : Bool
  /-- The price reached, for a gift the value of the property, in fening. -/
  disposalValue : Nat
  /-- Full months since then. -/
  monthsSince : Nat
  /-- The monthly allowance the household would have (KZ čl. 27), in fening. -/
  monthlyAid : Nat
  /-- A member owns a company ('preduzeće') or an independent shop ('samostalna radnja'), or has a registered secondary activity (KZ čl. 25 st. 5). -/
  business : Bool
  /-- A member owns or holds a car (KZ čl. 25 st. 5). -/
  car : Bool
  /-- The car serves the household as an orthopaedic or other aid, shown by the finding of the Institute (KZ čl. 25 st. 5). -/
  carIsAid : Bool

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
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
    article := article }

/-- FZ čl. 22 (quoted above). Conditions encoded: the three of st. 1, residence in a municipality of the canton (st. 2), and `extra`, the conditions a canton
may add: none on the reading adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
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

/-- The period of KZ čl. 25 st. 4 still runs: the allowances since the sale or gift do not yet add up to the price or value. -/
def PeriodRuns (s : Applicant) : Prop := s.soldOrGaveAway = true ∧ s.monthsSince * s.monthlyAid < s.disposalValue

/-- KZ čl. 25 st. 4 (quoted above). Conditions encoded: property sold or given away, and the period still runs. Compliant: the right is not exercised. -/
def noDisposal : Norm Applicant Act :=
  { source := cantonal "čl. 25 st. 4"
    scope := PeriodRuns
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a citizen of 70 living alone in a rented room in Zenica, with an income of 50 KM a month where 130 KM are regarded as enough, without relatives
able to maintain them, who a year ago gave a house worth 60,000 KM to a neighbour. At an allowance of 221 KM a month the period runs for over twenty years. -/
def donor : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, unfitForWork := true,
    income := 5000, enough := 13000, maintainedByFamily := false, members := 1, hasRealProperty := false, homeOnly := false, homeArea := 0,
    soldOrGaveAway := true, disposalValue := 6000000, monthsSince := 12, monthlyAid := 22100, business := false, car := false, carIsAid := false }

/-- A gift brings no income, so the three federal conditions are met and the federal law gives the right; the canton refuses it because of the gift. No open
term is needed. -/
theorem conflict : GenuineConflict allowance noDisposal :=
  ⟨donor, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## St. 2: real property -/

/-- KZ čl. 25 st. 2, first case. -/
def exceedsNeeds : OpenTerm Applicant :=
  { term := "nekretnina … koja svojom veličinom prelazi potrebu domaćinstva"
    source := cantonal "čl. 25 st. 2"
    decidedBy := "the centre for social work or the municipal (city) service, in each case, under appeal and court review"
    why := "the law sets a size only for a house or flat that is no obstacle (st. 3) and leaves the rest to an estimate" }

/-- KZ čl. 25 st. 2, second case, with the contract of lifelong maintenance that 'te' adds to it. -/
def couldGiveMeans : OpenTerm Applicant :=
  { term := "čijom bi se prodajom ili davanjem u zakup mogla ostvariti sredstva potrebna za izdržavanje, te bi se po osnovu te imovine izdržavanje moglo obezbjediti ugovorom o doživotnom izdržavanju"
    source := cantonal "čl. 25 st. 2"
    decidedBy := "the centre for social work or the municipal (city) service, in each case, under appeal and court review"
    why := "it is a forecast of what the property would bring, for which the law gives no measure" }

/-- How 'odnosno' joins the two cases: either is enough, or the second explains the first and both are needed. -/
inductive Joined where
  | either
  | both
  deriving DecidableEq

def Barring : Joined → Applicant → Prop
  | .either, s => exceedsNeeds.Holds s ∨ couldGiveMeans.Holds s
  | .both, s => exceedsNeeds.Holds s ∧ couldGiveMeans.Holds s

/-- KZ čl. 25 st. 2 (quoted above). Conditions encoded: real property owned or held, of the kind described (open terms). Exception: st. 3, a small house or
flat. Compliant: the right is not exercised. -/
def noLargeProperty (j : Joined) : Norm Applicant Act :=
  { source := cantonal "čl. 25 st. 2"
    scope := fun s => s.hasRealProperty = true ∧ Barring j s
    exceptions :=
      [{ source := cantonal "čl. 25 st. 3", holds := fun s => s.homeOnly = true ∧ s.homeArea ≤ 40 + 5 * (s.members - 1) }]
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness for st. 2: the same person, who gave nothing away and lives alone in an own house of 200 m² that is not let. -/
def owner : Applicant :=
  { donor with hasRealProperty := true, homeOnly := true, homeArea := 200, soldOrGaveAway := false, disposalValue := 0, monthsSince := 0 }

/-- If the body finds that the house exceeds the household's needs and could give the means of maintenance, the canton bars the right the federal law gives, on
either way of joining the two cases. -/
theorem conflict_property (j : Joined) (h : Determined [exceedsNeeds, couldGiveMeans] owner) :
    GenuineConflict allowance (noLargeProperty j) := by
  have h1 := h _ (List.Mem.head _)
  have h2 := h _ (List.Mem.tail _ (List.Mem.head _))
  have hb : Barring j owner := by
    cases j with
    | either => exact .inl h1
    | both => exact ⟨h1, h2⟩
  exact ⟨owner, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl,
      ⟨⟨rfl, hb⟩, by intro e he; cases List.mem_singleton.1 he; exact fun hs => absurd hs.2 (by decide)⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If FZ čl. 22 were only a minimum to which the canton's condition is added, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) : ¬ Collide (allowanceWith fun s => ¬ PeriodRuns s) noDisposal s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

/-- The same for st. 2. -/
theorem no_collision_if_minimum_property (j : Joined) (s : Applicant) :
    ¬ Collide (allowanceWith fun s => ¬ (s.hasRealProperty = true ∧ Barring j s)) (noLargeProperty j) s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

/-- Once the period of st. 4 has run out, nothing collides. -/
theorem no_collision_after_period (s : Applicant) (h : s.disposalValue ≤ s.monthsSince * s.monthlyAid) : ¬ Collide allowance noDisposal s :=
  fun ⟨_, hb, _⟩ => absurd hb.1.2 (Nat.not_lt.2 h)

end BihLaw.Findings.Bih4326
