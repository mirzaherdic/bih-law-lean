import BihLaw.Defeasible

/-!
# BIH-3164, cross-check (MH-2774): an action against a general act of an institution of BiH

Written from the articles, before the first module was opened. All articles are of the state Zakon o upravnim sporovima unless named.

* Čl. 1: '… utvrđuju se pravila upravnog spora u kojem se odlučuje o zakonitosti pojedinačnih i općih konačnih upravnih akata donesenih na osnovu zakona pri vršenju
  javnih funkcija institucija Bosne i Hercegovine kojim se rješava o pravima i obavezama građana i pravnih lica.'
* Čl. 19 st. 2: 'Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe … primio pobijani konačni upravni akt ili rješenje, odnosno od dana objavljivanja
  pobijanog propisa.' Čl. 37 st. 1: 'Sud rješava spor presudom.'
* Čl. 8 st. 1: 'Upravni spor može se voditi samo protiv konačnog upravnog akta i konačnog akta Komisije …' St. 2: 'Konačni upravni akt, u smislu ovog zakona, jeste akt
  kojim nadležna institucija iz člana 4. ovog zakona, rješava o izvjesnom pravu ili obavezi građanina ili pravnog lica u nekoj upravnoj stvari'.
* Čl. 25 st. 1: 'Sud će rješenjem odbaciti tužbu ako utvrdi: … 2) da akt koji se tužbom osporava nije konačni upravni akt (član 8.)'.

**Is a general act a 'konačni upravni akt' of čl. 8?** By its words no: it decides on 'izvjesnom pravu ili obavezi' of a citizen or legal person 'u nekoj upravnoj
stvari', and an 'upravna stvar' is a matter in which an authority 'u upravnom postupku odlučuje o pravu, obavezi ili pravnom interesu stranke neposredno primjenjujući
zakone, druge propise i opće akte' (Zakon o upravnom postupku BiH čl. 19a st. 1): a general act is what is applied there. That law's definition is used here for the
same words in this law, an inference. The other reading, that čl. 1 widens the term, is `no_collision_if_definition_wide`.

**Does čl. 1 order anything?** It says what the court decides in the dispute whose rules follow, čl. 19 st. 2 opens a time limit for the action against a regulation, and
čl. 37 st. 1 has the court decide the dispute by judgment. Together: an admissible action against a general act gets a judgment. An inference too; if the word 'općih'
gave no action, nothing would collide (`no_collision_if_general_not_covered`).

An action for the administration's silence (čl. 9 st. 2, 21) contests no act and is outside the situation type; so is one withdrawn (čl. 23) or overtaken (čl. 27).
-/

namespace BihLaw.Findings.Bih3164CrossCheck

inductive Form where
  /-- 'pojedinačni' -/
  | individual
  /-- 'opći', 'propis' -/
  | general
  /-- No legal act: a letter, an opinion. -/
  | noAct
  deriving DecidableEq

inductive Author where
  /-- An institution of BiH in the meaning of čl. 4 (the Commission of čl. 8 st. 1 aside). -/
  | institution
  /-- Komisija za imovinske zahtjeve raseljenih lica i izbjeglica (čl. 4, 8 st. 1). -/
  | commission
  /-- An international administrator or institution of čl. 85 st. 1. -/
  | international
  | other
  deriving DecidableEq

/-- An action before the Court of BiH that contests a paper of some authority. -/
structure Action where
  form : Form
  author : Author
  final : Bool
  /-- 'donesenih na osnovu zakona pri vršenju javnih funkcija' (čl. 1). -/
  onLawInPublicFunction : Bool
  /-- It decides on rights and obligations of citizens and legal persons. -/
  decidesRights : Bool
  /-- Brought late or early (čl. 25 st. 1 tač. 1; čl. 19, 21). -/
  outOfTime : Bool
  /-- The claimant is not one whose right or interest, or whose office, čl. 2 names. Whether the act is of the right kind is left to tač. 2. -/
  unauthorised : Bool
  /-- It obviously does not touch the claimant's right or direct interest (tač. 3). -/
  noRightTouched : Bool
  /-- An appeal was open and was not used in time (tač. 4). -/
  appealNotUsed : Bool
  /-- A matter čl. 10 takes out (tač. 5). -/
  excludedMatter : Bool
  /-- Decided already (tač. 6). -/
  resJudicata : Bool
  /-- Defects of the action were not remedied (čl. 24 st. 2). -/
  irregular : Bool

/-- How the court ends the case. -/
inductive Outcome where
  /-- 'presuda' on the lawfulness of the act (čl. 37 st. 1, 2). -/
  | judgment
  /-- 'rješenjem odbaciti tužbu' (čl. 25). -/
  | rejection
  | other
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10", article }

/-- Čl. 8 st. 2 by its words: a certain right or obligation in some administrative matter, so an individual act. -/
def FinalActNarrow (s : Action) : Prop :=
  s.form = .individual ∧ (s.author = .institution ∨ s.author = .commission) ∧ s.final = true ∧ s.decidesRights = true

/-- Čl. 8 st. 2 widened by čl. 1: general acts that decide on rights count too. -/
def FinalActWide (s : Action) : Prop :=
  s.form ≠ .noAct ∧ (s.author = .institution ∨ s.author = .commission) ∧ s.final = true ∧ s.decidesRights = true

/-- The acts of čl. 1, for a set of forms. -/
def ActOfArticle1 (forms : Form → Prop) (s : Action) : Prop :=
  forms s.form ∧ (s.author = .institution ∨ s.author = .commission) ∧ s.final = true ∧
    s.onLawInPublicFunction = true ∧ s.decidesRights = true

/-- The other grounds on which the court ends the case without a judgment. -/
def otherBars : List (Exception Action) :=
  [ { source := src "čl. 25 st. 1 tač. 1", holds := fun s => s.outOfTime = true ∨ s.unauthorised = true },
    { source := src "čl. 25 st. 1 tač. 3", holds := fun s => s.noRightTouched = true },
    { source := src "čl. 25 st. 1 tač. 4", holds := fun s => s.appealNotUsed = true },
    { source := src "čl. 25 st. 1 tač. 5", holds := fun s => s.excludedMatter = true },
    { source := src "čl. 25 st. 1 tač. 6", holds := fun s => s.resJudicata = true },
    { source := src "čl. 24 st. 2", holds := fun s => s.irregular = true } ]

/-- Čl. 1 with čl. 19 st. 2 and čl. 37 st. 1. Conditions: a final administrative act of an institution of BiH, on the basis of the law in the exercise of public
functions, that decides on rights and obligations. Content: a judgment on its lawfulness. -/
def ruleOn (forms : Form → Prop) : Norm Action Outcome :=
  { source := src "čl. 1, čl. 19 st. 2"
    scope := ActOfArticle1 forms
    exceptions := otherBars
    deontic := .duty fun _ c => c = .judgment }

/-- 'pojedinačnih i općih' -/
def individualAndGeneral (f : Form) : Prop := f = .individual ∨ f = .general

/-- Čl. 25 st. 1 tač. 2 with čl. 8. Condition: the contested act is no final administrative act. Exception: čl. 85 st. 1, final decisions of international
administrators. Content: the action is rejected. -/
def reject (finalAct : Action → Prop) : Norm Action Outcome :=
  { source := src "čl. 25 st. 1 tač. 2, čl. 8"
    scope := fun s => ¬ finalAct s
    exceptions := [{ source := src "čl. 85 st. 1"
                     holds := fun s => s.author = .international ∧ s.form = .individual ∧ s.final = true ∧ s.decidesRights = true }]
    deontic := .duty fun _ c => c = .rejection }

/-- A company contests, within 60 days of publication, a rulebook of a regulatory agency of BiH that lays a fee on companies like it. No other bar. -/
def witness : Action := ⟨.general, .institution, true, true, true, false, false, false, false, false, false, false⟩

/-- The same action against an individual final decision: under čl. 1, not under čl. 25 st. 1 tač. 2. -/
def individualCase : Action := { witness with form := .individual }

/-- An action against a letter: under čl. 25 st. 1 tač. 2, not under čl. 1. -/
def letterCase : Action := { witness with form := .noAct }

theorem witness_rule (forms : Form → Prop) (h : forms .general) : (ruleOn forms).applies witness := by
  refine ⟨⟨h, Or.inl rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [ruleOn, otherBars, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [witness]

theorem witness_reject : (reject FinalActNarrow).applies witness := by
  refine ⟨fun h => absurd h.1 (by decide), ?_⟩
  intro e he
  simp only [reject, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => absurd h.1 (by decide)

theorem collision (forms : Form → Prop) (h : forms .general) : Collide (ruleOn forms) (reject FinalActNarrow) witness := by
  refine ⟨witness_rule forms h, witness_reject, ?_⟩
  intro c hc
  exact absurd (hc.1.symm.trans hc.2) (by decide)

/-- **BIH-3164.** The rulebook is a general act that decides on rights and obligations, so the court is to rule on its lawfulness; it decides on no certain right in an
administrative matter, so the court must reject the action. Čl. 1 covers individual acts too, čl. 25 st. 1 tač. 2 also papers that are no act: neither is the narrower
rule, both stand in one act, and no clause orders them. -/
theorem conflict : GenuineConflict (ruleOn individualAndGeneral) (reject FinalActNarrow) := by
  refine ⟨witness, collision _ (Or.inr rfl),
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := individualCase) ⟨Or.inl rfl, Or.inl rfl, rfl, rfl, rfl⟩
      (fun h => h ⟨rfl, Or.inl rfl, rfl, rfl⟩)
  · exact not_moreSpecific_of (t := letterCase) (fun h => absurd h.1 (by decide))
      (fun h => h.1.elim (fun h => absurd h (by decide)) (fun h => absurd h (by decide)))

/-- Reading not taken: čl. 1 widens the definition of čl. 8. Then čl. 25 st. 1 tač. 2 never meets an act of čl. 1. -/
theorem no_collision_if_definition_wide (s : Action) : ¬ Collide (ruleOn individualAndGeneral) (reject FinalActWide) s := by
  intro ⟨⟨h, _⟩, ⟨h', _⟩, _⟩
  refine h' ⟨?_, h.2.1, h.2.2.1, h.2.2.2.2⟩
  intro hn
  have hf := h.1
  rw [hn] at hf
  exact hf.elim (fun h => absurd h (by decide)) (fun h => absurd h (by decide))

/-- Reading not taken: 'općih' in čl. 1 and 'propisa' in čl. 19 st. 2 give no action. -/
theorem no_collision_if_general_not_covered (s : Action) :
    ¬ Collide (ruleOn fun f => f = .individual) (reject FinalActNarrow) s :=
  fun ⟨⟨h, _⟩, ⟨h', _⟩, _⟩ => h' ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.2⟩

/-- Reading not taken: the words on general acts cut out of čl. 1 and compared alone. They would be the special rule, and prevail over čl. 25 st. 1 tač. 2. -/
theorem settled_if_general_alone : Settled (ruleOn fun f => f = .general) (reject FinalActNarrow) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, letterCase, fun h => absurd h.1 (by decide), fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro t h hn
  exact absurd (h.1.symm.trans hn.1) (by decide)

end BihLaw.Findings.Bih3164CrossCheck
