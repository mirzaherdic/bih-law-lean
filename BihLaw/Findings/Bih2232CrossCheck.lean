import BihLaw.Defeasible

/-!
# BIH-2232, blind cross-check (MH-1961)

Independent second formalization, from the claim and the corpus text only. Čl. 172 st. 4 (victim or hatred) and st. 6
(provoked rage) each take 'krivično djelo iz st. (1) do (3)' and give it another band. The offender is an adult who injures with
intent (negligence is st. 5). Čl. 49 st. 1 binds the court to the bands; mitigation (čl. 50, 51) lowers floors only, and the witness
sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2232CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The offender's state of mind when acting. 'Doveden … u jaku razdraženost ili prepast': either is enough. -/
structure Provocation where
  /-- 'namah', 'na mah' -/
  atOnce : Bool
  strongAgitation : Bool
  /-- 'prepast' -/
  fright : Bool
  /-- 'bez svoje krivnje' -/
  withoutOwnFault : Bool
  /-- caused by the victim's attack or ill-treatment -/
  byAttackOrIllTreatment : Bool
  /-- caused by the victim's grave insult ('teškim vrijeđanjem') -/
  byGraveInsult : Bool

/-- All the conditions of the provoked rage. -/
def Provocation.Met (p : Provocation) : Prop :=
  p.atOnce = true ∧ (p.strongAgitation = true ∨ p.fright = true) ∧ p.withoutOwnFault = true ∧
    (p.byAttackOrIllTreatment = true ∨ p.byGraveInsult = true)

/-- Attacked by the victim, the offender strikes back at once, enraged and frightened. No graded word ('jaka', 'teško') decides:
fright is enough, and so is an attack. -/
def provoked : Provocation :=
  { atOnce := true, strongAgitation := true, fright := true, withoutOwnFault := true, byAttackOrIllTreatment := true
    byGraveInsult := false }

/-- No provocation at all. -/
def calm : Provocation :=
  { atOnce := false, strongAgitation := false, fright := false, withoutOwnFault := false, byAttackOrIllTreatment := false
    byGraveInsult := false }

/-- The basic offence: 'krivično djelo iz st. (1) do (3)'. -/
inductive Injury where
  /-- st. 1: grievous bodily injury -/
  | grievous
  /-- st. 2: life endangered, an important organ destroyed, … -/
  | especiallyGrievous
  /-- st. 3: the injured person dies of the injury -/
  | fatal
  deriving DecidableEq

/-- Who is injured (čl. 2 st. 12, 15, 16). -/
inductive Victim where
  | familyMember
  /-- 'bliska osoba' who is no family member -/
  | closePerson
  | child
  | pregnantWoman
  /-- 'osoba posebno ranjiva zbog teže tjelesne ili duševne smetnje' -/
  | vulnerable
  | other
  deriving DecidableEq

structure Situation where
  injury : Injury
  victim : Victim
  /-- 'iz mržnje' (čl. 2 st. 11) -/
  outOfHatred : Bool
  provocation : Provocation

/-- The mark of st. 4. -/
def Aggravated (s : Situation) : Prop := s.victim ≠ .other ∨ s.outOfHatred = true

/-- St. 4, in months: 'od jedne do osam godina', 'od dvije do deset godina', 'od tri do 15 godina'. -/
def AggravatedBand : Injury → Nat → Prop
  | .grievous, m => 12 ≤ m ∧ m ≤ 96
  | .especiallyGrievous, m => 24 ≤ m ∧ m ≤ 120
  | .fatal, m => 36 ≤ m ∧ m ≤ 180

/-- St. 6, in months: 'za krivično djelo iz st. (1) i (2) … od tri mjeseca do tri godine, a … iz stava (3) … od šest mjeseci do
pet godina'. -/
def ProvokedBand : Injury → Nat → Prop
  | .grievous, m => 3 ≤ m ∧ m ≤ 36
  | .especiallyGrievous, m => 3 ≤ m ∧ m ≤ 36
  | .fatal, m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 172 st. 4: 'Ako je krivično djelo iz st. (1) do (3) ovog člana učinjeno prema djetetu ili trudnoj ženi ili članu porodice
ili bliskoj osobi ili prema osobi posebno ranjivoj … ili iz mržnje'. -/
def aggravated : Norm Situation Nat where
  source := kz "čl. 172 st. 4, čl. 49 st. 1"
  scope := Aggravated
  deontic := .permission fun s m => AggravatedBand s.injury m

/-- Čl. 172 st. 6: 'Ko krivično djelo iz st. (1) do (3) ovog člana učini na mah, doveden bez svoje krivnje u jaku razdraženost ili
prepast napadom, zlostavljanjem ili teškim vrijeđanjem od ozlijeđenog'. -/
def provokedInjury : Norm Situation Nat where
  source := kz "čl. 172 st. 6, čl. 49 st. 1"
  scope s := s.provocation.Met
  deontic := .duty fun s m => ProvokedBand s.injury m

/-- A person attacked by their brother strikes back at once in rage and fright and injures him grievously. -/
def witness (i : Injury) : Situation :=
  { injury := i, victim := .familyMember, outOfHatred := false, provocation := provoked }

/-- The conditions cross, and neither paragraph speaks of the other. -/
theorem unsettled : ¬ Settled aggravated provokedInjury ∧ ¬ Settled provokedInjury aggravated :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness .grievous with provocation := calm })
      (by simp [aggravated, Aggravated, witness]) (by simp [provokedInjury, Provocation.Met, calm]))
    (not_moreSpecific_of (t := { witness .grievous with victim := .other })
      (by simp [provokedInjury, Provocation.Met, provoked, witness]) (by simp [aggravated, Aggravated, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- For each of the three basic offences: a sentence of eight years is within st. 4 and above every ceiling of st. 6. -/
theorem conflict_for_each_injury (i : Injury) : GenuineConflictAt aggravated provokedInjury (witness i) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 96, ?_, ?_⟩, unsettled⟩
  · simp [aggravated, Aggravated, witness]
  · simp [aggravated]
  · simp [provokedInjury, Provocation.Met, provoked, witness]
  · simp [provokedInjury]
  · cases i <;> simp [witness, AggravatedBand]
  · cases i <;> simp [witness, ProvokedBand]

/-- The witness: a person attacked by their brother strikes back at once, in rage and fright, and injures him grievously. The
brother is a 'član porodice' (čl. 2 st. 15), so st. 4 applies; the act is done 'na mah' after the victim's attack, so st. 6 does. -/
theorem conflict : GenuineConflict aggravated provokedInjury := ⟨witness .grievous, conflict_for_each_injury .grievous⟩

/-- Control: if st. 6, which names st. 1 to 3 and not st. 4, left out the offences of st. 4, nothing would collide. The text does
not say so: an injury of a family member is still 'krivično djelo iz st. (1)', the words st. 4 itself uses. -/
theorem no_conflict_if_st6_leaves_out_st4 (s : Situation) :
    ¬ GenuineConflictAt aggravated
      { provokedInjury with exceptions := [{ source := kz "čl. 172 st. 4", holds := Aggravated }] } s :=
  fun h => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- Control: nor if st. 4 gave way to the provoked rage. St. 4 has no such words either. -/
theorem no_conflict_if_st4_leaves_out_st6 (s : Situation) :
    ¬ GenuineConflictAt
      { aggravated with exceptions := [{ source := kz "čl. 172 st. 6", holds := fun t => t.provocation.Met }] }
      provokedInjury s :=
  fun h => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

end BihLaw.Findings.Bih2232CrossCheck
