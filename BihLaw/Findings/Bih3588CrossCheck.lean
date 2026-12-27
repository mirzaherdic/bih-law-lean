import BihLaw.Defeasible

/-!
# BIH-3588, second formalization (MH-2539)

Written from the claim and the articles alone. The norms are read as the court meets them when it fixes the sentence: it 'će učiniocu krivičnog djela odmjeriti kaznu u granicama
koje su zakonom propisane za to krivično djelo' (state čl. 48 st. 1; FBiH čl. 49 st. 1; RS čl. 52 st. 1, the same words). Each range is
therefore a permission (any length inside it may be chosen) and a duty (none outside it). 
Both codes punish the same attack: the state code applies to everyone who offends on the territory of BiH (čl. 8 st. 1), the
RS code to everyone who offends on its own (čl. 10 st. 1), and neither gives way to the other. The state code allows five years, the RS code asks for eight.
The aim ('ozbiljno zastrašivanje') and the gravity of the act ('može ozbiljno oštetiti državu') are for the court to
determine: they are open terms, and the theorem takes them as hypotheses.
-/

namespace BihLaw.Findings.Bih3588CrossCheck

/-- The kinds of act both lists name; the lists differ in the last three. -/
inductive Act where
  /-- 'napad na život osobe koji može prouzrokovati njezinu smrt'. -/
  | attackOnLife
  | attackOnIntegrity
  | hostageTaking
  | greatDamage
  | hijacking
  | weapons
  /-- Releasing dangerous matter, fire, explosion, flood. -/
  | dangerousMatter
  | supplyCut
  /-- A threat to do one of the acts above. -/
  | threat
  deriving Repr, DecidableEq

structure Situation where
  act : Act
  /-- For dangerous matter and supply cuts: human life was in fact endangered (state: 's posljedicom ugrožavanja'). -/
  lifeEndangered : Bool
  /-- For the same acts: endangering human life was the aim (RS: 's ciljem ugrožavanja'). -/
  aimEndangerLife : Bool
  inBiH : Bool
  inRS : Bool
  /-- The other aims of state čl. 201 st. 1: coercing the authorities of BiH, another government or an international
  organization, or destabilizing or destroying the basic structures of BiH, another country or an international organization. -/
  otherAimState : Bool
  /-- The other aims of the RS paragraph: coercing the authorities of Republika Srpska, or undermining its basic structures. -/
  otherRSAim : Bool
  /-- Somebody died of the act (the heavier paragraphs apply) or it caused great destruction (RS čl. 299 st. 3). -/
  graverResult : Bool
  /-- An adult, of sound mind, acting with intent, for whom no special rule on juveniles or young adults applies. -/
  ordinaryOffender : Bool
  /-- The offence was completed (not an attempt). -/
  completed : Bool
  /-- The court found a ground to go below the range (a statutory ground or 'osobito olakšavajuće okolnosti'). -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The prison sentence the court fixes, in months. -/
structure Sentence where
  months : Nat
  deriving Repr, DecidableEq

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

def stateFear : OpenTerm Situation :=
  { term := "s ciljem ozbiljnog zastrašivanja stanovništva"
    source := stateSrc "čl. 201 st. 1"
    decidedBy := "the criminal court that tries the offence"
    why := "Whether the offender aimed at intimidating the population, and seriously, is a finding of the court with no formal measure." }

def stateHarm : OpenTerm Situation :=
  { term := "s obzirom na svoju prirodu ili kontekst može ozbiljno oštetiti državu ili međunarodnu organizaciju"
    source := stateSrc "čl. 201 st. 5"
    decidedBy := "the criminal court that tries the offence"
    why := "No measure is given for when an act by its nature or context can seriously damage the state." }

def otherFear : OpenTerm Situation :=
  { term := "u cilju ozbiljnog zastrašivanja građana"
    source := rsSrc "čl. 299 st. 1"
    decidedBy := "the criminal court that tries the offence"
    why := "Whether the offender aimed at intimidating the citizens, and seriously, is a finding of the court with no formal measure." }

def otherHarm : OpenTerm Situation :=
  { term := "može nanijeti ozbiljnu štetu Republici Srpskoj"
    source := rsSrc "čl. 299 st. 1"
    decidedBy := "the criminal court that tries the offence"
    why := "No measure is given for when an act can do serious damage to Republika Srpska." }

/-- The act is on the state list (čl. 201 st. 5 tač. a to i). -/
def stateAct (s : Situation) : Prop :=
  (s.act = .dangerousMatter ∨ s.act = .supplyCut) → s.lifeEndangered = true

/-- The act is on the RS list (čl. 299 st. 1 tač. 1 to 8); a threat falls under st. 2. -/
def otherAct (s : Situation) : Prop :=
  s.act ≠ .threat ∧ ((s.act = .dangerousMatter ∨ s.act = .supplyCut) → s.aimEndangerLife = true)

/-- State čl. 201 st. 1: "Ko počini teroristički čin s ciljem ozbiljnog zastrašivanja stanovništva ili prisiljavanja organa vlasti
Bosne i Hercegovine, vlade druge zemlje ili međunarodne organizacije, da što izvrši ili ne izvrši, ili s ciljem ozbiljne
destabilizacije ili uništavanja osnovnih … struktura Bosne i Hercegovine, druge zemlje ili međunarodne organizacije, kaznit će
kaznom zatvora najmanje pet godina." 'Teroristički čin' is defined in st. 5 ('koju od sljedećih radnji, koja s obzirom na svoju
prirodu ili kontekst može ozbiljno oštetiti državu ili međunarodnu organizaciju'). Territory: čl. 8 st. 1. Death: st. 2 and 3. -/
def stateScope (s : Situation) : Prop :=
  s.inBiH = true ∧ s.ordinaryOffender = true ∧ s.completed = true ∧ s.graverResult = false ∧ stateAct s ∧
    stateHarm.Holds s ∧ (stateFear.Holds s ∨ s.otherAimState = true)

/-- RS čl. 299 st. 1: "Ko u cilju ozbiljnog zastrašivanja građana ili prisiljavanja organa vlasti Republike Srpske da nešto izvrše ili
ne izvrše, ili u cilju ozbiljnog narušavanja ili uništavanja osnovnih … struktura Republike Srpske, izvrši jedno od sljedećih djela
koje može nanijeti ozbiljnu štetu Republici Srpskoj: 1) napad na život lica koji može prouzrokovati njegovu smrt, … kazniće se kaznom
zatvora najmanje osam godina." Territory: čl. 10 st. 1. Threats: st. 2; death or great destruction: st. 3 and 4. -/
def otherScope (s : Situation) : Prop :=
  s.inRS = true ∧ s.ordinaryOffender = true ∧ s.completed = true ∧ s.graverResult = false ∧ otherAct s ∧
    otherHarm.Holds s ∧ (otherFear.Holds s ∨ s.otherRSAim = true)

/-- State čl. 49: 'Sud može učiniocu odmjeriti kaznu ispod granice propisane zakonom …'. -/
def stateMitigation : Exception Situation := ⟨stateSrc "čl. 49", fun s => s.mitigated = true⟩

/-- 'kaznom zatvora najmanje pet godina'; prison is at most 20 years (čl. 42 st. 1). -/
def stateRange : Norm Situation Sentence :=
  { source := stateSrc "čl. 201 st. 1", scope := stateScope, exceptions := [stateMitigation]
    deontic := .permission fun _ p => 60 ≤ p.months ∧ p.months ≤ 240 }

/-- 'kaznom zatvora najmanje osam godina'; prison is at most 30 years (čl. 46 st. 1). No exception for mitigation: čl. 54 st. 3
excludes it for 'terorizam – član 299'. -/
def rsRange : Norm Situation Sentence :=
  { source := rsSrc "čl. 299 st. 1", scope := otherScope
    deontic := .duty fun _ p => 96 ≤ p.months ∧ p.months ≤ 360 }

/-- An adult shoots at people in a public place in Republika Srpska to frighten the population. The shots could have killed; nobody
died. No aim but the fear, and no mitigating ground. -/
def witness : Situation :=
  { act := .attackOnLife, lifeEndangered := true, aimEndangerLife := true, inBiH := true, inRS := true
    otherAimState := false, otherRSAim := false, graverResult := false
    ordinaryOffender := true, completed := true, mitigated := false }

/-- The open terms of both paragraphs. -/
def terms : List (OpenTerm Situation) := [stateFear, stateHarm, otherFear, otherHarm]

theorem state_scope (h : Determined terms witness) : stateScope witness :=
  ⟨rfl, rfl, rfl, rfl, fun _ => rfl, h stateHarm (by simp [terms]), Or.inl (h stateFear (by simp [terms]))⟩

theorem other_scope (h : Determined terms witness) : otherScope witness :=
  ⟨rfl, rfl, rfl, rfl, ⟨by decide, fun _ => rfl⟩, h otherHarm (by simp [terms]), Or.inl (h otherFear (by simp [terms]))⟩

theorem state_applies (h : Determined terms witness) : stateRange.applies witness :=
  ⟨state_scope h, by simp [stateRange, stateMitigation, witness]⟩

theorem other_applies (h : Determined terms witness) : rsRange.applies witness :=
  ⟨other_scope h, by simp [rsRange]⟩

/-- **BIH-3588.** If the court determines the open terms so, five years are within the state range and below the RS minimum. The codes belong
to different legal orders and neither yields, so nothing settles the pair. -/
theorem conflict (h : Determined terms witness) : GenuineConflict stateRange rsRange :=
  ⟨witness, ⟨state_applies h, other_applies h, ⟨60⟩, by decide, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3588CrossCheck
