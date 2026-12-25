import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1485, cross-check (MH-1364)

Second formalization, written without reading `BihLaw.Findings.Bih1485` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1364 and the texts in `corpus/`:

* ZUP: Zakon o unutarnjim poslovima Kantona Središnja Bosna (3/97 … 4/05, amendments applied by the project);
* ZDS: Zakon o državnoj službi u Federaciji Bosne i Hercegovine, which Zakon o preuzimanju … (Službene novine
  Srednjobosanskog kantona 7/11) čl. 1 takes over "kao kantonalni zakon" and čl. 2 applies "u kantonalnim i općinskim
  organima državne službe". So both norms are cantonal laws. The law taken over is the text before 4/12; the
  provisions used here read the same in it (4/12 only renumbered čl. 52 st. 4 as st. 2).

**The texts.**

* ZUP čl. 64: "Kada to interes službe zahtijeva, djelatniku Ministarstva koji ima najmanje 20 godina mirovinskog staža, od čega
  najmanje 10 godina efektivno provedenih na poslovima i zadacima na kojima se staž osiguranja računa u uvećanom trajanju
  može, i bez njegova pristanka, prestati radni odnos sa pravom na starosnu mirovinu i prije ispunjenja općih uvjeta za
  sticanje starosne mirovine."
* ZDS čl. 18 st. 1 tač. a: "na stalni radni odnos do sticanja uvjeta za penziju, osim ako ovim zakonom nije drugačije
  utvrđeno".
* ZDS čl. 51: employment ends "u sljedećim slučajevima": a) "dobrovoljnim istupanjem", b) "ispunjavanja zakonskih godina
  života, odnosno navršenjem 40 godina penzijskog staža", …

**Who.** ZDS čl. 5 st. 6 leaves out "pripadnike policije"; the Zakon o policijskim službenicima (12/06) čl. 137 ended the
ZUP provisions on what it regulates for police officials. Both norms are therefore about staff of the Ministry who are
civil servants and not police officials.

**Priority.** ZUP čl. 55 applies the laws on employment in the cantonal administration to the Ministry's staff "ako zakonom
nije drugačije propisano": a different rule of the ZUP goes first (`overrides`). ZDS čl. 47 applies "ostali zakoni" on
employment to a civil servant "osim ako ovim zakonom nije drugačije utvrđeno": a different rule of the ZDS goes first
(`overrides`), and the ZDS became cantonal law later (2 July 2011). The rules point in opposite directions, so neither
law is settled over the other. ZDS čl. 76 st. 2 only asks for contrary provisions to be harmonised; it repeals none.

**Reading.** 'Uvjeti za penziju' of ZDS čl. 18 are those of čl. 51 tač. b: the statutory age (Zakon o penzijskom i invalidskom
osiguranju 13/18 čl. 40, lowered under čl. 41 for insurance counted at an increased rate) or 40 years. ZUP čl. 64 works, in its
own words, before the general conditions are met, and only when the service asks for it: it is not a condition the
servant acquires. Were the pension of čl. 64 itself read as 'uvjeti za penziju', the ZDS right would have ended and
nothing would collide (`no_conflict_on_wide_reading`). Whether the pension fund would pay the pension čl. 64 promises
is not settled here; the permission to end the employment is what collides.
-/

namespace BihLaw.Findings.Bih1485CrossCheck

open BihLaw

def interiorLaw : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"

def civilServiceLaw : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- The cases of ZDS čl. 51 other than resignation (a, which is consent) and age or 40 years (b). -/
inductive OtherGround where
  | c_citizenshipLost | d_foreignCitizenship | e_redundancy | f_oathRefused | g_probationFailed | h_twoNegativeRatings
  | i_imprisonment | j_disciplinary | k_falseDocuments
  deriving DecidableEq

/-- An employee of the SBK Ministry of Internal Affairs. -/
structure Situation where
  /-- ZDS čl. 1 st. 2 -/
  civilServant : Bool
  /-- ZDS čl. 5 st. 6 -/
  policeOfficial : Bool
  /-- years of pension service -/
  pensionYears : Nat
  /-- of these, years effectively spent on tasks where insurance is counted at an increased rate -/
  increasedRateYears : Nat
  /-- the statutory age for an old-age pension is reached (with the lowering for increased-rate service) -/
  statutoryAge : Bool
  other : Option OtherGround

/-- What the Ministry does. -/
structure Conduct where
  endsEmployment : Bool
  /-- the employee agrees -/
  consent : Bool
  /-- the employment ends with the right to an old-age pension -/
  withPension : Bool

/-- ZUP čl. 64: "Kada to interes službe zahtijeva". -/
def interestOfService : OpenTerm Situation :=
  { term := "interes službe"
    source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := interiorLaw
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
        article := "čl. 64" }
    decidedBy := "the Ministry of Internal Affairs of the canton, when it ends the employment; on review the appeals board and the court"
    why := "the article gives no measure of when the interest of the service requires that the employment end" }

/-- ZUP čl. 64: the employment may end with the right to an old-age pension, also without consent. -/
def earlyRetirement : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := interiorLaw
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
        article := "čl. 64" }
    enacted := 19970314
    scope := fun s => s.policeOfficial = false ∧ interestOfService.Holds s ∧ 20 ≤ s.pensionYears ∧
      10 ≤ s.increasedRateYears
    overrides := fun src => src.act = civilServiceLaw
    deontic := .permission fun _ c => c.endsEmployment = true ∧ c.withPension = true }

/-- ZDS čl. 18 st. 1 tač. a: until the conditions for a pension are met (čl. 51 tač. b) the employment does not end against the
civil servant's will. Exception: the cases the ZDS itself states (čl. 51). -/
def permanentEmployment : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := civilServiceLaw
        gazette := "Službene novine Srednjobosanskog kantona 7/11"
        article := "čl. 1 (ZDS čl. 18 st. 1 tač. a)" }
    enacted := 20110702
    scope := fun s => s.civilServant = true ∧ s.policeOfficial = false ∧ s.statutoryAge = false ∧ s.pensionYears < 40
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law
            act := civilServiceLaw
            gazette := "Službene novine Srednjobosanskog kantona 7/11"
            article := "čl. 1 (ZDS čl. 51 tač. c–k)" }
         holds := fun s => s.other.isSome = true }]
    overrides := fun src => src.act = interiorLaw
    deontic := .duty fun _ c => c.endsEmployment = true → c.consent = true }

/-- ZUP čl. 55 points to the interior law; the later date and ZDS čl. 47 point to the civil service law. -/
theorem unsettled : ¬ Settled earlyRetirement permanentEmployment ∧ ¬ Settled permanentEmployment earlyRetirement :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
   fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- A civil servant of the Ministry, no police official, with 25 years of pension service, 12 of them on tasks counted at an
increased rate (as a former police officer), below the statutory age; no case of ZDS čl. 51 is met. -/
def witness : Situation :=
  { civilServant := true, policeOfficial := false, pensionYears := 25, increasedRateYears := 12
    statutoryAge := false, other := none }

/-- If the interest of the service requires it, ZUP čl. 64 lets the Ministry end the employment without consent; the ZDS forbids
it. -/
theorem conflict (h : Determined [interestOfService] witness) :
    GenuineConflict earlyRetirement permanentEmployment := by
  refine ⟨witness, ⟨⟨⟨rfl, h _ (List.mem_cons_self ..), by decide, by decide⟩, ?_⟩,
    ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩, ⟨true, false, true⟩, ⟨rfl, rfl⟩, ?_⟩, unsettled⟩
  · intro e he
    cases he
  · intro e he
    simp only [permanentEmployment, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]
  · intro hc
    cases hc rfl

/-- The ZDS right on the wide reading: it also ends once the conditions of ZUP čl. 64 are met. -/
def permanentEmploymentWide : Norm Situation Conduct :=
  { permanentEmployment with
    scope := fun s => permanentEmployment.scope s ∧ ¬ earlyRetirement.scope s }

theorem no_conflict_on_wide_reading : ¬ GenuineConflict earlyRetirement permanentEmploymentWide :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1.2 ha.1

end BihLaw.Findings.Bih1485CrossCheck
