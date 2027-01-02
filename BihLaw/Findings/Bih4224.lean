import BihLaw.Defeasible

/-!
# BIH-4224 (rejected): prisoner who comes from liberty: what is counted for benefits outside the prison (RS house rules 58/20 čl. 56 st. 1 tač. 1) vs a share of the sentence must be served (RS law on the execution of sanctions čl. 142 st. 1 to 3)

Decided in MH-3681. Texts: the house rules from the page of the prison in Banja Luka, not the gazette page; the law is 63/18 with 55/23 and 29/26 applied in this project.

**The house rules**, čl. 56 st. 1: 'У вријеме издржане казне затвора као основ за одобравање погодности ван установе урачунава се: 1) преостали дио неиздржане казне затвора, умањен за вријеме које је провео у притвору за затворенике који на
издржавање казне долазе са слободе, 2) вријеме проведено у притвору када се затвореник упућује на издржавање казне затвора из притвора.'

**The law**, čl. 142: benefits outside 'mogu se odobravati' only 'nakon izdržane jedne polovine' (st. 1), 'jedne trećine' (st. 2), 'jedne četvrtine pravosnažno izrečene kazne zatvora' (st. 3). Detention counts into the sentence (Krivični zakonik čl. 59 st. 1).

**Why the claim fails.** Word for word, item 1 counts the time not served as time served. Then everyone who comes from liberty has reached every share on the first day (`literal_always_reached`). That cannot be what the item says:
* the time served needs no counting when it is the whole sentence, and taking detention off would make the prisoner who was detained longer worse off for no reason;
* st. 2 speaks of a prisoner who 'је већ стекао формалне услове', and čl. 57 says how the length of the sentence is worked out where there are several: both suppose that the share is still worked out;
* čl. 55 st. 1 has the director approve the benefits a prisoner may use 'у складу са Законом', and čl. 1 to 3 put the rulebook under that law.
What is left of the item is a rule on the base: the share is worked out from what remains to be served once detention is taken off. Whoever has served that share has also served the share the law asks for, so nothing it allows is too early (`not_genuine`).
This is an inference from badly written words, no clause. The literal reading is proved as a control (`conflict_if_literal`).

**What the base reading leaves.** With earlier detention it gives a later day than the law, which counts that detention whole. If the item were also a ban before that day, it would keep the director from what the law allows (`conflict_if_base_is_a_ban`). That is another
claim, on a reading the words do not give by themselves; the lead file keeps it.
-/

namespace BihLaw.Findings.Bih4224

open BihLaw

/-- Which paragraph of čl. 142 covers the prisoner. -/
inductive Class where
  | half | third | quarter
  deriving Repr, DecidableEq

/-- The share is one over this number. -/
def Class.den : Class → Nat
  | .half => 2
  | .third => 3
  | .quarter => 4

/-- A prisoner who asks for a regular benefit outside the prison. Times in days. -/
structure Prisoner where
  cls : Class
  /-- the sentence finally imposed -/
  sentence : Nat
  /-- detention before the sentence -/
  detention : Nat
  /-- time served since coming to the prison -/
  served : Nat
  /-- came to serve the sentence from liberty -/
  fromLiberty : Bool
  /-- a regular benefit (the extraordinary one is free of the share, čl. 142 st. 5) -/
  regular : Bool
  /-- sentence reduced by an amnesty (čl. 142 st. 10) -/
  amnesty : Bool
  deriving Repr

def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- The share of čl. 142 is reached, detention counted as prison. -/
def lawReached (s : Prisoner) : Prop := s.sentence ≤ s.cls.den * (s.served + s.detention)

/-- Base reading: the share of what remains after detention is served. -/
def baseReached (s : Prisoner) : Prop := s.sentence - s.detention ≤ s.cls.den * s.served

/-- Literal reading: the unserved rest, less detention, is added to the time served. -/
def literalReached (s : Prisoner) : Prop := s.sentence ≤ s.cls.den * (s.served + (s.sentence - s.served - s.detention))

/-- Čl. 142 st. 1 to 3 (quoted above). Conduct: whether the benefit is granted. Conditions: a regular benefit, no amnesty. -/
def share : Norm Prisoner Bool :=
  { source := law "čl. 142 st. 1, 2, 3"
    scope := fun s => s.regular = true
    exceptions := [{ source := law "čl. 142 st. 10", holds := fun s => s.amnesty = true }]
    deontic := .duty fun s c => c = true → lawReached s }

/-- House rules čl. 56 st. 1 tač. 1 (quoted above), with the way of counting as a parameter: once the share so counted is reached, the benefit may be granted. -/
def counting (reached : Prisoner → Prop) : Norm Prisoner Bool :=
  { source := rules "čl. 56 st. 1 tač. 1"
    scope := fun s => s.fromLiberty = true ∧ s.regular = true ∧ reached s
    deontic := .permission fun _ c => c = true }

/-- The finding fails: whoever has served the share of the remaining sentence has served the share of the law. -/
theorem not_genuine : ¬ GenuineConflict (counting baseReached) share := by
  rintro ⟨s, ⟨hp, _, _, _, hn⟩, _⟩
  apply hn
  intro _
  have h : s.sentence - s.detention ≤ s.cls.den * s.served := hp.1.2.2
  show s.sentence ≤ s.cls.den * (s.served + s.detention)
  cases hc : s.cls <;> simp only [hc, Class.den] at h ⊢ <;> omega

/-! ## Controls -/

/-- Without detention the base reading and the law give the same day. -/
theorem same_without_detention (s : Prisoner) (h : s.detention = 0) : baseReached s ↔ lawReached s := by
  simp [baseReached, lawReached, h]

/-- Read word for word, the item leaves čl. 142 nothing: without detention the share is reached on every day, the first included. -/
theorem literal_always_reached (s : Prisoner) (h : s.detention = 0) : literalReached s := by
  unfold literalReached
  cases hc : s.cls <;> simp only [Class.den] <;> omega

/-- Four years of prison, from liberty, no detention, one month served. -/
def witness : Prisoner := { cls := .quarter, sentence := 1460, detention := 0, served := 30, fromLiberty := true, regular := true, amnesty := false }

/-- The reading not taken: word for word, the house rules allow after a month what the law allows after a year. -/
theorem conflict_if_literal : GenuineConflict (counting literalReached) share := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, literal_always_reached witness rfl⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [share, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro h
    exact absurd (h rfl) (by unfold lawReached; decide)

/-- The law as a power: once its share is reached, the benefit may be granted. -/
def power : Norm Prisoner Bool :=
  { source := law "čl. 142 st. 1, 2, 3"
    scope := fun s => s.regular = true ∧ lawReached s
    deontic := .permission fun _ c => c = true }

/-- The base reading taken also as a ban before its day. -/
def baseBan : Norm Prisoner Bool :=
  { source := rules "čl. 56 st. 1 tač. 1"
    scope := fun s => s.fromLiberty = true ∧ s.regular = true
    deontic := .duty fun s c => c = true → baseReached s }

/-- Another claim: half a year of detention, then liberty, then half a year served of four years. The law allows the benefit, a base rule that is also a ban does not. -/
theorem conflict_if_base_is_a_ban : GenuineConflict power baseBan := by
  refine ⟨{ witness with detention := 183, served := 183 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by unfold lawReached; decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, rfl, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro h
  exact absurd (h rfl) (by unfold baseReached; decide)

end BihLaw.Findings.Bih4224
