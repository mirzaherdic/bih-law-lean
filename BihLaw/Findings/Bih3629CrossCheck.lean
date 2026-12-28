import BihLaw.Defeasible

/-!
# BIH-3629, blind cross-check (MH-2724)

Independent second formalization, from the claim and the corpus text only.

The victim is the perpetrator's own child, a member of the family as 'krvni srodnik u pravoj liniji' (čl. 2 st. 26), and under 18 (čl. 2
st. 13). So čl. 218 st. 4 is met by its second ground ('počinjeno prema djetetu'), and the conditions cross whether or not 'teško tjelesno ozlijeđen' in its
first ground covers an intended injury. The injuries are intended, the death is not.

Added after the comparison: whether there is one offence or two does turn on those words. If they reach only an injury not intended, čl. 218 leaves the
intended injury out and čl. 169 the family tie and the child, so there are two offences and `no_collision_if_two` applies. The finding stays a candidate.

Prison lasts from 30 days to 20 years (čl. 43 st. 1), which fills in a missing maximum. Sentences are counted in months.
-/

namespace BihLaw.Findings.Bih3629CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence, in months, once čl. 51 st. 1 is applied to a minimum of `m` months: ten years go down to five years (a), three years to
one (b), two years to six months (c), one year to three months (d), less than a year to 30 days, written as one month (e). -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi` (čl. 49 st. 1), the minimum lowered where čl. 50 is met. No rule lifts a maximum. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

inductive Injury where
  | noneOrLight
  /-- čl. 169 st. 1 -/
  | grievous
  /-- čl. 169 st. 3: danger to life, a vital part or organ destroyed or weakened for good, … -/
  | veryGrievous
  deriving DecidableEq

structure Situation where
  /-- 'član porodice' (čl. 2 st. 26) -/
  family : Bool
  /-- the victim is under 18 -/
  child : Bool
  /-- the spouse, partner or other parent of čl. 169 st. 2 -/
  partner : Bool
  /-- violence, insolent or reckless conduct that endangers peace, body or mind -/
  violence : Bool
  economicHarm : Bool
  injury : Injury
  /-- the injury was intended (čl. 169 st. 6 has the negligent one) -/
  intended : Bool
  /-- 'na mah, doveden bez svoje krivnje u jaku razdraženost' (čl. 169 st. 7, 8) -/
  rage : Bool
  hatred : Bool
  /-- the violence causes the victim's death -/
  death : Bool
  /-- the death comes from the injury -/
  deathOfInjury : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 169 st. 1: 'Ko drugog teško tjelesno povrijedi ili mu zdravlje teško naruši, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' The
other paragraphs take the graver and the milder cases. -/
def grievousInjury : Norm Situation Nat where
  source := kz "čl. 169 st. 1"
  scope s := s.injury ≠ .noneOrLight ∧ s.intended = true
  exceptions := [{ source := kz "čl. 169 st. 2", holds := fun s => s.partner = true },
    { source := kz "čl. 169 st. 3", holds := fun s => s.injury = .veryGrievous },
    { source := kz "čl. 169 st. 4", holds := fun s => s.hatred = true },
    { source := kz "čl. 169 st. 5", holds := fun s => s.deathOfInjury = true },
    { source := kz "čl. 169 st. 7", holds := fun s => s.rage = true }]
  deontic := .permission fun s p => InRange s.mitigating 6 60 p

/-- Čl. 169 st. 3: 'Ko drugog tjelesno povrijedi ili mu zdravlje naruši tako teško da je zbog toga doveden u opasnost život povrijeđenog ili je uništen
ili trajno i u znatnoj mjeri oslabljen koji važan dio njegovog tijela …, kaznit će se kaznom zatvora od jedne do deset godina.' -/
def veryGrievousInjury : Norm Situation Nat where
  source := kz "čl. 169 st. 3"
  scope s := s.injury = .veryGrievous ∧ s.intended = true
  exceptions := [{ source := kz "čl. 169 st. 5", holds := fun s => s.deathOfInjury = true },
    { source := kz "čl. 169 st. 7", holds := fun s => s.rage = true }]
  deontic := .permission fun s p => InRange s.mitigating 12 120 p

/-- Čl. 169 st. 5: 'Ako povrijeđeni umre zbog ozljede iz stavova od 1 do 4 ovoga člana, učinilac će se kazniti kaznom zatvora od jedne do dvanaest
godina.' -/
def fatalInjury : Norm Situation Nat where
  source := kz "čl. 169 st. 5, čl. 169 st. 1, 3"
  scope s := s.injury ≠ .noneOrLight ∧ s.intended = true ∧ s.deathOfInjury = true
  deontic := .permission fun s p => InRange s.mitigating 12 144 p

/-- Čl. 218 st. 1: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje porodice, ili mu
nanosi ekonomsku štetu'. St. 2 and 3 only add a common household, a weapon or a child who sees it. -/
def DomesticViolence (s : Situation) : Prop :=
  s.family = true ∧ (s.violence = true ∨ s.economicHarm = true)

/-- Čl. 218 st. 4: 'Ako je krivičnim djelom iz stavova od 1 do 3 ovoga člana član porodice teško tjelesno ozlijeđen ili mu je zdravlje teško narušeno,
ili ako je krivično djelo iz stavova od 1 do 3 ovoga člana počinjeno prema djetetu, učinilac će se kazniti kaznom zatvora od jedne do pet godina.' St. 5
takes the case with a death. -/
def domestic : Norm Situation Nat where
  source := kz "čl. 218 st. 4, čl. 218 st. 1, čl. 2 st. 13, 26"
  scope s := DomesticViolence s ∧ (s.child = true ∨ s.injury ≠ .noneOrLight)
  exceptions := [{ source := kz "čl. 218 st. 5", holds := fun s => s.death = true }]
  deontic := .duty fun s p => InRange s.mitigating 12 60 p

/-- Čl. 218 st. 5: 'Ako je krivičnim djelom iz stavova od 1 do 4 ovoga člana prouzrokovana smrt člana porodice, učinilac će se kazniti kaznom zatvora od
dvije do petnaest godina.' -/
def domesticDeath : Norm Situation Nat where
  source := kz "čl. 218 st. 5, čl. 218 st. 1, čl. 2 st. 26"
  scope s := DomesticViolence s ∧ s.death = true
  deontic := .duty fun s p => InRange s.mitigating 24 180 p

/-- A parent beats their own child and breaks its arm, on purpose. -/
def witness : Situation :=
  { family := true, child := true, partner := false, violence := true, economicHarm := false, injury := .grievous, intended := true
    rage := false, hatred := false, death := false, deathOfInjury := false, mitigating := false }

/-- The injury leaves the child without an eye. -/
def lasting : Situation := { witness with injury := .veryGrievous }

/-- The child dies of the injury, which the parent did not want. -/
def fatal : Situation := { witness with death := true, deathOfInjury := true }

/-- Only čl. 169: strangers. -/
def stranger : Situation := { witness with family := false }
def strangerLasting : Situation := { lasting with family := false }
def strangerFatal : Situation := { fatal with family := false }

/-- Only čl. 218: the child is beaten and not grievously injured. -/
def beaten : Situation := { witness with injury := .noneOrLight }
/-- Only čl. 218: the child dies fleeing from the violence, without a grievous injury inflicted by the parent. -/
def flight : Situation := { beaten with death := true }

theorem unsettled : ¬ Settled grievousInjury domestic ∧ ¬ Settled domestic grievousInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger) (by simp [grievousInjury, stranger, witness, DomesticViolence]) (by simp [domestic, stranger, witness, DomesticViolence]))
    (not_moreSpecific_of (t := beaten) (by simp [domestic, beaten, witness, DomesticViolence]) (by simp [grievousInjury, beaten, witness, DomesticViolence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_lasting : ¬ Settled veryGrievousInjury domestic ∧ ¬ Settled domestic veryGrievousInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := strangerLasting) (by simp [veryGrievousInjury, strangerLasting, lasting, witness, DomesticViolence]) (by simp [domestic, strangerLasting, lasting, witness, DomesticViolence]))
    (not_moreSpecific_of (t := beaten) (by simp [domestic, beaten, lasting, witness, DomesticViolence]) (by simp [veryGrievousInjury, beaten, lasting, witness, DomesticViolence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_death : ¬ Settled fatalInjury domesticDeath ∧ ¬ Settled domesticDeath fatalInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := strangerFatal) (by simp [fatalInjury, strangerFatal, fatal, beaten, witness, DomesticViolence]) (by simp [domesticDeath, strangerFatal, fatal, beaten, witness, DomesticViolence]))
    (not_moreSpecific_of (t := flight) (by simp [domesticDeath, flight, fatal, beaten, witness, DomesticViolence]) (by simp [fatalInjury, flight, fatal, beaten, witness, DomesticViolence]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The broken arm. Čl. 169 st. 1 allows eight months, below the one year of čl. 218 st. 4. -/
theorem conflict : GenuineConflict grievousInjury domestic := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 8, ?_, ?_⟩, unsettled⟩
  all_goals simp [grievousInjury, domestic, witness, InRange, DomesticViolence]

/-- The lost eye. Čl. 169 st. 3 allows eight years, above the five of čl. 218 st. 4. This does not depend on mitigation. -/
theorem conflict_lasting : GenuineConflict veryGrievousInjury domestic := by
  refine ⟨lasting, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 96, ?_, ?_⟩, unsettled_lasting⟩
  all_goals simp [veryGrievousInjury, domestic, lasting, InRange, witness, DomesticViolence]

/-- The death. Čl. 169 st. 5 allows 18 months, below the two years of čl. 218 st. 5. -/
theorem conflict_death : GenuineConflict fatalInjury domesticDeath := by
  refine ⟨fatal, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 18, ?_, ?_⟩, unsettled_death⟩
  all_goals simp [fatalInjury, domesticDeath, fatal, InRange, witness, DomesticViolence]

/-- The two maximums for the death part as well: 14 years keep čl. 218 st. 5 and exceed čl. 169 st. 5. -/
theorem death_ceiling (m : Bool) : InRange m 24 180 168 ∧ ¬ InRange m 12 144 168 := by cases m <;> simp [InRange, mitigatedFloor]

/-- Čl. 218 st. 4 by its first ground alone, an intended grievous injury of a family member. -/
def injuryGround : Norm Situation Nat :=
  { domestic with scope := fun s => DomesticViolence s ∧ s.injury ≠ .noneOrLight ∧ s.intended = true }

/-- Control: by its first ground alone čl. 218 st. 4 is narrower than čl. 169 st. 1 and prevails. The conflict rests on the ground of the
child, which asks for no injury. -/
theorem settled_injury_ground : Settled injuryGround grievousInjury :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro t h; simp [injuryGround, grievousInjury, witness, DomesticViolence] at h ⊢; simp [h],
     stranger, by simp [grievousInjury, stranger, witness, DomesticViolence], by simp [injuryGround, stranger, witness, DomesticViolence]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if the act were two offences (čl. 54 st. 1), each range would bound its own sentence and both could be kept. -/
theorem no_collision_if_two : ∃ c : Nat × Nat, InRange false 6 60 c.1 ∧ InRange false 12 60 c.2 := ⟨(8, 12), by simp [InRange]⟩

end BihLaw.Findings.Bih3629CrossCheck
