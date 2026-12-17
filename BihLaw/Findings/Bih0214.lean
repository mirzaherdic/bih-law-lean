import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0214 (rejected): JNA service of a military insured person, 17 August 1990 – 6 March 1992, on the account of the state of the person's nationality (Sporazum BiH–SRJ o socijalnom osiguranju čl. 41 st. 3) vs counted by the RS Fund as special service in double duration (RS ZPIO čl. 37 st. 1 tač. a, st. 3, čl. 38)

Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o socijalnom osiguranju (Službeni glasnik BiH –
Međunarodni ugovori 16/03; applied from 1 January 2004, MH-445). Zakon o penzijskom i invalidskom osiguranju (RS;
Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23
(odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS); not an official consolidated text, the corpus's
consolidation); čl. 22, 37 and 38 the 134/11 text. Formalized in MH-454.

The norms. Treaty čl. 41 st. 3: 'Period osiguranja navršen u aktivnoj vojnoj službi u JNA u svojstvu vojnog
osiguranika od 1. januara 1973. godine do 6. marta 1992. godine pada na teret one države ugovornice čije je to lice
državljanin u momentu ostvarivanja prava na penziju.' RS čl. 37 st. 1 tač. a: 'Poseban staž u dvostrukom trajanju
računa se: a) borcu, pripadniku oružanih snaga Socijalističke Federativne Republike Jugoslavije … od 17. avgusta 1990.
do 19. maja 1992. godine'; st. 3: the Fund determines it by decision; čl. 38: 'Period koji je rješenjem iz stava 3.
člana 37. ovog zakona utvrđen u poseban staž u dvostrukom trajanju ne računa se u staž osiguranja …'.

Doubt 1, settled: what čl. 41 st. 3 allocates. The treaty defines its words. 'Period osiguranja' is 'period plaćenog
doprinosa i period priznat kao takav' (čl. 1 st. 1 tač. 12); 'penzijski staž' is 'staž osiguranja, sa njim izjednačeno
vrijeme i poseban staž prema pravnim propisima država ugovornica' (tač. 11). The treaty thus names special service
(poseban staž) as a part of penzijski staž apart from insurance periods, and where it means all of them it says
'penzijski staž' (čl. 16 st. 1, čl. 18, čl. 19). Čl. 41 st. 3 says 'period osiguranja': it allocates the insurance
period of a military insured person, the period of his contributions to the military fund, and nothing else. The RS
law keeps special service apart from insurance service in the same way (čl. 22: penzijski staž 'obuhvata staž
osiguranja i poseban staž'), and čl. 38 keeps the period determined as special service out of RS staž osiguranja. So
the RS Fund can leave the JNA insurance period to Serbia (not count it as RS staž osiguranja) and count its own special
service for the same time; the treaty's only rule on overlapping periods is the non-overlap condition of aggregation
(čl. 16 st. 1), a rule of computation, not a prohibition. On the treaty's definitions the two norms never collide
(`compatible`). The candidate's collision exists only if 'pada na teret' allocates the time itself, in any form of
service (`timeReading_collides`), a reading the treaty's definitions exclude.

Modelling choices.
* Situation: a claim to an RS old-age pension by a person with JNA service as a military insured person within
  17 August 1990 – 6 March 1992, whether he is a national of the other contracting state only (and claims as a
  civilian, so čl. 41 st. 4 and 5 do not apply), and whether he holds a final RS categorisation as a combatant (RS
  čl. 37 st. 3).
* Conduct: how the RS Fund counts the period: as RS staž osiguranja, and as RS special service in double duration.
* The treaty's norm is written on two readings of what 'pada na teret' moves to the other state: the insurance period
  (treaty čl. 1 st. 1 tač. 12, the reading taken) or the time itself in any form of service.
-/

namespace BihLaw.Findings.Bih0214

/-- A claim to an RS old-age pension that includes JNA service of 17 August 1990 – 6 March 1992. -/
structure Claim where
  /-- The period was completed in active military service in the JNA as a military insured person. -/
  jnaMilitaryInsured : Bool
  /-- The person is a national of the other contracting state only and claims as a civilian (čl. 41 st. 3; st. 4
  and 5 do not apply). -/
  otherStateNationalOnly : Bool
  /-- The person is a combatant member of the SFRY armed forces with a final RS categorisation (RS čl. 37 st. 1
  tač. a, st. 3). -/
  rsCategorisedCombatant : Bool
  deriving Repr

/-- How the RS Fund counts the period. -/
structure Counting where
  /-- As RS staž osiguranja. -/
  asInsuranceService : Bool
  /-- As RS special service in double duration (poseban staž). -/
  asSpecialService : Bool
  deriving Repr

def treatySrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o socijalnom osiguranju",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 16/03", article }

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- What 'pada na teret' of čl. 41 st. 3 moves to the other contracting state. -/
inductive Reading where
  /-- The insurance period, as treaty čl. 1 st. 1 tač. 12 defines 'period osiguranja'. -/
  | insurancePeriod
  /-- The time itself, in any form of service. -/
  | timeItself
  deriving Repr, DecidableEq

/-- What the treaty forbids the RS Fund to count, on a reading. -/
def leftToOtherState : Reading → Counting → Prop
  | .insurancePeriod, k => k.asInsuranceService = false
  | .timeItself, k => k.asInsuranceService = false ∧ k.asSpecialService = false

/-- Treaty čl. 41 st. 3: "Period osiguranja navršen u aktivnoj vojnoj službi u JNA u svojstvu vojnog osiguranika od 1.
januara 1973. godine do 6. marta 1992. godine pada na teret one države ugovornice čije je to lice državljanin u
momentu ostvarivanja prava na penziju."; čl. 1 st. 1 tač. 12: "\"period osiguranja\" period plaćenog doprinosa i
period priznat kao takav"; tač. 11: "\"penzijski staž\" staž osiguranja, sa njim izjednačeno vrijeme i poseban staž
prema pravnim propisima država ugovornica".

Conditions encoded: JNA service as a military insured person; a national of the other state only, claiming as a
civilian. Compliant: the RS Fund does not count the period as its own (on a reading). -/
def treaty (r : Reading) : Norm Claim Counting :=
  { source := treatySrc "čl. 41 st. 3"
    enacted := 20040101
    scope := fun c => c.jnaMilitaryInsured = true ∧ c.otherStateNationalOnly = true
    deontic := .duty fun _ k => leftToOtherState r k }

/-- RS čl. 37 st. 1 tač. a: "Poseban staž u dvostrukom trajanju računa se: a) borcu, pripadniku oružanih snaga
Socijalističke Federativne Republike Jugoslavije …, za vrijeme oružanih sukoba na teritoriji te države od 17. avgusta
1990. do 19. maja 1992. godine"; st. 3: "Poseban staž … utvrđuje Fond rješenjem, na osnovu pravosnažnog rješenja o
kategorizaciji borca."; čl. 38: "Period koji je rješenjem iz stava 3. člana 37. ovog zakona utvrđen u poseban staž u
dvostrukom trajanju ne računa se u staž osiguranja bez obzira na to da li je unesen u matičnu evidenciju Fonda."

Conditions encoded: a combatant member of the SFRY armed forces with a final RS categorisation (the period within
17 August 1990 – 19 May 1992 is the situation type's). Compliant: the Fund counts the period as special service in
double duration and not as insurance service. -/
def rsSpecialService : Norm Claim Counting :=
  { source := rsSrc "čl. 37 st. 1 tač. a, st. 3, čl. 38"
    enacted := 20120101
    scope := fun c => c.rsCategorisedCombatant = true
    deontic := .duty fun _ k => k.asSpecialService = true ∧ k.asInsuranceService = false }

/-- A national of Serbia only, a JNA officer insured as a military insured person from 1980 to 6 March 1992, who
fought in Croatia in 1991, holds a final RS categorisation as a combatant and claims an RS old-age pension in 2026 as a
civilian. -/
def witness : Claim := { jnaMilitaryInsured := true, otherStateNationalOnly := true, rsCategorisedCombatant := true }

/-- If 'pada na teret' moved the time itself, the two would collide on the witness. -/
theorem timeReading_collides : Collide (treaty .timeItself) rsSpecialService witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨⟨_, h₁⟩, h₂, _⟩ => Bool.noConfusion (h₁.symm.trans h₂)⟩

/-- On the treaty's own definitions ('period osiguranja', čl. 1 st. 1 tač. 12) the two never collide: counting the
period as RS special service and not as RS insurance service honours both. -/
theorem compatible (c : Claim) : ¬ Collide (treaty .insurancePeriod) rsSpecialService c :=
  fun ⟨_, _, h⟩ => h ⟨false, true⟩ ⟨show (false : Bool) = false from rfl, rfl, rfl⟩

/-- So, on the treaty's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (c : Claim) : ¬ GenuineConflictAt (treaty .insurancePeriod) rsSpecialService c :=
  fun h => compatible c h.1

end BihLaw.Findings.Bih0214
