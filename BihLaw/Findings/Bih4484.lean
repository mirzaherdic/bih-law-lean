import BihLaw.Defeasible

/-!
# BIH-4484: a veteran who once used the priority in employment, Zapadnohercegovački kanton (**rejected**: the canton closes only its own priority, the federal one stays)

Formalized in MH-3794. The same question as BIH-4396 (Tuzlanski kanton), with the same answer.

Zapadnohercegovački kanton, Zakon o dopunskim pravima branitelja i članova njihovih obitelji (3/20 to 22/22):

* čl. 32 st. 3: 'Pravo na prioritet pri upošljavanju ne mogu ostvariti osobe koje su jednom iskoristile pravo prvenstva pri upošljavanju.'
* čl. 2: 'Dopunska prava u smislu ovog Zakona su prava koja osigurava županijsko Ministarstvo … svojim propisima, te jedinice lokalne samouprave i predstavljaju
  dopunu i nadogradnju osnovnih prava'; čl. 12 tač. e, čl. 30 tač. b: 'Pravo na prioritet u upošljavanju' is one of these supplementary rights.
* čl. 49 st. 1: 'Osobe iz članka 1. ovog Zakona, mogu ostvariti svoja prava samo pod uvjetom da ista ne mogu ostvariti po drugom osnovu.'

Federal laws, binding the bodies, institutions and public companies of a canton, city or municipality:

* Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (54/19 to 59/26) čl. 14 st. 1: 'Nezaposlena lica'; st. 2: 'dužni su prilikom prijema u radni odnos
  osigurati prednost licima iz člana 2. ovog zakona'; st. 4: 'pod jednakim uslovima';
* Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26) čl. 28a st. 1: the same for 'licima iz člana 1. ovog zakona'.

**The reading.** St. 3 does not say 'pravo iz stavka (1)', as the Tuzla law does, but it names the right by the words of čl. 30 tač. b, and čl. 2 and 12 make that a supplementary right
of this law, an addition to the basic ones. Čl. 49 st. 1 goes further: who can have a right on another ground has it on that ground and not under this law. So st. 3 closes the
canton's priority, and an employer that gives the federal one honours both (`both_honoured`). This is an inference from these provisions; no clause says 'the federal
priority stays'. If st. 3 forbade every priority, the pair would be a genuine conflict (`genuine_if_every_priority`).

Not covered: one post for which a veteran who used the priority competes with a person whom only the cantonal law prefers (`documentation/leads/mh-3311-zzh-families-veterans.md`).
-/

namespace BihLaw.Findings.Bih4484

open BihLaw

/-- A candidate for a job, and the employer. -/
structure Candidate where
  /-- a body, public institution or public company of the canton, a city or a municipality (in the lists of all three laws) -/
  publicEmployer : Bool
  /-- a demobilised veteran (54/19 čl. 2) -/
  demobilised : Bool
  /-- a person of čl. 1 of 33/04 (war invalids and families among them) -/
  ofVeteransLaw : Bool
  unemployed : Bool
  /-- as good as the other candidates -/
  equal : Bool
  /-- once used the priority in employment (cantonal čl. 32 st. 3) -/
  usedOnce : Bool
  deriving Repr

/-- The ground on which the employer gives priority, if any. -/
structure Priority where
  federal : Bool
  cantonal : Bool
  deriving Repr

def fedSrc (act gazette article : String) : Source := { jurisdiction := .fbih, rank := .law, act, gazette, article }

/-- 54/19 čl. 14 st. 1, 2, 4. -/
def demobilisedPriority : Norm Candidate Priority :=
  { source := fedSrc "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica" "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26"
      "čl. 14 st. 1, 2, 4"
    scope := fun s => s.publicEmployer = true ∧ s.demobilised = true ∧ s.unemployed = true ∧ s.equal = true
    deontic := .duty fun _ c => c.federal = true }

/-- 33/04 čl. 28a st. 1. It names no further condition. -/
def veteransPriority : Norm Candidate Priority :=
  { source := fedSrc "Zakon o pravima branilaca i članova njihovih porodica"
      "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26" "čl. 28a st. 1"
    scope := fun s => s.publicEmployer = true ∧ s.ofVeteransLaw = true
    deontic := .duty fun _ c => c.federal = true }

/-- Cantonal čl. 32 st. 3 with čl. 2, 12, 30 and 49 st. 1. Compliant: no priority under this law. -/
def cantonalBar : Norm Candidate Priority :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji"
        gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22", article := "čl. 32 st. 3" }
    scope := fun s => s.usedOnce = true
    deontic := .duty fun _ c => c.cantonal = false }

/-- Priority on the federal ground alone honours the three norms at once, for every candidate. -/
theorem both_honoured (s : Candidate) : ¬ Collide demobilisedPriority cantonalBar s ∧ ¬ Collide veteransPriority cantonalBar s :=
  ⟨fun hc => hc.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩, fun hc => hc.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩⟩

theorem not_genuine : ¬ GenuineConflict demobilisedPriority cantonalBar :=
  fun ⟨s, hg⟩ => (both_honoured s).1 hg.1

theorem not_genuine_veterans_law : ¬ GenuineConflict veteransPriority cantonalBar :=
  fun ⟨s, hg⟩ => (both_honoured s).2 hg.1

/-- The reading not taken: st. 3 forbids every priority, on whatever ground. -/
def barOfEveryPriority : Norm Candidate Priority :=
  { cantonalBar with deontic := .duty fun _ c => c.cantonal = false ∧ c.federal = false }

/-- Control: on that reading a veteran who got a fixed-term post by priority in 2021 and applies again has to be preferred and may not be. -/
theorem genuine_if_every_priority : GenuineConflict demobilisedPriority barOfEveryPriority :=
  ⟨⟨true, true, true, true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4484
