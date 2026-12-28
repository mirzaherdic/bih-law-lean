import BihLaw.Defeasible

/-!
# BIH-2530, second formalization (MH-2752)

The collective agreement for the staff of the ŽZH Ministry of the Interior (20/24) lets an organisational unit
shorten the daily rest of 12 hours, with the union's consent (čl. 13 st. 3). The labour laws of the canton and
of the Federation give at least 12 hours without a break (čl. 45 st. 1), which cannot be denied (čl. 46 st. 3).

Written from the corpus texts and the claim alone, before the first module was opened; `civilServantWitness` and its two theorems
were added after the comparison.
-/

namespace BihLaw.Findings.Bih2530CrossCheck

open BihLaw

/-- The three groups of staff the agreement covers (čl. 1 st. 1: 'policijskih službenika, državnih službenika i
namještenika uposlenih u Ministarstvu'). -/
inductive Staff where
  | policeOfficer
  | civilServant
  | namjestenik
  deriving DecidableEq, Repr

/-- The rest of one employee between two consecutive working days. -/
structure Rest where
  /-- Employed in the ŽZH Ministry of the Interior (agreement čl. 1 st. 2). -/
  inMinistry : Bool
  staff : Staff
  /-- Employed on the basis of an employment contract, or brought under the labour law by the law on the
  employee's status (labour laws čl. 6; police law čl. 97, civil service law čl. 54, law on namještenici čl. 2). -/
  underLabourLaw : Bool
  /-- The rest lies between two consecutive working days. -/
  betweenWorkingDays : Bool
  /-- 'rade u turnusu ili smjenama'. -/
  turnsOrShifts : Bool
  /-- 'uz suglasnost Sindikata'. -/
  unionConsent : Bool
  /-- The change covers all who work in turns or shifts in the unit. -/
  coversWholeUnit : Bool
  /-- 'rad na sezonskim poslovima' (labour laws čl. 45 st. 2). -/
  seasonal : Bool
  minor : Bool
  /-- Another law or a treaty in force regulates the daily rest differently (labour laws čl. 1). -/
  otherLawOrTreaty : Bool
  /-- The day of the rest, `YYYYMMDD`. -/
  day : Nat

/-- Hours of uninterrupted rest the unit gives. -/
abbrev Hours := Nat

def agreementAct : String :=
  "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .bylaw
  act := agreementAct
  gazette := "Narodne novine Županije Zapadnohercegovačke 20/24"
  article := "čl. 13 st. 3"

def cantonSource (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o radu"
  gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25"
  article := article

def fbihSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o radu"
  gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
  article := article

/-- 'ako im to omogućuje bolju efikasnost u radu': a judgment of the unit, which the union must agree to. -/
def betterEfficiency : OpenTerm Rest where
  term := "ako im to omogućuje bolju efikasnost u radu"
  source := agreementSource
  decidedBy := "the organisational unit of the ministry, with the consent of the Sindikat"
  why := "the agreement gives no measure of better efficiency"

/-- Agreement čl. 13 st. 3: 'Između dva radna dana u pravilu, djelatnik ima pravo na dnevni odmor u trajanju od 12
sati neprekidno. Iznimno, ustrojbene jedinice ovo vrijeme mogu skratiti ako im to omogućuje bolju efikasnost u radu
uz suglasnost Sindikata. Navedena promjena se mora odnositi na sve djelatnike koji rade u turnusu ili smjenama u toj
ustrojbenoj jedinici.'

Conditions: staff of the ministry (čl. 1), rest between two working days, better efficiency (open term), the
union's consent, a change for all who work in turns or shifts, the employee among them; and the term of the
agreement: in force on 11. 9. 2024 (čl. 67), valid for 24 months (čl. 62 st. 1). The further application for at most
90 days (čl. 62 st. 2) is left out, so the window is the narrower one. The permission: any rest shorter than 12 hours;
the article sets no lower limit. -/
def mayShorten : Norm Rest Hours where
  source := agreementSource
  enacted := 20240911
  scope s := s.inMinistry = true ∧ s.betweenWorkingDays = true ∧ betterEfficiency.Holds s ∧
    s.unionConsent = true ∧ s.coversWholeUnit = true ∧ s.turnsOrShifts = true ∧
    20240911 ≤ s.day ∧ s.day < 20260911
  deontic := .permission fun _ h => h < 12

/-- The labour laws' čl. 45 st. 1 with čl. 46 st. 3, the same in both: 'Radnik ima pravo na odmor između dva
uzastopna radna dana (dnevni odmor) u trajanju od najmanje 12 sati neprekidno.' 'Radniku se ne može uskratiti pravo
na … dnevni odmor …'. So the employer must give at least 12 hours.

Exceptions: seasonal work of an adult (čl. 45 st. 2: 10 hours; for minors 12), and another law or a treaty that
provides otherwise (čl. 1). A collective agreement is neither: čl. 19 st. 1 lets it set no less favourable right,
and čl. 46 st. 3 makes no exception for consent. -/
def restDuty (src : String → Source) (inForce : Nat) : Norm Rest Hours where
  source := src "čl. 45 st. 1, čl. 46 st. 3"
  enacted := inForce
  scope s := s.underLabourLaw = true ∧ s.betweenWorkingDays = true
  exceptions := [
    { source := src "čl. 45 st. 2", holds := fun s => s.seasonal = true ∧ s.minor = false },
    { source := src "čl. 1", holds := fun s => s.otherLawOrTreaty = true }]
  deontic := .duty fun _ h => 12 ≤ h

/-- The canton's law (11/17, published 10. 8. 2017, in force the next day, čl. 177). -/
def cantonRest : Norm Rest Hours := restDuty cantonSource 20170811

/-- The Federation's law (26/16, in force on 14. 4. 2016). -/
def fbihRest : Norm Rest Hours := restDuty fbihSource 20160414

/-- A namještenik of the ministry who works in shifts; on 1 June 2025 the unit, for better efficiency and with the
union's consent, shortens the rest between shifts for everyone who works in turns or shifts. The work is not
seasonal, the employee is an adult, and no other law regulates the daily rest: the law on namještenici has no rule on
it and sends to the canton's labour rules and collective agreements (čl. 2). -/
def witness : Rest where
  inMinistry := true
  staff := .namjestenik
  underLabourLaw := true
  betweenWorkingDays := true
  turnsOrShifts := true
  unionConsent := true
  coversWholeUnit := true
  seasonal := false
  minor := false
  otherLawOrTreaty := false
  day := 20250601

theorem agreement_applies (h : betterEfficiency.Holds witness) : mayShorten.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h, rfl, rfl, rfl, by decide, by decide⟩

theorem rest_applies (src : String → Source) (d : Nat) : (restDuty src d).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [restDuty, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem collide (src : String → Source) (d : Nat) (h : betterEfficiency.Holds witness) :
    Collide mayShorten (restDuty src d) witness :=
  ⟨agreement_applies h, rest_applies src d, 11, by decide, by decide⟩

/-- **The conflict with the canton's law.** In the witness situation the agreement allows a rest of 11 hours; the
law asks for 12. The agreement is below the law (čl. 140 st. 1: 'sukladno zakonu'), so its later date and
special subject do not settle the pair. It rests on the unit's judgment that efficiency improves. -/
theorem conflict (h : betterEfficiency.Holds witness) : GenuineConflict mayShorten cantonRest :=
  ⟨witness, collide _ _ h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **The conflict with the Federation's law**, in the same situation. -/
theorem conflict_fbih (h : betterEfficiency.Holds witness) : GenuineConflict mayShorten fbihRest :=
  ⟨witness, collide _ _ h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Added after the comparison with the first module: a civil servant instead of a namještenik, on 1 December 2025,
when čl. 19 of the canton's law had its text of 23/25. The law on namještenici names only 'županijski propisi o radu'
(čl. 2), so `conflict_fbih` needs `underLabourLaw` to be true of the federal law too; the civil service law (čl. 54)
sends to 'Zakon o radu, ostali zakoni', which reaches both laws. -/
def civilServantWitness : Rest := { witness with staff := .civilServant, day := 20251201 }

theorem collide_civil_servant (src : String → Source) (d : Nat) (h : betterEfficiency.Holds civilServantWitness) :
    Collide mayShorten (restDuty src d) civilServantWitness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h, rfl, rfl, rfl, by decide, by decide⟩,
    ⟨⟨rfl, rfl⟩, ?_⟩, 11, by decide, by decide⟩
  intro e he
  simp only [restDuty, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> simp [civilServantWitness, witness]

/-- Both labour laws, for a civil servant of the ministry (added after the comparison). -/
theorem conflict_civil_servant (h : betterEfficiency.Holds civilServantWitness) :
    GenuineConflict mayShorten cantonRest ∧ GenuineConflict mayShorten fbihRest :=
  ⟨⟨civilServantWitness, collide_civil_servant _ _ h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩,
   ⟨civilServantWitness, collide_civil_servant _ _ h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩⟩

/-- The canton's law is the one to apply (*lex superior*). -/
theorem canton_prevails (h : betterEfficiency.Holds witness) : Prevails cantonRest mayShorten witness :=
  (superior_beats_posterior (a := cantonRest) (b := mayShorten) rfl
    (show Rank.Above .law .bylaw by decide) (fun h => h) (fun h => h)
    (rest_applies _ _) (agreement_applies h)).2

/-- Control: in seasonal work the laws' 12 hours do not govern an adult, so this pair does not collide there. -/
theorem no_collision_seasonal (s : Rest) (hs : s.seasonal = true) (hm : s.minor = false) :
    ¬ Collide mayShorten cantonRest s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self .., hs, hm⟩

/-- Control: if another law (for a police officer, say, the police law) regulated the daily rest, nothing collides.
The police law announces a rest 'kako je određeno ovim Zakonom' (čl. 39) but has no rule on the daily one, and its
čl. 97 applies the labour law. -/
theorem no_collision_other_law (s : Rest) (hs : s.otherLawOrTreaty = true) :
    ¬ Collide mayShorten cantonRest s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), hs⟩

/-- The agreement with the last sentence of its čl. 3 st. 3 ('primjenjuje se za uposlenika najpovoljnije pravo') read
as giving way to the law. -/
def mayShortenYielding : Norm Rest Hours :=
  { mayShorten with yields := fun src => src.rank = .law }

/-- Control, the reading not taken: were that sentence a clause by which the agreement gives way, the pair would be
settled for the law. It speaks of what applies under a 'ugovor ili drugi pojedinačni akt', and a clause of the lower
act does not cure its own breach of čl. 19 st. 1. -/
theorem settled_if_agreement_yields : Settled cantonRest mayShortenYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (show Rank.bylaw ≠ Rank.law by decide)
  | posterior => exact absurd hp.2.1 (show Rank.bylaw ≠ Rank.law by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih2530CrossCheck
