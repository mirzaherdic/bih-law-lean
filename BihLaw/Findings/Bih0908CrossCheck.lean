import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0908, cross-check (MH-1169)

Second formalization, written without reading `BihLaw.Findings.Bih0908` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1169 and the texts in
`corpus/canton-srednjobosanski/zakon-o-unutarnjim-poslovima/` (Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02,
2/03, 4/05), `corpus/canton-srednjobosanski/zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna/` and
`corpus/fbih/zakon-o-penzijskom-i-invalidskom-osiguranju/` (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26).

**The texts.**

* Cantonal čl. 64: "Kada to interes službe zahtijeva, djelatniku Ministarstva koji ima najmanje 20 godina mirovinskog staža, od
  čega najmanje 10 godina efektivno provedenih na poslovima i zadacima na kojima se staž osiguranja računa u uvećanom trajanju
  može, i bez njegova pristanka, prestati radni odnos sa pravom na starosnu mirovinu i prije ispunjenja općih uvjeta za sticanje
  starosne mirovine."
* Federal čl. 4 st. 2: "Prava iz penzijskog i invalidskog osiguranja ostvaruju se i koriste pod uslovima propisanim ovim zakonom."
* Federal čl. 40: "Pravo na starosnu penziju ima osiguranik kada navrši 65 godina života i najmanje 15 godina staža osiguranja,
  odnosno najmanje 20 godina penzijskog staža ili kada navrši 40 godina staža osiguranja bez obzira na godine života."
* Federal čl. 41: the age limit "snižava se za ukupno uvećanje staža"; čl. 42 st. 2: "najviše do 45 godina života".
* Federal čl. 142 and 143 (men, women: a lower age with a long insurance service, by calendar year) and čl. 144 (40 years of
  pension service: the limit falls by the special service, "a ne više od 58 godina života").

**Reading.** Whoever is dismissed under čl. 64 has the right to an old-age pension at once, whether or not the general conditions
are met. Federal čl. 4 st. 2 with čl. 40 to 42 and 142 to 144 is a closed list: the insurer (čl. 7 st. 1) grants the pension
when one of them is met, and refuses it otherwise. All of them are encoded, so that the witness fails every one.

**Clauses that might reconcile the two, and do not.**

* Federal čl. 34 lets a cantonal law regulate the jobs with increased service and the degree of increase, not the conditions of
  the pension. The degree is at most 50% (čl. 30 st. 2); the witness has the whole of it.
* Federal čl. 129 st. 1 tač. a has the Federation's budget cover "prava ostvarenih na osnovu posebnih propisa o povoljnijem
  penzionisanju". It finances such rights and lays down no condition for a pension; it does not say that the pension law gives way,
  nor that a canton may grant rights at the Federation's cost.
* Cantonal čl. 55 applies the general rules on pension insurance to the Ministry's staff "ako zakonom nije drugačije propisano";
  čl. 64 is such a provision, so čl. 55 does not displace it.
* Cantonal Zakon o policijskim službenicima čl. 137 st. 1 ended the earlier provisions on matters it regulates. It regulates the end of
  police officials' employment (čl. 122) and their pension (čl. 104a). Čl. 64 is therefore taken to stand only for the Ministry's
  other employees.

**Open term.** Whether 'interes službe zahtijeva' the termination is for the Ministry; the theorem takes it as a hypothesis.

**The witness.** An employee of the Ministry who is not a police official, a man aged 45, has 20 years of effective insurance service,
10 of them on jobs with service increased by half (so 25 years in all). In 2026 his employment is ended under čl. 64 and he claims
the old-age pension. His age limit under čl. 41 is 60.
-/

namespace BihLaw.Findings.Bih0908CrossCheck

open BihLaw

inductive Sex where
  | male
  | female
  deriving DecidableEq, Repr

/-- A claim for an old-age pension. Age and service are in months, completed on the day of the claim. -/
structure Situation where
  /-- 'djelatnik Ministarstva' (interior ministry of the canton) until the termination; so insured as an employee of a body
  of administration (federal čl. 11 tač. a) -/
  ministryEmployee : Bool
  /-- 'policijski službenik' (cantonal Zakon o policijskim službenicima, čl. 2) -/
  policeOfficial : Bool
  /-- the Ministry ended the employment under čl. 64 -/
  endedUnderArt64 : Bool
  /-- the claim was filed after the federal law entered into force (čl. 151, 153) -/
  claimUnderLaw2018 : Bool
  /-- calendar year of the claim -/
  year : Nat
  sex : Sex
  age : Nat
  /-- insurance service in effective duration (čl. 24) -/
  effective : Nat
  /-- the part of `effective` spent on jobs where the service counts increased (čl. 30) -/
  effectiveOnIncreasedJobs : Nat
  /-- 'uvećanje staža' (čl. 42 st. 1) -/
  increase : Nat
  /-- special service, as recognised in double duration (čl. 36) -/
  special : Nat
  deriving DecidableEq, Repr

namespace Situation

/-- 'staž osiguranja': effective and increased (čl. 23). -/
def insurance (s : Situation) : Nat := s.effective + s.increase

/-- 'penzijski staž': insurance service and special service (čl. 2 tač. d). -/
def pensionService (s : Situation) : Nat := s.insurance + s.special

/-- The data agree with each other: čl. 30 st. 2, an increase of at most 50%. -/
def Coherent (s : Situation) : Prop :=
  s.effectiveOnIncreasedJobs ≤ s.effective ∧ 2 * s.increase ≤ s.effectiveOnIncreasedJobs ∧ s.effective ≤ s.age

/-- 15 years of insurance service, or 20 of pension service (čl. 40). -/
def BasicService (s : Situation) : Prop := 15 * 12 ≤ s.insurance ∨ 20 * 12 ≤ s.pensionService

/-- čl. 40, with the age limit lowered by čl. 41 down to 45 at most (čl. 42 st. 2). -/
def Regular (s : Situation) : Prop :=
  (max (45 * 12) (65 * 12 - s.increase) ≤ s.age ∧ s.BasicService) ∨ 40 * 12 ≤ s.insurance

/-- čl. 142 (men, 2018 to 2026: 60 years 6 months and 35 years 6 months, each half a year more every year) and
čl. 143 (women, 2018 to 2036: from 55 years 6 months and 30 years 6 months). -/
def EarlyByYear (s : Situation) : Prop :=
  match s.sex with
  | .male => 2018 ≤ s.year ∧ s.year ≤ 2026 ∧ 726 + 6 * (s.year - 2018) ≤ s.age ∧
      426 + 6 * (s.year - 2018) ≤ s.insurance
  | .female => 2018 ≤ s.year ∧ s.year ≤ 2036 ∧ 666 + 6 * (s.year - 2018) ≤ s.age ∧
      366 + 6 * (s.year - 2018) ≤ s.insurance

/-- čl. 144: with 40 years of pension service, the limit falls by the special service, to 58 at most. -/
def EarlyBySpecialService (s : Situation) : Prop :=
  40 * 12 ≤ s.pensionService ∧ max (58 * 12) (65 * 12 - s.special) ≤ s.age

/-- Some condition of the federal law for an old-age pension is met. -/
def FederallyEntitled (s : Situation) : Prop :=
  s.Regular ∨ s.EarlyByYear ∨ s.EarlyBySpecialService

end Situation

/-- What the insurer decides on the claim. -/
inductive Decision where
  | grant
  | refuse
  deriving DecidableEq, Repr

def interiorSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

def pensionSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju"
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

def serviceInterest : OpenTerm Situation :=
  { term := "Kada to interes službe zahtijeva"
    source := interiorSrc "čl. 64"
    decidedBy := "Ministarstvo unutarnjih poslova Kantona Središnja Bosna, koje odlučuje o prestanku radnog odnosa"
    why := "no article says when the interest of the service requires that an employment end" }

/-- Cantonal čl. 64: the interest of the service, an employee of the Ministry, 20 years of pension service, 10 of them effective
on jobs with increased service, and the employment ended on that ground: 'sa pravom na starosnu mirovinu i prije ispunjenja
općih uvjeta'. Police officials are left out (Zakon o policijskim službenicima čl. 137 st. 1). -/
def cantonPension : Norm Situation Decision where
  source := interiorSrc "čl. 64"
  enacted := 19970314
  scope s := s.ministryEmployee = true ∧ s.policeOfficial = false ∧ s.endedUnderArt64 = true ∧ serviceInterest.Holds s ∧
    20 * 12 ≤ s.pensionService ∧ 10 * 12 ≤ s.effectiveOnIncreasedJobs
  deontic := .duty fun _ d => d = .grant

/-- Federal čl. 4 st. 2 with čl. 40 to 42 and 142 to 144: the pension is granted exactly when a condition of this law is met. -/
def federalPension : Norm Situation Decision where
  source := pensionSrc "čl. 4 st. 2, čl. 40"
  enacted := 20180301
  scope s := s.claimUnderLaw2018 = true
  deontic := .duty fun s d => d = .grant ↔ s.FederallyEntitled

def employee : Situation :=
  { ministryEmployee := true, policeOfficial := false, endedUnderArt64 := true, claimUnderLaw2018 := true, year := 2026
    sex := .male, age := 45 * 12, effective := 20 * 12, effectiveOnIncreasedJobs := 10 * 12, increase := 5 * 12
    special := 0 }

theorem employee_coherent : employee.Coherent := by
  simp [Situation.Coherent, employee]

/-- He meets none of the federal conditions: 45 years against 60 (čl. 41), 25 years of service against 40. -/
theorem employee_not_entitled : ¬ employee.FederallyEntitled := by
  simp [Situation.FederallyEntitled, Situation.Regular, Situation.EarlyByYear, Situation.EarlyBySpecialService,
    Situation.pensionService, Situation.insurance, employee, Nat.max_def]

/-- The norms collide wherever both govern and no federal condition is met, whatever the age and service. -/
theorem collide_of_not_entitled {s : Situation} (hc : cantonPension.scope s) (hf : federalPension.scope s)
    (hn : ¬ s.FederallyEntitled) : Collide cantonPension federalPension s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, fun _ h => hn (h.2.1 h.1)⟩

/-- If the interest of the service requires that the employee's work end, the cantonal law gives him the old-age pension at 45 with
25 years of service; the federal law, by which alone the right is acquired, denies it. Two legal orders, neither yields. -/
theorem conflict (h : Determined [serviceInterest] employee) : GenuineConflict cantonPension federalPension :=
  ⟨employee, collide_of_not_entitled ⟨rfl, rfl, rfl, h _ (List.Mem.head _), by decide, by decide⟩ rfl
    employee_not_entitled,
    unsettled_of_order_ne (by simp [cantonPension, federalPension, interiorSrc, pensionSrc]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0908CrossCheck
