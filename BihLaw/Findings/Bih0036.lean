import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0036: coercive fines, a 'strožija' fine at every round (st. 2, 2002) vs no later fine above 300 KM (st. 3, 50/10)

Zakon o opštem upravnom postupku of Republika Srpska, čl. 269. An obligation to allow or
tolerate something, or to perform an act no one else can perform for the obligor, is enforced by
fines (st. 1). Each time the obligor misses the deadline, the threatened fine is carried out at
once, a new deadline is set and a **stricter fine** is threatened (st. 2, unchanged since 13/02).
St. 3, as replaced by 50/10 čl. 30: the first fine is at least 100 KM, and every later fine
**must be higher, but not higher than 300 KM**. Once a fine of 300 KM (or more) has been carried
out and the obligor misses the new deadline, st. 2 requires a fine above it and st. 3 forbids
every such fine. Below 300 KM both can be honoured (`compatible_below_cap`).

Neither čl. 270 nor a lex specialis reading removes the conflict; see the finding's explanation
and the doc comment of `conflict`. Text: the corpus's hand consolidation (13/02 with 87/07, 50/10
and 66/18 applied). RS numbers no paragraphs: 'st. N' is the N-th paragraph.
-/

namespace BihLaw.Findings.Bih0036

/-- An enforcement under čl. 269 after a fine has been carried out. Amounts are in whole KM;
fractions of a KM do not change the case at the cap. -/
structure Round where
  /-- The obligor must allow or tolerate something and acts against it, or the act to be
  enforced is one no one else can perform for the obligor (st. 1). -/
  personalObligation : Bool
  /-- A fine of this amount was threatened and has been carried out under st. 2, because the
  obligor let the deadline pass or acted against the obligation in it (0: none yet). -/
  fineCarriedOut : Nat
  /-- The obligor has again let the new deadline pass (or acted against the obligation in it). -/
  missedAgain : Bool
  deriving Repr

/-- The conduct: the next fine, threatened when `fineCarriedOut` was carried out and carried out
now that the new deadline is missed (`none`: no fine is carried out, e.g. the authority turns to
direct coercion under čl. 270 or does nothing). -/
abbrev Conduct := Option Nat

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18",
    article }

/-- čl. 269 st. 2: "Organ koji sprovodi izvršenje najpre će zapretiti izvršeniku primenom
novčane kazne ako svoju obavezu ne izvrši u ostavljenom roku. Ako izvršenik u tom roku preduzme
radnju protivno svojoj obavezi, ili ako ostavljeni rok bezuspešno protekne, zaprećena novčana
kazna će se odmah izvršiti, a ujedno će se odrediti novi rok za izvršenje radnje i zapretiti
strožijom novčanom kaznom."
St. 1: "Ako je izvršenik dužan da nešto dopusti ili da trpi, pa postupa protivno toj obavezi, ili
ako je predmet izvršenja izvršenikova radnja koju ne može umesto njega da izvrši drugo lice,
organ koji sprovodi izvršenje prinudiće izvršenika na ispunjavanje obaveza novčanom kaznom."

Conditions encoded: an obligation of st. 1, a fine carried out under st. 2, and the new deadline
missed. Compliant: a fine is carried out and it is stricter (higher) than the one before. This
joins the two moments of st. 2: when the earlier fine was carried out a stricter one had to be
threatened, and now that the new deadline is missed the threatened fine must be carried out at
once. Threatening a fine that is not stricter breaches the first; carrying out a lower fine than
the one threatened, or none, breaches the second. -/
def stricterFine : Duty Round Conduct :=
  { source := source "čl. 269 st. 2"
    applies := fun s => s.personalObligation = true ∧ s.fineCarriedOut > 0 ∧ s.missedAgain = true
    compliant := fun s c => ∃ n, c = some n ∧ s.fineCarriedOut < n }

/-- čl. 269 st. 3 (as replaced by 50/10 čl. 30 st. 1): "Novčana kazna koja se na osnovu stava 1.
ovog člana izriče prvi put ne može biti manja od 100 KM. Svaka kasnije izrečena novčana kazna
mora se izreći u većem iznosu, ali ne većem od 300 KM."

Conditions encoded: a later fine ('svaka kasnije izrečena') in an enforcement under st. 1 and 2,
after a fine has been carried out and the new deadline missed. Compliant: no fine is imposed, or
the fine imposed is higher than the one before and at most 300 KM. -/
def cappedLaterFine : Duty Round Conduct :=
  { source := source "čl. 269 st. 3"
    applies := fun s => s.personalObligation = true ∧ s.fineCarriedOut > 0 ∧ s.missedAgain = true
    compliant := fun s c => c = none ∨ ∃ n, c = some n ∧ s.fineCarriedOut < n ∧ n ≤ 300 }

/-- The witness round: a fine of 300 KM has been carried out and the new deadline is missed. -/
def witness : Round := { personalObligation := true, fineCarriedOut := 300, missedAgain := true }

/-- Witness: the obligor must perform an act only they can perform. Fines have been carried out
up to 300 KM (e.g. 100, 200, 300 KM, each lawful under st. 3: `sequence_reaches_cap`; st. 3 sets
no maximum for the first fine, so a first fine of 300 KM is lawful too), a new deadline has been
set, and the obligor misses it. St. 2 requires the stricter fine threatened with the 300 KM fine
to be carried out at once: a fine above 300 KM. St. 3 requires every later fine to be higher
than 300 KM and at most 300 KM, so it allows none. No conduct honours both: a fine above 300 KM
breaches st. 3; a fine of at most 300 KM, or none (direct coercion under čl. 270 instead), breaches
st. 2.

Why the conflict survives: čl. 270 lets the authority enforce 'i neposrednom prinudom' where the
means of čl. 268 and 269 cannot achieve enforcement at all or in time; it adds a means and does
not lift the duty of st. 2, and for acts only the obligor can perform it may give nothing 'prema
prirodi obaveze'. St. 3 is not the narrower rule: it governs every later fine, the same rounds st.
2 governs, so lex specialis does not say which prevails; and 50/10 replaced st. 3 and added st. 5
without touching st. 2, so both are in force in one act. -/
theorem conflict : DutyConflict stricterFine cappedLaterFine := by
  refine ⟨witness, ⟨rfl, by decide, rfl⟩, ⟨rfl, by decide, rfl⟩, ?_⟩
  intro c ⟨⟨n, hc, hn⟩, h3⟩
  rcases h3 with h | ⟨m, hm, hlt, hle⟩
  · rw [hc] at h
    cases h
  · rw [hc] at hm
    cases hm
    simp only [witness] at hn
    omega

/-- At or above the cap there is never a compliant conduct: in every round where a fine of at
least 300 KM has been carried out and the new deadline is missed, no conduct honours both. -/
theorem conflict_at_cap (s : Round) (hApplies : stricterFine.applies s)
    (hCap : 300 ≤ s.fineCarriedOut) :
    cappedLaterFine.applies s ∧ ∀ c, ¬ (stricterFine.compliant s c ∧ cappedLaterFine.compliant s c) := by
  refine ⟨hApplies, ?_⟩
  intro c ⟨⟨n, hc, hn⟩, h3⟩
  rcases h3 with h | ⟨m, hm, _, hle⟩
  · rw [hc] at h
    cases h
  · rw [hc] at hm
    cases hm
    omega

/-- Below the cap the two paragraphs agree: after a fine under 300 KM, a fine one KM higher
honours both. -/
theorem compatible_below_cap (s : Round) (hBelow : s.fineCarriedOut < 300) :
    stricterFine.compliant s (some (s.fineCarriedOut + 1)) ∧
      cappedLaterFine.compliant s (some (s.fineCarriedOut + 1)) :=
  ⟨⟨_, rfl, by omega⟩, Or.inr ⟨_, rfl, by omega, by omega⟩⟩

/-- Later fines after `prev`: each higher than the one before and at most 300 KM (st. 3
sentence 2). -/
def laterFinesOk : Nat → List Nat → Bool
  | _, [] => true
  | prev, n :: rest => decide (prev < n ∧ n ≤ 300) && laterFinesOk n rest

/-- A sequence of fines carried out under st. 2 that keeps st. 3: the first at least 100 KM,
every later one higher and at most 300 KM. -/
def sequenceOk : List Nat → Bool
  | [] => true
  | first :: rest => decide (100 ≤ first) && laterFinesOk first rest

/-- The cap is reached by lawful steps: 100, 200 and 300 KM keep st. 3 (and each is stricter than
the one before, as st. 2 requires). -/
theorem sequence_reaches_cap : sequenceOk [100, 200, 300] = true := by decide

/-! ## As a genuine conflict (MH-261, added in the MH-266 cross-check)

The same two norms in `BihLaw.Defeasible`, unchanged: no exceptions, no priority data. -/

def stricterFineNorm : Norm Round Conduct := stricterFine.toNorm
def cappedLaterFineNorm : Norm Round Conduct := cappedLaterFine.toNorm

/-- No priority rule reconciles st. 2 with st. 3: they are paragraphs of one act, st. 3 as
consolidated with 50/10 (so *lex posterior* does not order them), with the same conditions (so
neither is *lex specialis*), and neither says it prevails or gives way. The collision `conflict`
proves is genuine. -/
theorem genuine : GenuineConflict stricterFineNorm cappedLaterFineNorm := by
  obtain ⟨s, hc⟩ := (dutyConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0036
