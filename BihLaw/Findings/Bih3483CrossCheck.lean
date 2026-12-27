import BihLaw.Defeasible

/-!
# BIH-3483, blind cross-check (MH-2548)

Independent second formalization, from the claim and the corpus text only. The situations are the offences of čl. 231 st. 1 or 2 for
which a court sentences: someone, for gain, organizes, takes part in or helps to organize games of chance without a licence (st. 1) or
games that pay only if further players join (st. 2). Both paragraphs compared presuppose that offence, so its marks are no condition of
one of them alone. Čl. 52 st. 1 binds the court to the range of the law.
-/

namespace BihLaw.Findings.Bih3483CrossCheck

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

/-- The basic offence: 'djela iz st. 1. i 2. ovog člana'. -/
inductive Game where
  /-- st. 1: 'igara na sreću za koje nije izdata dozvola nadležnog organa' -/
  | unlicensed
  /-- st. 2: 'dobit samo ako se u igru uključe i sljedeći učesnici' -/
  | pyramid

structure Situation where
  game : Game
  /-- The gain made and the damage caused, in fening. The code sets no amount for 'znatna'. -/
  gain : Nat
  damage : Nat
  /-- Fault for that consequence. -/
  fault : Fault
  /-- Whether an intended consequence is itself another offence (čl. 34). -/
  otherOffence : Bool
  /-- 'Ko se bavi vršenjem djela' -/
  occupation : Bool
  /-- Several acts joined into one continuing offence (čl. 57 st. 1). -/
  joined : Bool

/-- 'znatna imovinska korist' -/
def considerableGain : OpenTerm Situation where
  term := "znatna imovinska korist"
  source := kz "čl. 231 st. 3"
  decidedBy := "the criminal court"
  why := "The code gives no amount from which a gain is 'znatna' (čl. 123 defines 'imovinska korist' only)."

/-- 'znatna imovinska šteta' -/
def considerableDamage : OpenTerm Situation where
  term := "znatna imovinska šteta"
  source := kz "čl. 231 st. 3"
  decidedBy := "the criminal court"
  why := "The code gives no amount from which a damage is 'znatna'."

/-- Čl. 34: the graver penalty 'se može izreći ako je u odnosu na tu posljedicu učinilac postupao nehatno, a izuzetno i umišljajno
ako time nisu ostvarena obilježja nekog drugog krivičnog djela'. -/
def Answers (s : Situation) : Prop :=
  s.fault = .negligence ∨ (s.fault = .intent ∧ s.otherOffence = false)

/-- Čl. 57 st. 3: 'Ako produženo krivično djelo obuhvata različite oblike istog djela, produženo krivično djelo će se pravno
kvalifikovati kao najteže od tih krivičnih djela.' Acts joined into one continuing offence are judged by the graver form alone. -/
def continuing : Exception Situation where
  source := kz "čl. 57 st. 3"
  holds s := s.joined = true

/-- Čl. 231 st. 3: 'Ako je usljed djela iz st. 1. i 2. ovog člana ostvarena znatna imovinska korist ili je nanesena znatna imovinska
šteta, učinilac će se kazniti kaznom zatvora od jedne do osam godina i novčanom kaznom.' -/
def graver : Norm Situation Sentence where
  source := kz "čl. 231 st. 3, čl. 34, čl. 52 st. 1"
  scope s := (considerableGain.Holds s ∨ considerableDamage.Holds s) ∧ Answers s
  deontic := .permission fun _ c => 12 ≤ c.months ∧ c.months ≤ 96 ∧ c.fine = true

/-- Čl. 231 st. 5: 'Ko se bavi vršenjem djela iz ovog člana, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom.'
One act is enough (čl. 123 st. 1 tač. 22). -/
def occupational : Norm Situation Sentence where
  source := kz "čl. 231 st. 5, čl. 52 st. 1"
  scope s := s.occupation = true
  exceptions := [continuing]
  deontic := .duty fun _ c => 12 ≤ c.months ∧ c.months ≤ 60 ∧ c.fine = true

/-- Someone who lives from it organizes, once, games of chance without a licence and gains 500.000 KM, as they wanted. -/
def witness : Situation :=
  { game := .unlicensed, gain := 50000000, damage := 0, fault := .intent, otherOffence := false, occupation := true, joined := false }

/-- The same facts, by someone who does not make a living from it. -/
def amateur : Situation := { witness with occupation := false }

/-- The same facts, without fault for the size of the gain: only st. 5 applies. -/
def faultless : Situation := { witness with fault := .none }

/-- The conditions cross. That some gain is considerable without the occupation is asked of the court for `amateur`: the same gain. -/
theorem unsettled (h : considerableGain.Holds amateur) :
    ¬ Settled graver occupational ∧ ¬ Settled occupational graver :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := amateur)
      ⟨Or.inl h, by simp [Answers, amateur, witness]⟩ (by simp [occupational, amateur]))
    (not_moreSpecific_of (t := faultless)
      (by simp [occupational, faultless, witness]) (by simp [graver, Answers, faultless]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Whoever organizes unlicensed games as an occupation and gains 500.000 KM falls under st. 3 if the court finds that gain
considerable (for this offender, and for the same gain of one who does it once), and under st. 5 by the occupation. Eight years and a
fine are within st. 3 and three years above the ceiling of st. 5. -/
theorem conflict (hw : Determined [considerableGain] witness) (ha : Determined [considerableGain] amateur) :
    GenuineConflict graver occupational := by
  have h1 := hw _ (List.mem_singleton.2 rfl)
  have h2 := ha _ (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨⟨⟨Or.inl h1, ?_⟩, ?_⟩, ⟨rfl, ?_⟩, ⟨96, true⟩, ?_, ?_⟩, unsettled h2⟩
  · simp [Answers, witness]
  · simp [graver]
  · simp [occupational, continuing, witness]
  · simp
  · simp

/-- Control: if the graver paragraph took its cases from the other, nothing would collide. The text has no such clause; the reference
to the acts of the article points the other way. -/
theorem no_conflict_if_graver_first (s : Situation) :
    ¬ GenuineConflictAt graver
      { occupational with exceptions := [{ source := kz "čl. 231 st. 3", holds := graver.scope }] } s :=
  fun h => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- Control: nor if the paragraph on the occupation displaced the graver one. The text does not say so either. -/
theorem no_conflict_if_occupation_first (s : Situation) :
    ¬ GenuineConflictAt
      { graver with exceptions := [{ source := kz "čl. 231 st. 5", holds := occupational.scope }] } occupational s :=
  fun h => h.1.1.2 _ (List.mem_singleton.2 rfl) h.1.2.1.1

end BihLaw.Findings.Bih3483CrossCheck
