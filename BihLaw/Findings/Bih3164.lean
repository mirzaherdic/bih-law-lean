import BihLaw.Defeasible

/-!
# BIH-3164: an action against a general act of an institution of BiH, ruled on or rejected

Zakon o upravnim sporovima Bosne i Hercegovine (ZUS; 19/02, 88/07, 83/08, 74/10).

* Čl. 1: 'ovim zakonom utvrđuju se pravila upravnog spora u kojem se odlučuje o zakonitosti pojedinačnih i općih konačnih upravnih akata donesenih na osnovu zakona pri
  vršenju javnih funkcija institucija Bosne i Hercegovine kojim se rješava o pravima i obavezama građana i pravnih lica.' Čl. 19 st. 2 counts the time limit for the action also
  'od dana objavljivanja pobijanog propisa'.
* Čl. 25 st. 1 tač. 2: 'Sud će rješenjem odbaciti tužbu ako utvrdi … da akt koji se tužbom osporava nije konačni upravni akt (član 8.)'. Čl. 8 st. 2: 'Konačni upravni akt, u
  smislu ovog zakona, jeste akt kojim nadležna institucija … rješava o izvjesnom pravu ili obavezi građanina ili pravnog lica u nekoj upravnoj stvari'.

**The reading proved** (`conflict`): čl. 1 orders the Court to rule on general acts as its own words describe them (rights and obligations 'građana i pravnih lica', in general), while
čl. 8 asks for an act on a certain right of a person in an administrative matter.

**The readings not taken**, proved as controls, since no clause of the law decides between them:

* `not_genuine_if_defined_term`: 'konačni upravni akt' in čl. 1 is the term of čl. 8, so a 'general' one is an act for a group of persons that still settles certain rights. Nothing collides.
* `settled_if_rule_for_general_acts`: čl. 1 with čl. 19 st. 2 holds a rule of its own for the general acts čl. 8 leaves out. It is the narrower rule and prevails: the Court rules.
* `not_genuine_if_court_law_excepts`: the law on the Court of BiH čl. 8 st. 2 tač. a, which gives the Court the review of general executive administrative acts, is an exception of čl. 25.
-/

namespace BihLaw.Findings.Bih3164

open BihLaw

/-- An action before the Administrative Division of the Court of BiH against an act of an institution of čl. 4. Left out for both norms alike: actions for silence (čl. 21), acts of the
property claims commission (čl. 8 st. 1), the shorter time limits of čl. 19 st. 4 and 5 (individual rulings on aliens and asylum), and actions withdrawn (čl. 23). -/
structure Action where
  /-- The act is a general one ('opći'), a rulebook for instance; otherwise an individual one. -/
  general : Bool
  /-- 'konačni': no ordinary remedy is left against it. -/
  final : Bool
  /-- 'donesenih na osnovu zakona' (čl. 1). -/
  basedOnLaw : Bool
  /-- 'pri vršenju javnih funkcija' (čl. 1). -/
  publicFunction : Bool
  /-- 'kojim se rješava o pravima i obavezama građana i pravnih lica' (čl. 1). -/
  rightsAndObligations : Bool
  /-- 'rješava o izvjesnom pravu ili obavezi građanina ili pravnog lica u nekoj upravnoj stvari' (čl. 8 st. 2). -/
  certainRight : Bool
  /-- Days from receipt of the act, or from its publication, to the action (čl. 19 st. 2). -/
  days : Nat
  /-- The claimant is one of čl. 2: the act breaches a right or direct personal interest of theirs. -/
  entitled : Bool
  /-- It is plain that the act does not touch a right or interest of the claimant (čl. 25 st. 1 tač. 3). -/
  plainlyUnaffected : Bool
  /-- An appeal was open and was not brought, or not in time (čl. 25 st. 1 tač. 4). -/
  appealMissed : Bool
  /-- Judicial protection is secured outside the administrative dispute (čl. 10 st. 1 tač. 1). -/
  otherReview : Bool
  /-- The dispute is excluded by čl. 10 st. 1 tač. 2 or 3 and not opened by its st. 2. -/
  excluded : Bool
  /-- A final judgment in the same matter exists (čl. 25 st. 1 tač. 6). -/
  resJudicata : Bool
  /-- The action has defects the claimant did not repair (čl. 24 st. 2). -/
  defective : Bool
  deriving DecidableEq, Repr

/-- How the Court ends the case. -/
inductive Conduct where
  /-- a judgment on the lawfulness of the act (čl. 37) -/
  | ruleOnLawfulness
  /-- a ruling that rejects the action (čl. 25) -/
  | reject
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10", article }

/-- The other grounds on which the Court rejects an action (čl. 24 st. 2; čl. 25 st. 1 tač. 1 and 3 to 6), as exceptions of the duty to rule. -/
def otherGrounds : List (Exception Action) :=
  [ { source := src "čl. 24 st. 2", holds := fun s => s.defective = true },
    { source := src "čl. 25 st. 1 tač. 1, čl. 19 st. 2", holds := fun s => 60 < s.days },
    { source := src "čl. 25 st. 1 tač. 1, čl. 2", holds := fun s => s.entitled = false },
    { source := src "čl. 25 st. 1 tač. 3", holds := fun s => s.plainlyUnaffected = true },
    { source := src "čl. 25 st. 1 tač. 4", holds := fun s => s.appealMissed = true },
    { source := src "čl. 25 st. 1 tač. 5, čl. 10", holds := fun s => s.otherReview = true ∨ s.excluded = true },
    { source := src "čl. 25 st. 1 tač. 6", holds := fun s => s.resJudicata = true } ]

/-- The acts čl. 1 describes, by its own words: individual or general ('pojedinačnih i općih', so no condition), final, based on the law, made in public functions, on rights and
obligations of citizens and legal persons. -/
def describedInArt1 (s : Action) : Prop :=
  s.final = true ∧ s.basedOnLaw = true ∧ s.publicFunction = true ∧ s.rightsAndObligations = true

/-- A final administrative act as čl. 8 st. 2 defines it. -/
def definedInArt8 (s : Action) : Prop := s.final = true ∧ s.certainRight = true

/-- Čl. 1 with čl. 19 st. 2 (quoted above): in the dispute the lawfulness of these acts is decided, a published 'propis' among them. -/
def rule : Norm Action Conduct :=
  { source := src "čl. 1, čl. 19 st. 2"
    scope := describedInArt1
    exceptions := otherGrounds
    deontic := .duty fun _ c => c = .ruleOnLawfulness }

/-- Čl. 25 st. 1 tač. 2 with čl. 8 st. 2 (quoted above): an action against an act that is not a final administrative act is rejected, at every stage (čl. 25 st. 2). -/
def rejection : Norm Action Conduct :=
  { source := src "čl. 25 st. 1 tač. 2, čl. 8 st. 2"
    scope := fun s => ¬ definedInArt8 s
    deontic := .duty fun _ c => c = .reject }

/-- A company attacks a ministry's rulebook, made under a law, that lays down obligations for everyone in its trade, 30 days after its publication. -/
def witness : Action :=
  { general := true, final := true, basedOnLaw := true, publicFunction := true, rightsAndObligations := true, certainRight := false, days := 30, entitled := true,
    plainlyUnaffected := false, appealMissed := false, otherReview := false, excluded := false, resJudicata := false, defective := false }

/-- The same action against an individual ruling on a right of the company. -/
def individualRuling : Action := { witness with general := false, certainRight := true }

/-- A letter that decides nothing. -/
def letter : Action := { witness with general := false, rightsAndObligations := false }

theorem no_other_ground : ∀ e ∈ otherGrounds, ¬ e.holds witness := by
  simp [otherGrounds, witness]

theorem collision : Collide rule rejection witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, no_other_ground⟩, Norm.applies_of_no_exceptions rfl (fun h => by cases h.2), ?_⟩
  intro c ⟨h, h'⟩
  have h : c = .ruleOnLawfulness := h
  have h' : c = .reject := h'
  rw [h] at h'
  cases h'

/-- **The conflict.** Witness: a company brings an action against a ministry's rulebook, made on the basis of a law, that lays down obligations for the whole trade, 30 days after it was
published. The rulebook is a general final act on rights and obligations (čl. 1) and the action is in time (čl. 19 st. 2), so the Court rules on its lawfulness. It settles no certain right
of a person in an administrative matter (čl. 8 st. 2), so the Court rejects the action (čl. 25). Both stand in one act, and neither is the narrower: čl. 1 also covers individual rulings,
čl. 25 also letters that decide nothing. -/
theorem conflict : GenuineConflict rule rejection :=
  ⟨witness, collision,
    unsettled_within_act_of_incomparable rfl
      (fun h => h.1 individualRuling ⟨rfl, rfl, rfl, rfl⟩ ⟨rfl, rfl⟩)
      (fun h => by
        have hl : describedInArt1 letter := h.1 letter (fun h => by cases h.2)
        exact absurd hl.2.2.2 (by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the other readings -/

/-- Čl. 1 with 'konačni upravni akt' read as the term čl. 8 st. 2 defines 'u smislu ovog zakona'. -/
def ruleDefinedTerm : Norm Action Conduct :=
  { rule with scope := fun s => describedInArt1 s ∧ definedInArt8 s }

/-- With the defined term in čl. 1 nothing collides. -/
theorem not_genuine_if_defined_term : ¬ GenuineConflict ruleDefinedTerm rejection :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1 ha.1.2

/-- That reading leaves 'općih' a case only if a general act can settle certain rights, for a known group of persons for instance. -/
theorem defined_term_leaves_general_acts : ∃ s, s.general = true ∧ ruleDefinedTerm.applies s :=
  ⟨{ witness with certainRight := true }, rfl, ⟨⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl⟩⟩, by simp [ruleDefinedTerm, rule, otherGrounds, witness]⟩

/-- Čl. 1 with čl. 19 st. 2 as a rule of its own for the general acts that čl. 8 leaves out. -/
def ruleForGeneralActs : Norm Action Conduct :=
  { rule with scope := fun s => describedInArt1 s ∧ s.general = true ∧ s.certainRight = false }

/-- Such a rule is narrower than čl. 25 and prevails: the Court rules on the general act. -/
theorem settled_if_rule_for_general_acts : Settled ruleForGeneralActs rejection := by
  have hsub : ∀ t, ruleForGeneralActs.scope t → rejection.scope t := fun t h h' => by
    have h1 : t.certainRight = false := h.2.2
    rw [h'.2] at h1
    cases h1
  refine ⟨⟨.specialis, rfl, rfl, rfl, hsub, letter, (fun h => by cases h.2), (fun h => by cases h.2.1)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨h, hn⟩ => hn (hsub t h)
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, ruleForGeneralActs, rule, rejection, src])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Zakon o Sudu Bosne i Hercegovine čl. 8 st. 2 tač. a: the Court 'ocjenjuje zakonitost pojedinačnih i općih izvršnih upravnih akata donesenih na osnovu državnog zakona, pri vršenju
javnih dužnosti organa vlasti Bosne i Hercegovine …, za koje zakonom nije predviđeno sudsko ispitivanje', read as an exception of čl. 25 st. 1 tač. 2 ZUS. 'Izvršni' is taken as
final here. -/
def rejectionBesideCourtLaw : Norm Action Conduct :=
  { rejection with
    exceptions :=
      [ { source :=
            { jurisdiction := .state, rank := .law, act := "Zakon o Sudu Bosne i Hercegovine",
              gazette := "Službeni glasnik BiH 49/09 (prečišćeni tekst), 74/09 (ispravka), 97/09", article := "čl. 8 st. 2 tač. a" }
          holds := fun s => s.final = true ∧ s.basedOnLaw = true ∧ s.publicFunction = true ∧ s.otherReview = false } ] }

/-- With that exception nothing collides: the Court rules on every act čl. 1 describes. -/
theorem not_genuine_if_court_law_excepts : ¬ GenuineConflict rule rejectionBesideCourtLaw := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have hr : ¬ (s.otherReview = true ∨ s.excluded = true) :=
    ha.2 { source := src "čl. 25 st. 1 tač. 5, čl. 10", holds := fun s => s.otherReview = true ∨ s.excluded = true } (by simp [rule, otherGrounds])
  have hn : s.otherReview = false := by
    cases h : s.otherReview with
    | false => rfl
    | true => exact absurd (Or.inl h) hr
  exact hb.2 _ (List.mem_singleton.2 rfl) ⟨ha.1.1, ha.1.2.1, ha.1.2.2.1, hn⟩

end BihLaw.Findings.Bih3164
