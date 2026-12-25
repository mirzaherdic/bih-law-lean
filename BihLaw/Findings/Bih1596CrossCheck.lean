import BihLaw.Defeasible

/-!
# BIH-1596, cross-check (MH-1460)

Kanton Zeničko-dobojski, Zakon o prostornom uređenju i građenju čl. 164 st. 1–2 (an inspector's decision against an unknown
investor is posted on the notice board and the appeal period runs from the day of posting), against the FBiH Zakon o
upravnom postupku čl. 92 and čl. 227 st. 2 (service by the notice board is deemed made once 15 days have passed since
the posting, and the appeal period runs from the day of service).

Written from the claim and the articles only, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih1596CrossCheck

open BihLaw

/-- What the authority knows of the investor. -/
inductive Investor where
  /-- 'investitor nepoznat'; ZUP čl. 92 "koje organu nisu poznate ili koje se ne mogu odrediti" -/
  | unknownPerson
  /-- a known person of unknown residence, 'nepoznato njegovo boravište' (ZUP čl. 85 st. 2) -/
  | unknownResidence
  /-- a known person who can be served -/
  | reachable
  deriving DecidableEq

/-- Whose inspector made the decision. -/
inductive Inspector where
  | cantonal
  | municipal
  | federal
  deriving DecidableEq

/-- An inspector's decision on building works. Days are numbered consecutively. -/
structure Situation where
  /-- in the inspection supervision of the canton's planning and building law -/
  underCantonalLaw : Bool
  inspector : Inspector
  /-- the building breaks the law ('suprotno planskom dokumentu, protivno odredbama zakona') -/
  unlawfulBuilding : Bool
  investor : Investor
  /-- the decision was put on the notice board of the inspection that issued it -/
  postedOnIssuerBoard : Bool
  /-- the day it was put there -/
  postedDay : Nat
  /-- a period longer than 15 days that the authority set for this service (ZUP čl. 92), if any -/
  longerPeriod : Option Nat

/-- The day from which the authority counts the appeal period (ZUP čl. 98 st. 2 leaves that day itself out, in the same
way whichever day it is). -/
abbrev StartDay := Nat

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o prostornom uređenju i građenju"
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26"
    article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
    article := article }

/-- The decision is open to appeal: čl. 166 st. 2 and 3 allow an appeal against the decision of the municipal or city and of the cantonal inspector. Both rules on the start of
the appeal period presuppose it, so it stands in both scopes. -/
def Appealable (s : Situation) : Prop := s.inspector = .cantonal ∨ s.inspector = .municipal

/-- When service by the notice board is deemed made, ZUP čl. 92: 15 days after the posting, or after the longer period
the authority set (a shorter one has no effect). -/
def servedDay (s : Situation) : Nat := s.postedDay + max 15 (s.longerPeriod.getD 15)

/-- Canton, čl. 164 st. 1: "Ako inspektor utvrdi da se građenje vrši suprotno planskom dokumentu, protivno odredbama zakona, pri čemu
je investitor nepoznat ili je nepoznato njegovo boravište, može donijeti rješenje i bez saslušanja investitora.
Inspektor će odgovarajuće rješenje i zaključak o dozvoli izvršenja oglasiti na oglasnoj ploči nadležne inspekcije, a
isto postaviti na građevini koja se gradi ili objektu kontrole."
st. 2: "Rok izvršenja mjera sadržanih u aktima iz stava (1) ovog člana kao i rok za žalbu počinje teći od dana
njihovog objavljivanja na oglasnoj ploči nadležnog inspekcijskog organa."

Conditions: unlawful building (against a planning document and the law); the investor, or the investor's residence, unknown;
the decision posted on the inspection's board. The appeal period is counted from the day of posting. -/
def fromPosting : Norm Situation StartDay :=
  { source := cantonSource "čl. 164 st. 1–2"
    scope := fun s => s.underCantonalLaw = true ∧ s.inspector ≠ .federal ∧ Appealable s ∧
      s.unlawfulBuilding = true ∧ (s.investor = .unknownPerson ∨ s.investor = .unknownResidence) ∧
      s.postedOnIssuerBoard = true
    deontic := .duty fun s d => d = s.postedDay }

/-- ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
dostavljanja rješenja." Čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu
odrediti, dostavljanje pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra
se da je dostavljanje pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ
koji je pismeno izdao ne odredi duži rok."

Conditions: an authority of the Federation, a canton, a city or a municipality deciding an administrative matter (čl. 1
st. 1: every inspector here; the canton's čl. 166 st. 1 says so of inspections); an appealable decision; a person the
authority does not know (a known person of unknown residence gets a temporary representative instead, čl. 85 st. 2);
posting on the board of the authority that issued the decision.

No clause gives way to a cantonal law: čl. 1 st. 2 lets cantons make only supplementary rules that "moraju biti
sukladna ovom zakonu", and čl. 2 lets only a "posebnim federalnim zakonom" depart from the ZUP. The words "ako zakonom
nije drugačije određeno" stand in čl. 227 st. 1, on the length of the period, not in st. 2 on its start. So `yields`
keeps its default. -/
def fromService : Norm Situation StartDay :=
  { source := fbihSource "čl. 92, čl. 227 st. 2"
    scope := fun s => Appealable s ∧ s.investor = .unknownPerson ∧ s.postedOnIssuerBoard = true
    deontic := .duty fun s d => d = servedDay s }

/-- A municipal inspector's decision against an unknown investor, posted on day 100; no longer period set. -/
def witness : Situation :=
  { underCantonalLaw := true, inspector := .municipal, unlawfulBuilding := true, investor := .unknownPerson
    postedOnIssuerBoard := true, postedDay := 100, longerPeriod := none }

theorem posting_before_service (s : Situation) : s.postedDay + 15 ≤ servedDay s := by
  unfold servedDay
  omega

/-- Wherever both rules govern they collide: no day is both the day of posting and one at least 15 days later. -/
theorem collide_of_scopes {s : Situation} (hc : fromPosting.scope s) (hf : fromService.scope s) :
    Collide fromPosting fromService s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, ?_⟩
  intro d ⟨(h1 : d = s.postedDay), (h2 : d = servedDay s)⟩
  have h : s.postedDay = servedDay s := h1.symm.trans h2
  have := posting_before_service s
  omega

/-- **The conflict.** A municipal inspector of Kanton Zeničko-dobojski finds unlawful building by an investor nobody can name and
posts the decision on the inspection's board on day 100. The cantonal law counts the appeal period from day 100. Under
the ZUP, which binds the same inspector, the decision is served only when 15 days have passed, on day 115, and the
period is counted from then. The laws belong to two legal orders and neither yields, so no reconciling rule decides:
the cantonal rule departs from a federal law it must comply with (ZUP čl. 1 st. 2). -/
theorem conflict : GenuineConflict fromPosting fromService :=
  ⟨witness,
    collide_of_scopes ⟨rfl, by decide, by exact Or.inr rfl, rfl, Or.inl rfl, rfl⟩ ⟨by exact Or.inr rfl, rfl, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- What it costs: the canton's appeal period is 15 days (čl. 166 st. 2). An appeal lodged on day 120 is late counted from
the posting and in time counted from service. -/
theorem appeal_late_or_in_time :
    witness.postedDay + 15 < 120 ∧ 120 ≤ servedDay witness + 15 := by decide

/-- Control: against a known investor whose residence is unknown nothing collides; ZUP čl. 92 does not govern the case. -/
theorem no_collision_unknown_residence (s : Situation) (h : s.investor = .unknownResidence) :
    ¬ Collide fromPosting fromService s := by
  intro hc
  have h2 : s.investor = .unknownPerson := hc.2.1.1.2.1
  rw [h] at h2
  cases h2

end BihLaw.Findings.Bih1596CrossCheck
