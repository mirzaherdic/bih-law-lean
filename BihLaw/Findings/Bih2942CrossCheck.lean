import BihLaw.Defeasible

/-!
# BIH-2942, blind cross-check (MH-2746)

Independent second formalization, from the claim and the corpus text only.
Čl. 75 st. 4 of the law of Srednjobosanski kanton lets the court ban trade in or repair of weapons for six to twelve months, for a multiple
repeat offender permanently. ZP čl. 32 stops at six months for a legal person (st. 4) and at one year for a natural person (st. 3).
Twelve months for a company (`conflict`) and a permanent ban on a craftsman (`conflict_permanent`) are allowed by the one and
outside the limits of the other.
-/

namespace BihLaw.Findings.Bih2942CrossCheck

/-- Who committed the misdemeanour. ZP čl. 2 st. 6 knows natural and legal persons; an 'obrtnik' is a natural person. -/
inductive Offender where
  | craftsman
  | responsiblePerson
  | legalPerson
  deriving DecidableEq

/-- How long the ban lasts, in months from finality. -/
inductive Length where
  | months (n : Nat)
  | permanent
  deriving DecidableEq

/-- One misdemeanour found proved and fined. -/
structure Situation where
  offender : Offender
  /-- at least 18: ZP čl. 40 st. 1 does not list čl. 32 among the articles applied to minors (added after the comparison, from the first
  module). No part for a legal person. -/
  adult : Bool
  /-- a misdemeanour of čl. 75 st. 1 of the cantonal law -/
  art75 : Bool
  /-- committed in Srednjobosanski kanton (cantonal law čl. 1) -/
  inCanton : Bool
  /-- a fine is imposed ('uz novčanu kaznu') -/
  fined : Bool
  /-- a state body acting under its own rules (cantonal law čl. 2 st. 3) -/
  stateBody : Bool

/-- FBiH Zakon o prekršajima at the article given. -/
def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article }

/-- The cantonal weapons law at the article given. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o nabavci, držanju i nošenju oružja i municije"
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22"
    article }

/-- Cantonal law čl. 75 st. 4: 'višestrukom povratniku'. -/
def multipleRepeater : OpenTerm Situation :=
  { term := "višestrukom povratniku"
    source := cantonLaw "čl. 75 st. 4"
    decidedBy := "sud koji odlučuje o prekršaju"
    why := "Neither the cantonal law nor the Zakon o prekršajima says how many earlier misdemeanours, or in what time, make one." }

/-- The readings of ZP čl. 32 the result depends on. -/
structure Reading where
  /-- the limits bind the court that applies the cantonal law, not only whoever lays measures down: st. 3 and 4 speak to 'Sud', čl. 12
  st. 2 keeps the prescribing body to 'u granicama koje određuje ovaj zakon', and čl. 113 st. 2 has this law applied where others are
  contrary to it -/
  bindsCourt : Bool
  /-- in st. 4 'u periodu do šest mjeseci' covers the ban on the activity too, and not only the 'druga ograničenja' named last -/
  periodCoversBan : Bool

/-- The reading `conflict` rests on. -/
def asRead : Reading := { bindsCourt := true, periodCoversBan := true }

/-- The lengths ZP čl. 32 allows. St. 3: 'Zabrana kažnjenoj osobi da obavlja određene poslove može se izreći u trajanju od tri mjeseca do jedne
godine' (a natural person); st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje
poslovnih prostorija ili nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u periodu do šest mjeseci'. -/
def Within (r : Reading) (o : Offender) (l : Length) : Prop :=
  match o with
  | .legalPerson => r.periodCoversBan = true → ∃ n, l = .months n ∧ n ≤ 6
  | _ => ∃ n, l = .months n ∧ 3 ≤ n ∧ n ≤ 12

/-- ZP čl. 32 st. 3 and 4: a ban, if imposed, stays within these lengths. It covers misdemeanours of cantonal laws (čl. 12 st. 1). Whether st. 3
reaches a responsible person, for whom st. 1 and 2 give no length, is open: such persons are left out. In force since 14. 8. 2014. Čl. 113
st. 2 ('drugi zakoni u Federaciji') names the norm to apply; across legal orders it does not remove the collision, so it is
quoted here and not written as `overrides`, which works within one order only. -/
def federal (r : Reading) : Norm Situation Length where
  source := zp "čl. 32 st. 3 i 4, čl. 12 st. 2, čl. 113 st. 2"
  enacted := 20140814
  scope s := r.bindsCourt = true ∧ (s.offender = .legalPerson ∨ (s.offender = .craftsman ∧ s.adult = true))
  deontic := .duty fun s l => Within r s.offender l

/-- Cantonal law čl. 75 st. 4: 'Za prekršaje iz stava (1) ovoga člana, uz novčanu kaznu, može se izreći i zaštitna mjera zabrana obavljanja
djelatnosti prometa, popravljanja i prepravljanja oružja ili vođenja civilnog strelišta, u trajanju od šest mjeseci do dvanaest mjeseci,
odnosno višestrukom povratniku i trajno.' St. 1 fines the legal person, st. 3 the responsible person and the 'obrtnik' for the same
misdemeanours. The issue is of October 2014, without a day; 1. 11. 2014 stands for the eighth day after it. -/
def cantonal : Norm Situation Length where
  source := cantonLaw "čl. 75 st. 4"
  enacted := 20141101
  scope s := s.art75 = true ∧ s.inCanton = true ∧ s.fined = true
  exceptions := [{ source := cantonLaw "čl. 2 st. 3", holds := fun s => s.stateBody = true }]
  deontic := .permission fun s l => (∃ n, l = .months n ∧ 6 ≤ n ∧ n ≤ 12) ∨ (l = .permanent ∧ multipleRepeater.Holds s)

/-- A company in Travnik trades in weapons without the approval of čl. 53 (čl. 75 st. 1 tač. s) and is fined. -/
def witness : Situation :=
  { offender := .legalPerson, adult := true, art75 := true, inCanton := true, fined := true, stateBody := false }

/-- A craftsman in Travnik repairs weapons against čl. 59 (čl. 75 st. 1 tač. v, st. 3) and is fined. -/
def craftsman : Situation := { witness with offender := .craftsman }

/-- A company in Travnik trades in weapons without an approval. The cantonal law allows a ban of twelve months; ZP čl. 32 st. 4 lets the
court forbid a legal person an activity for up to six. No finding of repeated misdemeanours is needed. -/
theorem conflict : GenuineConflict cantonal (federal asRead) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .months 12, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, zp, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [cantonal, witness]
  · simp [cantonal, witness]
  · simp [federal, asRead, witness]
  · simp [federal]
  · exact Or.inl ⟨12, rfl, by decide, by decide⟩
  · intro h
    obtain ⟨n, hn, h6⟩ := h rfl
    cases hn
    exact absurd h6 (by decide)

/-- A craftsman the court finds to be a 'višestruki povratnik': the cantonal law allows a permanent ban, ZP čl. 32 st. 3 one year at most.
This holds also if the six months of st. 4 do not cover the ban. -/
theorem conflict_permanent (b : Bool) (h : Determined [multipleRepeater] craftsman) :
    GenuineConflict cantonal (federal { bindsCourt := true, periodCoversBan := b }) := by
  refine ⟨craftsman, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .permanent, Or.inr ⟨rfl, h _ (by simp)⟩, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, zp, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [cantonal, craftsman, witness]
  · simp [cantonal, craftsman, witness]
  · simp [federal, craftsman, witness]
  · simp [federal]
  · rintro ⟨n, hn, _⟩
    cases hn

/-- Control: six months for the company keep to both laws. -/
theorem six_months_meets_both : Within asRead .legalPerson (.months 6) := fun _ => ⟨6, rfl, by decide⟩

/-- Control: if the limits of the ZP bound only whoever lays measures down, the court would face the cantonal lengths alone. -/
theorem no_conflict_if_legislator_only (b : Bool) :
    ¬ GenuineConflict cantonal (federal { bindsCourt := false, periodCoversBan := b }) := by
  rintro ⟨s, ⟨_, hb, _⟩, _⟩
  exact Bool.false_ne_true hb.1.1

/-- Control: if the six months covered only the 'druga ograničenja', a ban on a company would have no upper limit in the ZP and nothing
would collide for a legal person. -/
theorem no_collision_for_company_if_period_narrow (s : Situation) (h : s.offender = .legalPerson) :
    ¬ Collide cantonal (federal { bindsCourt := true, periodCoversBan := false }) s := by
  rintro ⟨_, _, l, _, hn⟩
  apply hn
  simp [Within, h]

/-- Control: a craftsman who is no multiple repeat offender can be banned only for lengths both laws allow. -/
theorem no_collision_for_first_time_craftsman (r : Reading) (s : Situation) (h : s.offender = .craftsman)
    (hr : ¬ multipleRepeater.Holds s) : ¬ Collide cantonal (federal r) s := by
  rintro ⟨_, _, l, hl, hn⟩
  apply hn
  rcases hl with ⟨n, rfl, h6, h12⟩ | ⟨_, hp⟩
  · simp only [Within, h]
    exact ⟨n, rfl, Nat.le_trans (by decide) h6, h12⟩
  · exact absurd hp hr

end BihLaw.Findings.Bih2942CrossCheck
