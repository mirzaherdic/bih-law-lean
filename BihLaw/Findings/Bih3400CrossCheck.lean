import BihLaw.Defeasible

/-!
# BIH-3400, second formalization (MH-2502)

Written from the claim and the articles alone.

Brčko čl. 110 tač. c ends the employment when the worker meets the conditions for a pension under the entity rules, unless the
two agree otherwise. The RS pension law gives a woman a pension at 58 with 35 years of insurance (čl. 42 st. 2) and a man of
that age and insurance none. The state law forbids worse treatment because of sex, dismissal included. The transitional ages
of RS čl. 178 ended with 2024; the situations are later.
-/

namespace BihLaw.Findings.Bih3400CrossCheck

/-- A worker of an employer in Brčko, after 2024. -/
structure Situation where
  /-- Employed under a contract with an employer in Brčko (čl. 1, 2). -/
  worker : Bool
  /-- Insured under the pension law of Republika Srpska. -/
  insuredRS : Bool
  woman : Bool
  /-- Completed years of life. -/
  age : Nat
  /-- "staž osiguranja" in completed years, without special insurance time. -/
  insurance : Nat
  /-- "poseban staž" in years. -/
  special : Nat
  /-- The worker asked for the special time to be counted (čl. 110 tač. c). -/
  specialRequested : Bool
  /-- Years by which RS čl. 43 lowers the age of čl. 41. -/
  lowered : Nat
  /-- Police officer, court police or prison guard of RS (čl. 42 st. 3). -/
  police : Bool
  /-- Employer and worker agreed that the employment goes on (čl. 110 tač. c). -/
  agreedToContinue : Bool
  deriving Repr, DecidableEq

/-- What the employer does. -/
structure Conduct where
  /-- Treats the employment as ended. -/
  ends : Bool
  deriving Repr, DecidableEq

def labourSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)"
    article := "čl. 110 tač. c" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 6 tač. a" }

/-- "penzijski staž" as čl. 110 tač. c counts it: special time only at the worker's request. -/
def Situation.pensionYears (s : Situation) : Nat :=
  s.insurance + (if s.specialRequested then s.special else 0)

/-- The conditions for an old-age pension in RS that ask nothing about sex: čl. 41 "kada navrši 65 godina života i najmanje
15 godina staža osiguranja", lowered under čl. 43 to no less than 55; čl. 42 st. 1 "60 godina života i 40 godina penzijskog
staža"; čl. 42 st. 3 (police) "40 godina penzijskog staža, bez obzira na godine života". -/
def Situation.commonGround (s : Situation) : Prop :=
  (65 ≤ s.age + s.lowered ∧ 55 ≤ s.age ∧ 15 ≤ s.insurance) ∨ (60 ≤ s.age ∧ 40 ≤ s.pensionYears) ∨
    (s.police = true ∧ 40 ≤ s.pensionYears)

/-- RS čl. 42 st. 2: "Osiguranik žena koja nema navršenih 65 godina života ima pravo na starosnu penziju kada navrši 58
godina života i 35 godina staža osiguranja." -/
def Situation.womensGround (s : Situation) : Prop :=
  s.woman = true ∧ s.age < 65 ∧ 58 ≤ s.age ∧ 35 ≤ s.insurance

/-- Čl. 110: "Radni odnos prestaje: … c) kad radnik ispuni uslove za sticanje prava na penziju u skladu s propisima o
penzijskom i invalidskom osiguranju entiteta Bosne i Hercegovine, ako se poslodavac i radnik drugačije ne dogovore". Without
the agreement, to which nobody is bound, the employer may treat the employment as ended. Old-age pensions of RS only. -/
def ending : Norm Situation Conduct :=
  { source := labourSource
    enacted := 20200101
    scope := fun s => s.worker = true ∧ s.insuredRS = true ∧ s.agreedToContinue = false ∧
      (s.commonGround ∨ s.womensGround)
    deontic := .permission fun _ c => c.ends = true }

/-- Čl. 5: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje ili
različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti", and the listed measures (tač. a to h) "kada
se njima ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti". Tač. d names measures that "određuju maksimalnu starosnu dob najprimjereniju za prekid radnog odnosa i određuju starosnu dob kao uslov za penzionisanje": it needs the same aim and proportion, and speaks of age, not of a different age for each sex. -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether an aim is legitimate and the means in proportion to it is a judgment on the reasons of the measure" }

def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje … na osnovu … spola"; st. 2: the
ban binds "sva fizička ili pravna lica … u svim oblastima, a naročito: zaposlenja"; čl. 6 tač. a: "rada i radnih uslova …
i otpuštanja s posla" (the areas are examples, so an end without notice is covered too). A man with the woman's age and
insurance keeps his job by law when no ground common to both sexes is met. Ending hers on the women's ground alone is worse
treatment because of sex. Čl. 24 st. 1 holds 'u postupcima po ovom zakonu' only. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun s c => s.womensGround → ¬ s.commonGround → c.ends = false }

/-- A woman of 58 with 35 years of insurance in RS, employed in Brčko, wants to go on working; the employer does not agree. -/
def witness : Situation :=
  { worker := true, insuredRS := true, woman := true, age := 58, insurance := 35, special := 0, specialRequested := false
    lowered := 0, police := false, agreedToContinue := false }

theorem witness_no_common_ground : ¬ witness.commonGround := by
  unfold Situation.commonGround Situation.pensionYears; decide

/-- **BIH-3400**, if a court finds no objective and reasonable justification (čl. 5): the employer may treat her employment
as ended (čl. 110 tač. c with RS čl. 42 st. 2) and may not, because a man of 58 with 35 years would stay. -/
theorem conflict (h : ¬ justified.Holds witness) : GenuineConflict ending ban := by
  have hw : witness.womensGround := ⟨rfl, by decide, by decide, by decide⟩
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr hw⟩, ⟨trivial, ?_⟩, ⟨true⟩, rfl, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.brcko ≠ .state by decide) id id⟩
  · intro e he
    cases he with
    | head => exact h
    | tail _ h' => cases h'
  · intro hc
    have h2 : true = false := hc hw witness_no_common_ground
    cases h2

/-- Control: a man of the same age and insurance is outside čl. 110 tač. c. -/
theorem man_stays : ¬ ending.scope { witness with woman := false } := by
  intro ⟨_, _, _, h⟩
  rcases h with h | h
  · revert h; unfold Situation.commonGround Situation.pensionYears; decide
  · exact absurd h.1 (show ¬ (false = true) by decide)

/-- Control: if a court finds the difference justified (čl. 5), nothing collides in that situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s) : ¬ GenuineConflictAt ending ban s :=
  not_genuine_of_defeated (Or.inr ⟨article5, List.mem_singleton.mpr rfl, h⟩)

/-- Čl. 1 of the labour law: "ako posebnim zakonom nije drugačije određeno". Not used above: the state law bans
discrimination in every area of life, so it is no special law on employment. Control: if it were one, the labour law would
give way. -/
def endingYielding : Norm Situation Conduct :=
  { ending with yields := fun src => src.act = "Zakon o zabrani diskriminacije" }

theorem settled_if_special_law : Settled ban endingYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (show ¬ (Jurisdiction.brcko = .state) by decide)
  | posterior => exact absurd hp.1 (show ¬ (Jurisdiction.brcko = .state) by decide)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (show ¬ (Jurisdiction.brcko = .state) by decide)
    · exact absurd h (show ¬ (Jurisdiction.brcko = .state) by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih3400CrossCheck
