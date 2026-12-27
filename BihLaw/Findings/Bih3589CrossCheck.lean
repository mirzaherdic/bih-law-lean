import BihLaw.Defeasible

/-!
# BIH-3589, second formalization (MH-2539)

Written from the claim and the articles alone. The norms are read as the court meets them when it fixes the sentence: it 'će učiniocu krivičnog djela odmjeriti kaznu u granicama
koje su zakonom propisane za to krivično djelo' (state čl. 48 st. 1; FBiH čl. 49 st. 1; RS čl. 52 st. 1, the same words). Each range is
therefore a permission (any length inside it may be chosen) and a duty (none outside it). 
State čl. 186 needs exploitation 'u državi u kojoj to lice nema prebivalište ili čiji nije državljanin'. RS čl. 145 and 146 have no such
condition and do not leave those cases out, so a foreign citizen trafficked in Republika Srpska falls under both codes (state čl. 8
st. 1, RS čl. 10 st. 1). Two collisions: `conflict` (an adult victim) and `conflict_child`.

A person under 18 is 'maloljetnik' in the state code (čl. 1 st. 14; čl. 186 st. 2 gives the age itself) and 'dijete kao žrtva' in the RS
code (čl. 123 st. 1 tač. 7). RS čl. 146 st. 1 is the form without force, deceit or abuse; with them st. 2 applies (at least eight
years), still below the state minimum of ten.

**After the comparison** (the first module was opened once this one was committed): added the exception for groups (state čl. 186a), which
this module had left out; the witnesses act alone, so nothing else changed.
-/

namespace BihLaw.Findings.Bih3589CrossCheck

/-- What was done with the victim. -/
inductive Act where
  /-- 'vrbuje'. -/
  | recruit
  /-- 'navodi' (only state čl. 186 st. 2). -/
  | induce
  /-- 'preveze'. -/
  | transport
  /-- 'preda'. -/
  | handOver
  /-- 'sakrije'. -/
  | hide
  /-- 'primi' (RS čl. 146: 'prihvati'). -/
  | receive
  /-- 'prebaci', 'proda', 'kupi', 'posreduje u prodaji', 'drži' (only the RS code). -/
  | rsOnly
  deriving Repr, DecidableEq

/-- How the offender got control of the victim. -/
inductive Means where
  | none
  /-- Force, threat, other coercion, abduction, fraud, deceit, abuse of power, influence or helplessness, payment for the
  consent of the person in control (both codes). -/
  | common
  /-- Abuse of trust, dependence or hardship (only the RS code). -/
  | rsOnly
  deriving Repr, DecidableEq

structure Situation where
  act : Act
  means : Means
  /-- The aim is exploitation of a kind both codes name (prostitution or other sexual exploitation, forced labour, slavery or
  servitude, removal of body parts). -/
  exploitation : Bool
  victimAge : Nat
  /-- The victim is a citizen of the state where the exploitation is meant to take place. -/
  victimCitizen : Bool
  /-- The victim has a residence ('prebivalište') there. -/
  victimResident : Bool
  inBiH : Bool
  inRs : Bool
  /-- An official acting on duty (state st. 3; RS čl. 145 st. 5, 146 st. 6). -/
  official : Bool
  /-- Serious injury, serious harm to health or death (state st. 6; RS čl. 145 st. 6, 146 st. 7). -/
  graverResult : Bool
  /-- Within an organized criminal group (state čl. 186a; RS čl. 145 st. 3, 146 st. 5). -/
  organizedGroup : Bool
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

/-- What every paragraph below asks of the offender and the case: the basic form of the offence. -/
def Basic (s : Situation) : Prop :=
  s.ordinaryOffender = true ∧ s.completed = true ∧ s.exploitation = true ∧ s.official = false ∧ s.graverResult = false

/-- 'u državi u kojoj to lice nema prebivalište ili čiji nije državljanin'. -/
def Foreign (s : Situation) : Prop := s.victimResident = false ∨ s.victimCitizen = false

/-- State čl. 49: the court may go below the range. -/
def stateMitigation : Exception Situation := ⟨stateSrc "čl. 49", fun s => s.mitigated = true⟩

/-- State čl. 186a st. 2: 'Ko počini krivično djelo u okviru grupe ili drugog udruženja' has its own range (added after the comparison). -/
def stateGroup : Exception Situation := ⟨stateSrc "čl. 186a", fun s => s.organizedGroup = true⟩

/-- RS čl. 53: the court may go below the range (čl. 54 st. 3 does not exclude it for čl. 145 and 146). -/
def rsMitigation : Exception Situation := ⟨rsSrc "čl. 53", fun s => s.mitigated = true⟩

/-- State čl. 186 st. 1: "Ko upotrebom sile ili prijetnjom upotrebe sile ili drugim oblicima prinude, otmicom, prevarom ili obmanom,
zloupotrebom ovlasti ili uticaja ili položaja bespomoćnosti ili davanjem ili primanjem isplata ili drugih koristi, kako bi privolio
lice koje ima kontrolu nad drugim licem, vrbuje, preveze, preda, sakrije ili primi lice u svrhu iskorištavanja tog lica u državi u
kojoj to lice nema prebivalište ili čiji nije državljanin kaznit će se kaznom zatvora od najmanje pet godina." St. 7 lists the
exploitation. A victim under 18 falls under st. 2 (`exceptions`). Prison is at most 20 years (čl. 42 st. 1). -/
def stateAdult : Norm Situation Sentence :=
  { source := stateSrc "čl. 186 st. 1"
    scope := fun s => s.inBiH = true ∧ Basic s ∧ Foreign s ∧ s.means = .common ∧ s.act ≠ .induce ∧ s.act ≠ .rsOnly
    exceptions := [stateMitigation, stateGroup, ⟨stateSrc "čl. 186 st. 2", fun s => s.victimAge < 18⟩]
    deontic := .duty fun _ p => 60 ≤ p.months ∧ p.months ≤ 240 }

/-- State čl. 186 st. 2: "Ko vrbuje, navodi, preveze, preda, sakrije ili primi lice koje nije navršilo 18 godina života u svrhu
iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja, prisilnim radom … u državi u kojoj to lice nema
prebivalište ili čiji nije državljanin kaznit će se kaznom zatvora od najmanje deset godina." No means are asked for. -/
def stateMinor : Norm Situation Sentence :=
  { source := stateSrc "čl. 186 st. 2"
    scope := fun s => s.inBiH = true ∧ Basic s ∧ Foreign s ∧ s.victimAge < 18 ∧ s.act ≠ .rsOnly
    exceptions := [stateMitigation, stateGroup]
    deontic := .duty fun _ p => 120 ≤ p.months ∧ p.months ≤ 240 }

/-- RS čl. 145 st. 1: "Ko silom, prijetnjom ili drugim oblicima prinude, otmicom, prevarom ili obmanom, zloupotrebom ovlaštenja ili
uticaja, odnosa povjerenja, zavisnosti ili bespomoćnosti, teških prilika drugog lica, davanjem ili primanjem novca … vrbuje, preveze,
prebaci, preda, proda, kupi, posreduje u prodaji, sakrije, primi ili drži drugo lice, a u cilju iskorištavanja …, kazniće se kaznom
zatvora od tri do dvadeset godina." A child falls under čl. 146 (`exceptions`). -/
def rsAdult : Norm Situation Sentence :=
  { source := rsSrc "čl. 145 st. 1"
    scope := fun s => s.inRs = true ∧ Basic s ∧ s.organizedGroup = false ∧ s.means ≠ .none ∧ s.act ≠ .induce
    exceptions := [rsMitigation, ⟨rsSrc "čl. 146", fun s => s.victimAge < 18⟩]
    deontic := .permission fun _ p => 36 ≤ p.months ∧ p.months ≤ 240 }

/-- RS čl. 146 st. 1: "Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi
iskorištavanja …, kazniće se kaznom zatvora od pet do dvadeset godina." Force, deceit or abuse: st. 2 (`exceptions`). -/
def rsChild : Norm Situation Sentence :=
  { source := rsSrc "čl. 146 st. 1"
    scope := fun s => s.inRs = true ∧ Basic s ∧ s.organizedGroup = false ∧ s.victimAge < 18 ∧ s.act ≠ .induce
    exceptions := [rsMitigation, ⟨rsSrc "čl. 146 st. 2", fun s => s.means ≠ .none⟩]
    deontic := .permission fun _ p => 60 ≤ p.months ∧ p.months ≤ 240 }

/-- A foreign citizen aged 25 with no residence in BiH is recruited by force in Republika Srpska for prostitution there. -/
def adult : Situation :=
  { act := .recruit, means := .common, exploitation := true, victimAge := 25, victimCitizen := false, victimResident := false
    inBiH := true, inRs := true, official := false, graverResult := false, organizedGroup := false
    ordinaryOffender := true, completed := true, mitigated := false }

/-- A foreign citizen aged 16 is recruited there for the same purpose, without force, deceit or abuse. -/
def child : Situation := { adult with means := .none, victimAge := 16 }

/-- **BIH-3589**, adult victim: three years are within RS čl. 145 st. 1 and below the state minimum of five. Different legal orders,
and neither yields. -/
theorem conflict : GenuineConflict rsAdult stateAdult :=
  ⟨adult, ⟨⟨by simp [rsAdult, Basic, adult], by simp [rsAdult, rsMitigation, adult]⟩,
      ⟨by simp [stateAdult, Basic, Foreign, adult], by simp [stateAdult, stateMitigation, stateGroup, adult]⟩,
      ⟨36⟩, by decide, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **BIH-3589**, victim under 18: five years are within RS čl. 146 st. 1 and below the state minimum of ten. -/
theorem conflict_child : GenuineConflict rsChild stateMinor :=
  ⟨child, ⟨⟨by simp [rsChild, Basic, child, adult], by simp [rsChild, rsMitigation, child, adult]⟩,
      ⟨by simp [stateMinor, Basic, Foreign, child, adult], by simp [stateMinor, stateMitigation, stateGroup, child, adult]⟩,
      ⟨60⟩, by decide, fun hc => absurd hc.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a citizen with a residence in BiH, exploited there, is no victim of state čl. 186, so nothing collides. -/
theorem no_conflict_domestic (s : Situation) (hc : s.victimCitizen = true) (hr : s.victimResident = true) :
    ¬ GenuineConflictAt rsAdult stateAdult s ∧ ¬ GenuineConflictAt rsChild stateMinor s := by
  constructor <;> intro h <;> rcases h.1.2.1.1.2.2.1 with hf | hf
  · rw [hr] at hf; cases hf
  · rw [hc] at hf; cases hf
  · rw [hr] at hf; cases hf
  · rw [hc] at hf; cases hf

end BihLaw.Findings.Bih3589CrossCheck
