import BihLaw.Defeasible

/-!
# BIH-3587, second formalization (MH-2539)

Written from the claim and the articles alone. The norms are read as the court meets them when it fixes the sentence: it 'će učiniocu krivičnog djela odmjeriti kaznu u granicama
koje su zakonom propisane za to krivično djelo' (state čl. 48 st. 1; FBiH čl. 49 st. 1; RS čl. 52 st. 1, the same words). Each range is
therefore a permission (any length inside it may be chosen) and a duty (none outside it). 
Both codes punish the same attack: the state code applies to everyone who offends on the territory of BiH (čl. 8 st. 1), the
FBiH code to everyone who offends on that of the Federation (čl. 12 st. 1), and neither gives way to the other. The FBiH code allows three years, the state code asks for five.
The aim ('ozbiljno zastrašivanje') and the gravity of the act ('može ozbiljno oštetiti državu') are for the court to
determine: they are open terms, and the theorem takes them as hypotheses.
-/

namespace BihLaw.Findings.Bih3587CrossCheck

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
  /-- For the same acts: endangering human life was the aim (FBiH: 's ciljem ugrožavanja'). -/
  aimEndangerLife : Bool
  inBiH : Bool
  inFBiH : Bool
  /-- The other aims of state čl. 201 st. 1: coercing the authorities of BiH, another government or an international
  organization, or destabilizing or destroying the basic structures of BiH, another country or an international organization. -/
  otherAimState : Bool
  /-- The other aims of the FBiH paragraph: coercing the authorities in the Federation, or undermining the basic structures of its units. -/
  otherFBiHAim : Bool
  /-- Somebody died of the act (the heavier paragraphs apply). -/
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

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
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
  { term := "s ciljem ozbiljnog zastrašivanja stanovništva"
    source := fbihSrc "čl. 201 st. 1"
    decidedBy := "the criminal court that tries the offence"
    why := "Whether the offender aimed at intimidating the population, and seriously, is a finding of the court with no formal measure." }

def otherHarm : OpenTerm Situation :=
  { term := "s obzirom na svoju prirodu ili okolnost može ozbiljno oštetiti državu ili međunarodnu organizaciju"
    source := fbihSrc "čl. 201 st. 4"
    decidedBy := "the criminal court that tries the offence"
    why := "No measure is given for when an act by its nature or context can seriously damage the state." }

/-- The act is on the state list (čl. 201 st. 5 tač. a to i). -/
def stateAct (s : Situation) : Prop :=
  (s.act = .dangerousMatter ∨ s.act = .supplyCut) → s.lifeEndangered = true

/-- The act is on the FBiH list (čl. 201 st. 4 tač. a to i). -/
def otherAct (s : Situation) : Prop :=
  ((s.act = .dangerousMatter ∨ s.act = .supplyCut) → s.aimEndangerLife = true)

/-- State čl. 201 st. 1: "Ko počini teroristički čin s ciljem ozbiljnog zastrašivanja stanovništva ili prisiljavanja organa vlasti
Bosne i Hercegovine, vlade druge zemlje ili međunarodne organizacije, da što izvrši ili ne izvrši, ili s ciljem ozbiljne
destabilizacije ili uništavanja osnovnih … struktura Bosne i Hercegovine, druge zemlje ili međunarodne organizacije, kaznit će
kaznom zatvora najmanje pet godina." 'Teroristički čin' is defined in st. 5 ('koju od sljedećih radnji, koja s obzirom na svoju
prirodu ili kontekst može ozbiljno oštetiti državu ili međunarodnu organizaciju'). Territory: čl. 8 st. 1. Death: st. 2 and 3. -/
def stateScope (s : Situation) : Prop :=
  s.inBiH = true ∧ s.ordinaryOffender = true ∧ s.completed = true ∧ s.graverResult = false ∧ stateAct s ∧
    stateHarm.Holds s ∧ (stateFear.Holds s ∨ s.otherAimState = true)

/-- FBiH čl. 201 st. 1: "Ko učini teroristički čin s ciljem ozbiljnog zastrašivanja stanovništva ili prisiljavanja organa vlasti u
Federaciji da što učini ili ne učini, ili s ciljem ozbiljnog narušavanja ili uništavanja osnovnih … struktura jedinica u Federaciji,
kaznit će kaznom zatvora najmanje tri godine." 'Teroristički čin' is defined in st. 4 ('koju od sljedećih namjernih radnji koja, s
obzirom na svoju prirodu ili okolnost može ozbiljno oštetiti državu ili međunarodnu organizaciju'). Territory: čl. 12 st. 1.
Death: st. 2 and 3. -/
def otherScope (s : Situation) : Prop :=
  s.inFBiH = true ∧ s.ordinaryOffender = true ∧ s.completed = true ∧ s.graverResult = false ∧ otherAct s ∧
    otherHarm.Holds s ∧ (otherFear.Holds s ∨ s.otherFBiHAim = true)

/-- State čl. 49: 'Sud može učiniocu odmjeriti kaznu ispod granice propisane zakonom …'. -/
def stateMitigation : Exception Situation := ⟨stateSrc "čl. 49", fun s => s.mitigated = true⟩

/-- FBiH čl. 50: 'Sud može učinitelju odmjeriti kaznu ispod granice propisane zakonom …'. -/
def fbihMitigation : Exception Situation := ⟨fbihSrc "čl. 50", fun s => s.mitigated = true⟩

/-- 'kaznom zatvora najmanje pet godina'; prison is at most 20 years (čl. 42 st. 1). -/
def stateRange : Norm Situation Sentence :=
  { source := stateSrc "čl. 201 st. 1", scope := stateScope, exceptions := [stateMitigation]
    deontic := .duty fun _ p => 60 ≤ p.months ∧ p.months ≤ 240 }

/-- 'kaznom zatvora najmanje tri godine'; prison is at most 20 years (čl. 43 st. 1). -/
def fbihRange : Norm Situation Sentence :=
  { source := fbihSrc "čl. 201 st. 1", scope := otherScope, exceptions := [fbihMitigation]
    deontic := .permission fun _ p => 36 ≤ p.months ∧ p.months ≤ 240 }

/-- An adult shoots at people in a public place in the Federation to frighten the population. The shots could have killed; nobody
died. No aim but the fear, and no mitigating ground. -/
def witness : Situation :=
  { act := .attackOnLife, lifeEndangered := true, aimEndangerLife := true, inBiH := true, inFBiH := true
    otherAimState := false, otherFBiHAim := false, graverResult := false
    ordinaryOffender := true, completed := true, mitigated := false }

/-- The open terms of both paragraphs. -/
def terms : List (OpenTerm Situation) := [stateFear, stateHarm, otherFear, otherHarm]

theorem state_scope (h : Determined terms witness) : stateScope witness :=
  ⟨rfl, rfl, rfl, rfl, fun _ => rfl, h stateHarm (by simp [terms]), Or.inl (h stateFear (by simp [terms]))⟩

theorem other_scope (h : Determined terms witness) : otherScope witness :=
  ⟨rfl, rfl, rfl, rfl, fun _ => rfl, h otherHarm (by simp [terms]), Or.inl (h otherFear (by simp [terms]))⟩

theorem state_applies (h : Determined terms witness) : stateRange.applies witness :=
  ⟨state_scope h, by simp [stateRange, stateMitigation, witness]⟩

theorem other_applies (h : Determined terms witness) : fbihRange.applies witness :=
  ⟨other_scope h, by simp [fbihRange, fbihMitigation, witness]⟩

/-- **BIH-3587.** If the court determines the open terms so, three years are within the FBiH range and below the state minimum. The codes belong
to different legal orders and neither yields, so nothing settles the pair. -/
theorem conflict (h : Determined terms witness) : GenuineConflict fbihRange stateRange :=
  ⟨witness, ⟨other_applies h, state_applies h, ⟨36⟩, by decide, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3587CrossCheck
