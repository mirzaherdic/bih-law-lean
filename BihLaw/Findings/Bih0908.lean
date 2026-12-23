import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0908: an employee of the SBK Ministry of Internal Affairs loses his employment without his consent at 20 years of pension service 'sa pravom na starosnu mirovinu i prije ispunjenja općih uvjeta' (SBK Zakon o unutarnjim poslovima čl. 64) vs an old-age pension only under the conditions of the federal law (FBiH Zakon o penzijskom i invalidskom osiguranju čl. 4 st. 2, 40, 41, 42 st. 2)

Formalized in MH-861.

Zakon o unutarnjim poslovima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02,
2/03, 4/05; 'ZUP'), čl. 64 (3/97, not amended): 'Kada to interes službe zahtijeva, djelatniku Ministarstva koji ima
najmanje 20 godina mirovinskog staža, od čega najmanje 10 godina efektivno provedenih na poslovima i zadacima na kojima
se staž osiguranja računa u uvećanom trajanju može, i bez njegova pristanka, prestati radni odnos sa pravom na starosnu
mirovinu i prije ispunjenja općih uvjeta za sticanje starosne mirovine.'

Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26;
'ZPIO'):
* čl. 4 st. 2: 'Prava iz penzijskog i invalidskog osiguranja ostvaruju se i koriste pod uslovima propisanim ovim zakonom.'
* čl. 40: 'Pravo na starosnu penziju ima osiguranik kada navrši 65 godina života i najmanje 15 godina staža osiguranja,
  odnosno najmanje 20 godina penzijskog staža ili kada navrši 40 godina staža osiguranja bez obzira na godine života.'
* čl. 41: for service with increased duration the age limit 'snižava se za ukupno uvećanje staža'; čl. 42 st. 2: 'najviše
  do 45 godina života'.
* Exceptions: čl. 142 (men, 2018 to 2026), čl. 143 (women, 2018 to 2036), čl. 144 (40 years of pension service).

**The three doubts of the finding.**
1. *Does čl. 64 grant the right, or refer to one given elsewhere (`Reading`)?* Read as granting it (`.grants`): the right
   comes with the end of employment ('prestati radni odnos sa pravom na'), the article sets its own conditions for it (20
   and 10 years), says it exists 'i prije ispunjenja općih uvjeta', and names no other law, where the same law does so when
   it means one (čl. 19c st. 5 'uvjete za umirovljenje sukladno zakonu', čl. 61 'zakonom kojim se uređuju radni odnosi').
   Čl. 55 applies the pension laws to the Ministry's employees 'ako zakonom nije drugačije propisano', and čl. 64 is such a
   different rule. On the other reading (`.refers`) the article only lets the Ministry use the power for someone whom the
   pension law already gives a pension, for example at the age lowered by čl. 41, and nothing collides
   (`no_collision_if_refers`). The finding rests on the first reading.
2. *Can ZPIO čl. 129 st. 1 tač. a ('prava ostvarenih na osnovu posebnih propisa o povoljnijem penzionisanju') reach this
   law?* Not read so. It is a rule on what the federal budget covers, and 'u iznosu propisanom svakim od posebnih propisa':
   each such regulation fixes the amount, which čl. 64 does not. It does not say who may issue one, and says nothing on
   which conditions prevail. Where the ZPIO opens to other laws on the substance it says so: čl. 34 (posts and degree of
   increase, 'i drugim kantonalnim, federalnim ili državnim zakonom') and čl. 2 tač. k (police officers, read as a clause
   giving way in BIH-0688 and BIH-0762). Neither covers the conditions for a pension of other employees. What the result
   rests on is shown: if čl. 129 were a clause giving way to čl. 64, the pair would be settled (`settled_if_yields`).
3. *Is čl. 64 still in force?* Zakon o policijskim službenicima Kantona Središnja Bosna (12/06, 1/08, 12/09, 9/18, 7/24)
   čl. 137 st. 1 ended the 'odredbe zakona i drugih propisa kojima se uređuju pitanja propisana ovim zakonom'. That law
   regulates only police officers (čl. 2 st. 1), among other things when their employment ends (čl. 122) and their pension
   (čl. 104a). It says nothing on the Ministry's other employees, so for them čl. 64 regulates no matter that law
   regulates, and stands. For police officers it is an `Exception` (`no_collision_police`).

Modelling choices.
* Situation: a former employee whose employment the Ministry ended under čl. 64 asks the Federal Institute ('nosilac
  osiguranja') for an old-age pension from that day. Conduct: the Institute's decision. The Ministry 'može' end the
  employment; the collision is about what follows once it has.
* Service in months. Insurance service is effective time plus the increase (čl. 30, 42 st. 1); special service, already in
  double duration, counts only as pension service (čl. 36, 37).
* Čl. 41 and 42 st. 2 set the age limit of čl. 40, so they are part of its condition; čl. 142 to 144 are exceptions.
* 'Kada to interes službe zahtijeva' is an open term.
* Priority: two legal orders, so *specialis* and *posterior* do not order them; no clause of either law gives way here.
-/

namespace BihLaw.Findings.Bih0908

open BihLaw

/-- The sex the transitional tables distinguish (čl. 142 'osiguranik muškarac', čl. 143 'osiguranik žena'). -/
inductive Sex where
  | male
  | female
  deriving DecidableEq, Repr

/-- A person whose employment has ended and who asks for an old-age pension. Durations in months, on the day the
employment ended. -/
structure Leaver where
  /-- 'djelatnik Ministarstva' (ZUP čl. 64). -/
  ministryEmployee : Bool
  /-- A police officer in the sense of ZPS čl. 2. -/
  policeOfficer : Bool
  /-- The Ministry ended the employment on the ground of čl. 64. -/
  endedUnder64 : Bool
  /-- 'osiguranik' of the Federal Institute (ZPIO čl. 2 tač. b, j, čl. 40). -/
  insured : Bool
  /-- The claim was filed after the ZPIO entered into force (čl. 151 leaves earlier ones to the earlier rules). -/
  filedUnderZpio : Bool
  sex : Sex
  /-- The calendar year. -/
  year : Nat
  /-- Age. -/
  age : Nat
  /-- Time effectively spent on work whose insurance service counts with increased duration. -/
  hardEffective : Nat
  /-- The increase of that time (ZPIO čl. 42 st. 1). -/
  increase : Nat
  /-- Other insurance service. -/
  otherInsurance : Nat
  /-- Special service in double duration (ZPIO čl. 36). -/
  special : Nat
  /-- He already met the conditions of čl. 142 or 143 in an earlier year of their tables. -/
  tableMetEarlier : Bool
  deriving Repr

/-- 'staž osiguranja' -/
def Leaver.insurance (s : Leaver) : Nat := s.hardEffective + s.increase + s.otherInsurance

/-- 'penzijski staž' (ZPIO čl. 2 tač. d) -/
def Leaver.pensionService (s : Leaver) : Nat := s.insurance + s.special

/-- The age limit: 65 years, lowered by the whole increase (čl. 41), not below 45 years (čl. 42 st. 2). -/
def Leaver.ageLimit (s : Leaver) : Nat := max (45 * 12) (65 * 12 - s.increase)

/-- The conditions of ZPIO čl. 40 with čl. 41 and 42 st. 2. -/
def Leaver.MeetsArt40 (s : Leaver) : Prop :=
  (s.ageLimit ≤ s.age ∧ (15 * 12 ≤ s.insurance ∨ 20 * 12 ≤ s.pensionService)) ∨ 40 * 12 ≤ s.insurance

/-- Čl. 142 for men: from 2018 (60 years and 6 months of age, 35 years and 6 months of insurance) both figures rise by six
months a year to 2026 (64 years and 6 months, 39 years and 6 months). -/
def Leaver.MeetsArt142 (s : Leaver) : Prop :=
  s.sex = .male ∧ 2018 ≤ s.year ∧
    (s.tableMetEarlier = true ∨
      (s.year ≤ 2026 ∧ 726 + 6 * (s.year - 2018) ≤ s.age ∧ 426 + 6 * (s.year - 2018) ≤ s.insurance))

/-- Čl. 143 for women: from 2018 (55 years and 6 months, 30 years and 6 months) by six months a year to 2036 (64 years and
6 months, 39 years and 6 months). -/
def Leaver.MeetsArt143 (s : Leaver) : Prop :=
  s.sex = .female ∧ 2018 ≤ s.year ∧
    (s.tableMetEarlier = true ∨
      (s.year ≤ 2036 ∧ 666 + 6 * (s.year - 2018) ≤ s.age ∧ 366 + 6 * (s.year - 2018) ≤ s.insurance))

/-- Čl. 144: 'Osiguraniku koji ima navršenih 40 godina penzijskog staža starosna granica … snižava se za ukupni priznati
posebni staž u dvostrukom trajanju a ne više od 58 godina života.' Read as: not below 58 years. -/
def Leaver.MeetsArt144 (s : Leaver) : Prop :=
  40 * 12 ≤ s.pensionService ∧ max (58 * 12) (65 * 12 - s.special) ≤ s.age

/-- The first and last rows of the two tables, as printed. -/
theorem table_ends :
    726 = 60 * 12 + 6 ∧ 426 = 35 * 12 + 6 ∧
    726 + 6 * (2026 - 2018) = 64 * 12 + 6 ∧ 426 + 6 * (2026 - 2018) = 39 * 12 + 6 ∧
    666 = 55 * 12 + 6 ∧ 366 = 30 * 12 + 6 ∧
    666 + 6 * (2036 - 2018) = 64 * 12 + 6 ∧ 366 + 6 * (2036 - 2018) = 39 * 12 + 6 := by decide

/-- The Institute's decision on the claim. -/
inductive Decision where
  | recognise
  | refuse
  deriving DecidableEq, Repr

/-- What 'sa pravom na starosnu mirovinu' in ZUP čl. 64 means. -/
inductive Reading where
  /-- The article gives the right with the end of employment. -/
  | grants
  /-- It only refers to a right the pension law gives. -/
  | refers
  deriving DecidableEq, Repr

def zupSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

def zpioSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- ZUP čl. 64: 'Kada to interes službe zahtijeva'. -/
def serviceInterest : OpenTerm Leaver :=
  { term := "Kada to interes službe zahtijeva", source := zupSource "čl. 64"
    decidedBy := "the Ministry (the minister or the police commissioner, čl. 17 st. 3 item 9), under court review"
    why := "the law gives no criteria for when the interest of the service requires the end of employment" }

/-- ZUP čl. 64 (quoted above). Conditions encoded: an employee of the Ministry; at least 20 years of pension service, at
least 10 of them effectively spent on work with increased duration; the interest of the service requires it (open term);
the Ministry ended the employment on this ground (consent does not matter). Exception: ZPS čl. 137 st. 1, for police
officers. Compliant on `.grants`: the old-age pension is recognised; on `.refers`: it is recognised where ZPIO čl. 40 to
42 give it. -/
def cantonal (r : Reading) : Norm Leaver Decision :=
  { source := zupSource "čl. 64"
    scope := fun s => s.ministryEmployee = true ∧ 20 * 12 ≤ s.pensionService ∧ 10 * 12 ≤ s.hardEffective ∧
      serviceInterest.Holds s ∧ s.endedUnder64 = true
    exceptions := [{ source := zpsSource "čl. 137 st. 1", holds := fun s => s.policeOfficer = true }]
    deontic := .duty fun s d => (r = .grants ∨ s.MeetsArt40) → d = .recognise }

/-- ZPIO čl. 4 st. 2 with čl. 40, 41, 42 st. 2 (quoted above). Conditions encoded: an insured person whose claim falls
under this law and who does not meet čl. 40 at the age limit of čl. 41 and 42 st. 2. Exceptions: čl. 142, 143, 144.
Compliant: the old-age pension is not recognised, because the right exists only under the conditions of this law. -/
def federal : Norm Leaver Decision :=
  { source := zpioSource "čl. 40"
    scope := fun s => s.insured = true ∧ s.filedUnderZpio = true ∧ ¬ s.MeetsArt40
    exceptions :=
      [{ source := zpioSource "čl. 142", holds := Leaver.MeetsArt142 },
       { source := zpioSource "čl. 143", holds := Leaver.MeetsArt143 },
       { source := zpioSource "čl. 144", holds := Leaver.MeetsArt144 }]
    deontic := .duty fun _ d => d = .refuse }

/-- Witness: in 2026 a man of 50, an administrative employee of the Ministry and formerly a police officer for ten years
counted at 16 months for 12 (an increase of 40 months), with 80 months of other insurance: 20 years of pension service. -/
def witness : Leaver :=
  { ministryEmployee := true, policeOfficer := false, endedUnder64 := true, insured := true, filedUnderZpio := true,
    sex := .male, year := 2026, age := 600, hardEffective := 120, increase := 40, otherInsurance := 80, special := 0,
    tableMetEarlier := false }

/-- The witness has exactly 20 years of pension service, and his age limit is 61 years and 8 months. -/
theorem witness_figures : witness.pensionService = 20 * 12 ∧ witness.ageLimit = 61 * 12 + 8 := by decide

theorem witness_not_art40 : ¬ witness.MeetsArt40 := by
  simp [Leaver.MeetsArt40, Leaver.ageLimit, Leaver.insurance, Leaver.pensionService, witness]
  omega

theorem federal_applies : federal.applies witness := by
  refine ⟨⟨rfl, rfl, witness_not_art40⟩, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · simp [Leaver.MeetsArt142, Leaver.insurance, witness]
  · simp [Leaver.MeetsArt143, witness]
  · simp [Leaver.MeetsArt144, Leaver.insurance, Leaver.pensionService, witness]

theorem cantonal_applies (r : Reading) (h : Determined [serviceInterest] witness) :
    (cantonal r).applies witness := by
  refine ⟨⟨rfl, by decide, by decide, h _ (List.mem_singleton.2 rfl), rfl⟩, ?_⟩
  intro e he
  simp only [cantonal, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h

theorem collide (h : Determined [serviceInterest] witness) : Collide (cantonal .grants) federal witness :=
  ⟨cantonal_applies _ h, federal_applies, fun d ⟨h1, h2⟩ => by
    have h1' : d = .recognise := h1 (Or.inl rfl)
    have h2' : d = .refuse := h2
    rw [h1'] at h2'
    exact Decision.noConfusion h2'⟩

/-- The Ministry ends the witness's employment because the interest of the service requires it. Čl. 64 says he leaves with
the right to an old-age pension before the general conditions are met. The federal law gives him none: he is 50, his age
limit is 61 years and 8 months, he has 20 of the 40 years of insurance that need no age, and no transitional rule reaches
him. The Institute can only recognise the pension or refuse it. The laws are of two legal orders and neither gives way:
genuine, if the Ministry determines the interest of the service so. -/
theorem conflict (h : Determined [serviceInterest] witness) : GenuineConflict (cantonal .grants) federal :=
  ⟨witness, collide h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control (doubt 1): if čl. 64 only refers to a right the pension law gives, nothing collides. -/
theorem no_collision_if_refers (s : Leaver) : ¬ Collide (cantonal .refers) federal s := by
  intro ⟨_, hf, hc⟩
  refine hc .refuse ⟨fun h => ?_, rfl⟩
  rcases h with h | h
  · exact Reading.noConfusion h
  · exact absurd h hf.1.2.2

/-- Control (doubt 2): if the federal law gave way to čl. 64 (čl. 129 st. 1 tač. a read as such a clause), the cantonal
rule would be settled over it. -/
theorem settled_if_yields :
    Settled (cantonal .grants) { federal with yields := fun src => src = zupSource "čl. 64" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, cantonal, federal, zupSource, zpioSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, cantonal, federal, zupSource, zpioSource])
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, cantonal, federal, zupSource, zpioSource])
    · exact absurd h (by simp [federal, zpioSource])
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control (doubt 3): for a police officer čl. 64 no longer applies. -/
theorem no_collision_police (r : Reading) (s : Leaver) (h : s.policeOfficer = true) :
    ¬ Collide (cantonal r) federal s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: an employee who meets the federal conditions gets the pension under both laws. -/
theorem no_collision_if_conditions_met (r : Reading) (s : Leaver) (h : s.MeetsArt40) :
    ¬ Collide (cantonal r) federal s :=
  fun hc => hc.2.1.1.2.2 h

end BihLaw.Findings.Bih0908
