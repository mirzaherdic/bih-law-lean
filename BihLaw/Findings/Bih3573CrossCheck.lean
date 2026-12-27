import BihLaw.Defeasible

/-!
# BIH-3573, blind cross-check (MH-2535)

Independent second formalization, from the claim and the corpus text only. Smuggling of persons by a member of a group for organised
crime: čl. 189 st. 3 names that very case (three to fifteen years); čl. 250 st. 2 covers any offence of such a member (at least five
years), and čl. 189a st. 3 says that čl. 250 is applied to the members of a group organised for smuggling persons.

The result turns on two questions of reading, so both answers to each are proved below:
whether the grounds of čl. 189 st. 3 are compared whole or one by one, and whether čl. 189a st. 3 is a rule of priority.
-/

namespace BihLaw.Findings.Bih3573CrossCheck

/-- The state Krivični zakon, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The single offence committed. -/
inductive Offence where
  /-- čl. 189 st. 1: takes migrants over the state border for gain; one to ten years -/
  | border
  /-- čl. 189 st. 2: makes the stay of smuggled persons possible; six months to five years -/
  | stay
  /-- another offence of a law of BiH, with its range in months -/
  | other (min max : Nat)
  deriving DecidableEq

def Offence.IsSmuggling : Offence → Prop
  | .border | .stay => True
  | .other _ _ => False

/-- The highest prison sentence that can be imposed, in months. -/
def Offence.max : Offence → Nat
  | .border => 120
  | .stay => 60
  | .other _ m => m

/-- The lowest one. -/
def Offence.min : Offence → Nat
  | .border => 12
  | .stay => 6
  | .other m _ => m

/-- One offence of one person, and the group behind it. -/
structure Situation where
  offence : Offence
  /-- committed as a member and within the group ('u sastavu', 'kao pripadnik') -/
  asMember : Bool
  /-- 'organizirana grupa' (čl. 1 st. 20, 21) -/
  organisedGroup : Bool
  /-- the parts of čl. 1 st. 22, 'grupa za organizirani kriminal' -/
  persons : Nat
  lasting : Bool
  byAgreement : Bool
  /-- the highest sentence for the offences the group aims at, in months -/
  aimMax : Nat
  aimsAtGain : Bool
  /-- the group was organised to commit the offence of čl. 189 (čl. 189a st. 1) -/
  forSmuggling : Bool
  abuseOfOffice : Bool
  /-- life, health or safety of the smuggled persons endangered, or exploitation or inhuman treatment -/
  endangersOrDegrades : Bool
  /-- a smuggled person died (čl. 189 st. 5) -/
  death : Bool

/-- Čl. 1 st. 22: 'grupa od tri ili više lica koja postoji u izvjesnom vremenskom periodu i koja djeluje sporazumno s ciljem izvršenja
jednog ili više krivičnih djela za koja se po zakonu može izreći kazna zatvora preko tri godine ili teža kazna, a radi sticanja
materijalne koristi'. -/
def CrimeGroup (s : Situation) : Prop :=
  3 ≤ s.persons ∧ s.lasting = true ∧ s.byAgreement = true ∧ 36 < s.aimMax ∧ s.aimsAtGain = true

/-- Conduct: the prison sentence for the offence, in months. -/
abbrev Months := Nat

/-- Čl. 189 st. 3: 'od tri do petnaest godina'. -/
def GraverBand (m : Months) : Prop := 36 ≤ m ∧ m ≤ 180

/-- Čl. 250 st. 2: 'najmanje pet godina'; at most twenty (čl. 42 st. 1). -/
def CrimeBand (m : Months) : Prop := 60 ≤ m ∧ m ≤ 240

/-- Čl. 189 st. 3: 'Ako je djelo iz stavova (1) i (2) ovog člana počinjeno u sastavu organizirane grupe ili grupe za organizirani
kriminal, zloupotrebom službenog položaja ili na način kojim se ugrožava život …'. Death has its own range (st. 5). -/
def graver : Norm Situation Months where
  source := kz "čl. 189 st. 3, čl. 189 st. 1, čl. 48 st. 1"
  scope s := s.offence.IsSmuggling ∧
    ((s.asMember = true ∧ (s.organisedGroup = true ∨ CrimeGroup s)) ∨ s.abuseOfOffice = true ∨ s.endangersOrDegrades = true)
  exceptions := [{ source := kz "čl. 189 st. 5", holds := fun s => s.death = true }]
  deontic := .duty fun _ m => GraverBand m

/-- Čl. 250 st. 2: 'Ko kao pripadnik grupe za organizirani kriminal učini krivično djelo propisano zakonom Bosne i Hercegovine za koje
se može izreći kazna zatvora pet godina ili teža kazna, ako za pojedino krivično djelo nije propisana teža kazna'. The clause at the
end is an exception. A range is heavier when its floor is above five years: none of čl. 189 is (st. 3 has a lower floor and a lower
ceiling, st. 5 the same floor). -/
def orgCrime : Norm Situation Months where
  source := kz "čl. 250 st. 2, čl. 189a st. 3, čl. 48 st. 1"
  scope s := s.asMember = true ∧ CrimeGroup s ∧ 60 ≤ s.offence.max
  exceptions := [{ source := kz "čl. 250 st. 2", holds := fun s => 60 < s.offence.min }]
  deontic := .permission fun _ m => CrimeBand m

/-- A member of a lasting group of four, formed by agreement to smuggle migrants for money, takes migrants over the state border.
Nobody is endangered. -/
def witness : Situation :=
  { offence := .border, asMember := true, organisedGroup := true, persons := 4, lasting := true, byAgreement := true
    aimMax := 120, aimsAtGain := true, forSmuggling := true, abuseOfOffice := false, endangersOrDegrades := false, death := false }

/-- Only čl. 189 st. 3: an official abuses the office alone. -/
def official : Situation := { witness with asMember := false, abuseOfOffice := true }

/-- Only čl. 250 st. 2: another offence of the group. -/
def otherOffence : Situation := { witness with offence := .other 12 120 }

/-- The group smuggled persons once; it was organised for something else. -/
def otherAimGroup : Situation := { witness with forSmuggling := false }

theorem graver_applies : graver.applies witness := by
  constructor <;> simp [graver, witness, Offence.IsSmuggling]

theorem orgCrime_applies : orgCrime.applies witness := by
  constructor <;> simp [orgCrime, witness, CrimeGroup, Offence.max, Offence.min]

/-- Eighteen years are within čl. 250 st. 2 and above the ceiling of čl. 189 st. 3. No mitigation comes into it. -/
theorem clash : Deontic.Clash graver.deontic orgCrime.deontic witness :=
  ⟨216, by simp [CrimeBand], by simp [GraverBand]⟩

theorem graver_not_narrower : ¬ MoreSpecific graver orgCrime :=
  not_moreSpecific_of (t := official) (by simp [graver, official, witness, Offence.IsSmuggling]) (by simp [orgCrime, official])

theorem orgCrime_not_narrower : ¬ MoreSpecific orgCrime graver :=
  not_moreSpecific_of (t := otherOffence) (by simp [orgCrime, otherOffence, witness, CrimeGroup, Offence.max])
    (by simp [graver, otherOffence, Offence.IsSmuggling])

/-- Reading 1: čl. 189 st. 3 compared whole, čl. 189a st. 3 no rule of priority. The member of the smuggling group falls under both
paragraphs, the conditions cross, and eighteen years are allowed by one and forbidden by the other. -/
theorem conflict : GenuineConflict graver orgCrime :=
  ⟨witness, ⟨graver_applies, orgCrime_applies, clash⟩,
    unsettled_within_act_of_incomparable rfl graver_not_narrower orgCrime_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The one ground of čl. 189 st. 3 at issue: 'u sastavu … grupe za organizirani kriminal'. -/
def groupLimb : Norm Situation Months :=
  { graver with scope := fun s => s.offence.IsSmuggling ∧ s.asMember = true ∧ CrimeGroup s }

theorem groupLimb_narrower : MoreSpecific groupLimb orgCrime := by
  refine ⟨?_, otherOffence, by simp [orgCrime, otherOffence, witness, CrimeGroup, Offence.max],
    by simp [groupLimb, otherOffence, Offence.IsSmuggling]⟩
  intro t ⟨ho, hm, hg⟩
  refine ⟨hm, hg, ?_⟩
  cases h : t.offence <;> simp [h, Offence.IsSmuggling, Offence.max] at ho ⊢

/-- Reading 2: grounds compared one by one, čl. 189a st. 3 left aside. Then čl. 189 st. 3 is the special rule and nothing is left. -/
theorem settled_if_limb_alone : Settled groupLimb orgCrime :=
  settled_specialis_within_act rfl rfl rfl groupLimb_narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 250 st. 2 with čl. 189a st. 3 read as a rule of priority: 'Na organizatora ili vođu organizirane grupe … koji su počinili djela
iz stava (1) ovog člana i njihove pripadnike primjenjuju se odredbe iz člana 250.' -/
def withPriority : Norm Situation Months :=
  { orgCrime with overrides := fun src => src = graver.source }

/-- Reading 3: one by one, and čl. 189a st. 3 a rule of priority. *Specialis* and the clause point opposite ways. -/
theorem conflict_if_limb_and_priority : GenuineConflict groupLimb withPriority := by
  refine ⟨witness, ⟨⟨?_, graver_applies.2⟩, orgCrime_applies, clash⟩, ?_, ?_⟩
  · simp [groupLimb, witness, Offence.IsSmuggling, CrimeGroup]
  · exact fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)
  · exact fun h => h.2 .specialis ⟨rfl, rfl, groupLimb_narrower⟩

/-- Reading 4: compared whole, and čl. 189a st. 3 a rule of priority. Then čl. 250 prevails and nothing is left. -/
theorem settled_if_priority : Settled withPriority graver := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact graver_not_narrower h.2.2
  | posterior => exact h.2.2.1 rfl
  | superior =>
    rcases h.1 with h | h | h
    · exact Nat.lt_irrefl _ h.2
    · exact absurd h.2.1 (by simp [graver, kz])
    · exact h
  | express => rcases h with h | h
               · exact h
               · exact h.1

/-- What čl. 189a st. 3 itself orders, for a group that is also one for organised crime: čl. 250 st. 2 for the smuggling by members of a
group organised for it. -/
def reference : Norm Situation Months :=
  { orgCrime with
    source := kz "čl. 189a st. 3, čl. 250 st. 2, čl. 48 st. 1"
    scope := fun s => orgCrime.scope s ∧ s.forSmuggling = true ∧ s.offence.IsSmuggling }

/-- Reading 5: čl. 189a st. 3 taken as a rule of its own is strictly narrower than čl. 189 st. 3, so čl. 250 would prevail without any
clause of priority, also against the one ground of čl. 189 st. 3. -/
theorem settled_if_reference_is_own_rule : Settled reference graver ∧ Settled reference groupLimb := by
  constructor
  · refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ⟨h.2.2, Or.inl ⟨h.1.1, Or.inr h.1.2.1⟩⟩, official, ?_, ?_⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · simp [graver, official, witness, Offence.IsSmuggling]
    · simp [reference, orgCrime, official]
  · refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ⟨h.2.2, h.1.1, h.1.2.1⟩, otherAimGroup, ?_, ?_⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · simp [groupLimb, otherAimGroup, witness, Offence.IsSmuggling, CrimeGroup]
    · simp [reference, otherAimGroup]

end BihLaw.Findings.Bih3573CrossCheck
