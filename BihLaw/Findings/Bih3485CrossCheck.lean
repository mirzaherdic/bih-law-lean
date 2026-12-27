import BihLaw.Defeasible

/-!
# BIH-3485, blind cross-check (MH-2548)

Independent second formalization, from the claim and the corpus text only. The situations are the offences of čl. 235 st. 1 for which
a court sentences: a loan or service, a disproportionate gain received or agreed, and the other's hardship exploited. Both paragraphs
compared presuppose that offence ('djelom iz stava 1.', 'djela zelenaštva'), so its marks are no condition of one of them alone.
Čl. 52 st. 1 binds the court to the range of the law.
-/

namespace BihLaw.Findings.Bih3485CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence. No prison: `months = 0`. -/
structure Sentence where
  months : Nat
  fine : Bool

/-- The offender's fault for the graver consequence (čl. 32, 33). -/
inductive Fault where
  | none
  | negligence
  | intent
  deriving DecidableEq

/-- An association on whose behalf the offence is committed. -/
structure Association where
  /-- its members, the organizer included -/
  members : Nat
  /-- 'udružila radi vršenja krivičnih djela za koja je propisana kazna zatvora od tri godine ili teža kazna' -/
  forGraveOffences : Bool

/-- Čl. 123 st. 1 tač. 10: 'organizovana kriminalna grupa je udruženje koje se sastoji od tri ili više lica koja su se udružila radi
vršenja krivičnih djela za koja je propisana kazna zatvora od tri godine ili teža kazna'. -/
def Association.Organised (g : Association) : Prop := 3 ≤ g.members ∧ g.forGraveOffences = true

structure Situation where
  /-- 'pribavljena imovinska korist', in fening: obtained, not only agreed -/
  gain : Nat
  /-- Fault for the amount of the gain. -/
  fault : Fault
  /-- Whether an intended gain of that amount is itself another offence (čl. 34). -/
  otherOffence : Bool
  /-- the association that committed the offence, if any -/
  association : Option Association
  /-- 'Ko se bavi vršenjem djela zelenaštva' -/
  occupation : Bool
  /-- Several acts joined into one continuing offence (čl. 57 st. 1). -/
  joined : Bool

/-- Čl. 34: the graver penalty 'se može izreći ako je u odnosu na tu posljedicu učinilac postupao nehatno, a izuzetno i umišljajno
ako time nisu ostvarena obilježja nekog drugog krivičnog djela'. -/
def Answers (s : Situation) : Prop :=
  s.fault = .negligence ∨ (s.fault = .intent ∧ s.otherOffence = false)

/-- Čl. 57 st. 3: 'Ako produženo krivično djelo obuhvata različite oblike istog djela, produženo krivično djelo će se pravno
kvalifikovati kao najteže od tih krivičnih djela.' Acts joined into one continuing offence are judged by the graver form alone. -/
def continuing : Exception Situation where
  source := kz "čl. 57 st. 3"
  holds s := s.joined = true

/-- Čl. 235 st. 4: 'Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 50.000 KM ili je djelo
izvršeno od strane organizovane kriminalne grupe, učinilac će se kazniti kaznom zatvora od tri do petnaest godina i novčanom kaznom.' -/
def graver : Norm Situation Sentence where
  source := kz "čl. 235 st. 4, čl. 34, čl. 123 st. 1 tač. 10, čl. 52 st. 1"
  scope s := (5000000 < s.gain ∧ Answers s) ∨ ∃ g, s.association = some g ∧ g.Organised
  deontic := .permission fun _ c => 36 ≤ c.months ∧ c.months ≤ 180 ∧ c.fine = true

/-- Čl. 235 st. 5: 'Ko se bavi vršenjem djela zelenaštva, kazniće se kaznom zatvora od dvije do dvanaest godina i novčanom kaznom.'
One act is enough (čl. 123 st. 1 tač. 22). -/
def occupational : Norm Situation Sentence where
  source := kz "čl. 235 st. 5, čl. 52 st. 1"
  scope s := s.occupation = true
  exceptions := [continuing]
  deontic := .duty fun _ c => 24 ≤ c.months ∧ c.months ≤ 144 ∧ c.fine = true

/-- A usurer by occupation, acting alone, gains 60.000 KM by one loan, as they wanted. -/
def witness : Situation :=
  { gain := 6000000, fault := .intent, otherOffence := false, association := none, occupation := true, joined := false }

/-- The other ground of st. 4: a usurer by occupation lends for an organised criminal group of four and gains 1.000 KM. -/
def inGroup : Situation := { witness with gain := 100000, association := some ⟨4, true⟩ }

/-- The conditions cross, both paragraphs stand in one act, and neither speaks of the other. -/
theorem unsettled : ¬ Settled graver occupational ∧ ¬ Settled occupational graver :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with occupation := false })
      (by simp [graver, Answers, witness]) (by simp [occupational, Answers, witness]))
    (not_moreSpecific_of (t := { witness with gain := 0 })
      (by simp [occupational, Answers, witness]) (by simp [graver, Answers, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A usurer by occupation gains 60.000 KM by one loan: st. 4 applies by the amount, st. 5 by the occupation. Fifteen years and a fine
are within st. 4 and above the ceiling of st. 5. -/
theorem conflict : GenuineConflict graver occupational := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨180, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [graver, Answers, witness]
  · simp [graver]
  · simp [occupational, witness]
  · simp [occupational, continuing, witness]
  · simp
  · simp

/-- The same through the organised criminal group. -/
theorem conflict_in_group : GenuineConflictAt graver occupational inGroup := by
  refine ⟨⟨⟨Or.inr ⟨⟨4, true⟩, rfl, ?_⟩, ?_⟩, ⟨?_, ?_⟩, ⟨180, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [Association.Organised]
  · simp [graver]
  · simp [occupational, inGroup, witness]
  · simp [occupational, continuing, inGroup, witness]
  · simp
  · simp

/-- Control: if the graver paragraph took its cases from the other, nothing would collide. The text has no such clause; the reference
to the acts of the article points the other way. -/
theorem no_conflict_if_graver_first (s : Situation) :
    ¬ GenuineConflictAt graver
      { occupational with exceptions := [{ source := kz "čl. 235 st. 4", holds := graver.scope }] } s :=
  fun h => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- Control: nor if the paragraph on the occupation displaced the graver one. The text does not say so either. -/
theorem no_conflict_if_occupation_first (s : Situation) :
    ¬ GenuineConflictAt
      { graver with exceptions := [{ source := kz "čl. 235 st. 5", holds := occupational.scope }] } occupational s :=
  fun h => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

end BihLaw.Findings.Bih3485CrossCheck
