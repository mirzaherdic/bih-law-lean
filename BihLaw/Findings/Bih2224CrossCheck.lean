import BihLaw.Defeasible

/-!
# BIH-2224, blind cross-check (MH-1955)

Independent second formalization, from the claim and the corpus text only. Čl. 222 st. 3 punishes violence in the family that grievously
injures the victim, or is done to a child, with one to five years; čl. 172 st. 4 punishes intended grievous injury of a member of the
family, a close person or a child with one to eight years, and the graver form with two to ten. The court must keep to the band laid
down for the offence (čl. 49 st. 1). The witnesses use a sentence above the ceiling of čl. 222, which mitigation (čl. 50, 51) never lifts.

Čl. 35 punishes negligence only where the law says so. Čl. 222 st. 3 speaks of a consequence of the offence ('ako je krivičnim djelom
… teško tjelesno ozlijeđena') and says nothing of intent as to it; the same words in st. 4 and čl. 172 st. 3 reach a death nobody intended.
-/

namespace BihLaw.Findings.Bih2224CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- A sentence of imprisonment in full months, the only main punishment of the paragraphs compared ('kaznom zatvora'). -/
abbrev Months := Nat

/-- The bodily harm done, as čl. 172 and 173 grade it. The victim survives (death: čl. 172 st. 3, čl. 222 st. 4). -/
inductive Harm where
  | none
  /-- 'lahko tjelesno ozlijedi ili mu zdravlje lahko naruši' (čl. 173 st. 1) -/
  | light
  /-- 'teško tjelesno ozlijedi ili mu zdravlje teško naruši' (čl. 172 st. 1) -/
  | grave
  /-- the graver harm of čl. 172 st. 2 (life in danger, an important organ destroyed, disfigurement, …) -/
  | gravest
  deriving DecidableEq

/-- 'teško tjelesno ozlijeđen(a)' or health 'teško narušeno', in either degree. -/
def Harm.Grievous (h : Harm) : Prop := h = .grave ∨ h = .gravest

/-- One act of an adult against one victim, who survives. -/
structure Situation where
  /-- 'fizičkim, seksualnim, psihičkim ili ekonomskim nasiljem ugrožava mir, tjelesnu, … cjelovitost' of the victim (čl. 222 st. 1),
  with or without a weapon (st. 2) -/
  violence : Bool
  /-- 'član porodice' or 'domaćinstva' or 'bliska osoba' (čl. 2 st. 15, 16; who shares or shared the household is family) -/
  close : Bool
  /-- 'dijete': under 18 (čl. 2 st. 12) -/
  child : Bool
  /-- 'trudna žena', a person 'posebno ranjiva', or an act 'iz mržnje' -/
  otherGround : Bool
  harm : Harm
  /-- the harm was intended, directly or eventually (čl. 37) -/
  harmIntended : Bool
  /-- 'na mah, doveden bez svoje krivnje u jaku razdraženost …' (čl. 172 st. 6) -/
  provoked : Bool

/-- Čl. 222 st. 3: 'kaznom zatvora od jedne do pet godina'. -/
def ViolenceBand (m : Months) : Prop := 12 ≤ m ∧ m ≤ 60

/-- Čl. 222 st. 3: 'Ako je krivičnim djelom iz st. (1) i (2) ovog člana, član porodice ili domaćinstva ili bliska osoba teško tjelesno
ozlijeđena ili joj je zdravlje teško narušeno ili ako je krivično djelo iz st. (1) i (2) ovog člana učinjeno prema djetetu'. -/
def domesticViolence : Norm Situation Months where
  source := kz "čl. 222 st. 3, čl. 222 st. 1, čl. 49 st. 1"
  scope s := s.violence = true ∧ s.close = true ∧ (s.harm.Grievous ∨ s.child = true)
  deontic := .duty fun _ m => ViolenceBand m

/-- Čl. 172 st. 4: for the offence of st. 1 'od jedne do osam godina', for that of st. 2 'od dvije do deset godina'. -/
def InjuryBand (h : Harm) (m : Months) : Prop :=
  match h with
  | .gravest => 24 ≤ m ∧ m ≤ 120
  | _ => 12 ≤ m ∧ m ≤ 96

/-- Čl. 172 st. 4: 'Ako je krivično djelo iz st. (1) do (3) ovog člana učinjeno prema djetetu ili trudnoj ženi ili članu porodice ili
bliskoj osobi ili prema osobi posebno ranjivoj … ili iz mržnje'. The injury is intended: the negligent one is st. 5. Exception: the
provoked offence of st. 6, with a band of its own. -/
def grievousInjury : Norm Situation Months where
  source := kz "čl. 172 st. 4, čl. 172 st. 1, čl. 172 st. 2, čl. 49 st. 1"
  scope s := s.harm.Grievous ∧ s.harmIntended = true ∧ (s.child = true ∨ s.close = true ∨ s.otherGround = true)
  exceptions := [{ source := kz "čl. 172 st. 6", holds := fun s => s.provoked = true }]
  deontic := .permission fun s m => InjuryBand s.harm m

/-- A father beats his ten-year-old child and breaks its arm, as he meant to. -/
def ownChild : Situation :=
  { violence := true, close := true, child := true, otherGround := false, harm := .grave, harmIntended := true, provoked := false }

/-- A husband beats his wife and breaks her arm, as he meant to. -/
def wife : Situation := { ownChild with child := false }

/-- Only čl. 222: a father terrorises his child with threats, without bodily harm. -/
def threats : Situation := { ownChild with harm := .none, harmIntended := false }

/-- Only čl. 172: a stranger breaks a child's arm. -/
def stranger : Situation := { ownChild with violence := false, close := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled grievousInjury domesticViolence ∧ ¬ Settled domesticViolence grievousInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger)
      (by simp [grievousInjury, stranger, ownChild, Harm.Grievous]) (by simp [domesticViolence, stranger, ownChild]))
    (not_moreSpecific_of (t := threats)
      (by simp [domesticViolence, threats, ownChild]) (by simp [grievousInjury, threats, ownChild, Harm.Grievous]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The child is a member of the father's family (čl. 2 st. 15), hurt by physical violence: čl. 222 st. 3 applies, both because the victim is
a child and because the injury is grievous. The injury is intended and done to a child and family member: čl. 172 st. 4. A sentence of six
years lies in the band of čl. 172 st. 4 and above the ceiling of čl. 222 st. 3. -/
theorem conflict : GenuineConflict grievousInjury domesticViolence := by
  refine ⟨ownChild, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled⟩ <;>
    simp [grievousInjury, domesticViolence, ownChild, Harm.Grievous, InjuryBand, ViolenceBand]

/-- The same for an adult victim, where čl. 222 st. 3 applies by the grievous injury alone. -/
theorem conflict_adult : GenuineConflictAt grievousInjury domesticViolence wife := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled⟩ <;>
    simp [grievousInjury, domesticViolence, wife, ownChild, Harm.Grievous, InjuryBand, ViolenceBand]

/-- With the graver injury (čl. 172 st. 2) nine years are open under čl. 172 st. 4. -/
theorem conflict_graver : GenuineConflictAt grievousInjury domesticViolence { wife with harm := .gravest } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 108, ?_, ?_⟩, unsettled⟩ <;>
    simp [grievousInjury, domesticViolence, wife, ownChild, Harm.Grievous, InjuryBand, ViolenceBand]

/-! ## The alternatives compared one by one -/

/-- Čl. 222 st. 3, the child alternative alone. -/
def violenceToChild : Norm Situation Months :=
  { domesticViolence with scope := fun s => s.violence = true ∧ s.close = true ∧ s.child = true }

/-- Čl. 222 st. 3, the grievous injury alternative alone. `inherent`: every intended injury counts as violence. `intentOnly`: the injury
must be intended. -/
def violenceWithInjury (inherent intentOnly : Bool) : Norm Situation Months :=
  { domesticViolence with
    scope := fun s => (s.violence = true ∨ (inherent = true ∧ s.harm ≠ .none ∧ s.harmIntended = true)) ∧ s.close = true ∧
      s.harm.Grievous ∧ (intentOnly = true → s.harmIntended = true) }

/-- Čl. 172 st. 4, the alternative 'članu porodice ili bliskoj osobi' alone. -/
def injuryOfClose : Norm Situation Months :=
  { grievousInjury with scope := fun s => s.harm.Grievous ∧ s.harmIntended = true ∧ s.close = true }

/-- Own child: the child alternative of čl. 222 and the family alternative of čl. 172 still cross (threats to the child; a wife injured),
however 'nasilje' and the intent as to the injury are read. -/
theorem conflict_child_alternative : GenuineConflictAt injuryOfClose violenceToChild ownChild := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := wife) ?_ ?_) (not_moreSpecific_of (t := threats) ?_ ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [injuryOfClose, violenceToChild, grievousInjury, domesticViolence, wife, threats, ownChild, Harm.Grievous, InjuryBand,
      ViolenceBand]

/-- A blow meant to hurt lightly, with a grievous injury not intended: čl. 222 st. 3, not čl. 172 st. 4. -/
def unintended : Situation := { wife with harmIntended := false }

/-- A son who must care for his mother means her health to break down and withholds her medicine (čl. 22, omission): čl. 172 st. 4, and no
violence. -/
def omission : Situation := { wife with violence := false }

/-- An adult: the injury alternative of čl. 222 and the family alternative of čl. 172 cross, each on one of the two cases above. -/
theorem conflict_injury_alternative : GenuineConflictAt injuryOfClose (violenceWithInjury false false) wife := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 72, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := omission) ?_ ?_) (not_moreSpecific_of (t := unintended) ?_ ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩ <;>
    simp [injuryOfClose, violenceWithInjury, grievousInjury, domesticViolence, wife, omission, unintended, ownChild, Harm.Grievous,
      InjuryBand, ViolenceBand]

/-- Control, adult victim: if every intended injury is violence, the family alternative of čl. 172 st. 4 is the narrower and prevails. -/
theorem settled_if_injury_is_violence : Settled injuryOfClose (violenceWithInjury true false) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨(fun s h => by
        obtain ⟨hg, hi, hc⟩ := h
        refine ⟨Or.inr ⟨rfl, ?_, hi⟩, hc, hg, fun h => by cases h⟩
        intro h0
        rcases hg with h | h <;> rw [h0] at h <;> cases h),
      unintended, by simp [violenceWithInjury, unintended, wife, ownChild, Harm.Grievous], by simp [injuryOfClose, unintended]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control, adult victim: if čl. 222 st. 3 asks for an intended injury and violence is a condition of its own, čl. 222 prevails. -/
theorem settled_if_intent_only : Settled (violenceWithInjury false true) injuryOfClose :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.2.2 rfl, h.2.1⟩,
      omission, by simp [injuryOfClose, omission, wife, ownChild, Harm.Grievous], by simp [violenceWithInjury, omission]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in its own
band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Months, InjuryBand .grave a ∧ ViolenceBand b :=
  ⟨72, 24, by simp [InjuryBand], by simp [ViolenceBand]⟩

end BihLaw.Findings.Bih2224CrossCheck
