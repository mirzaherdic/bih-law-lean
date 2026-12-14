import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0009: coercive fines, 'strožija' measure (st. 2) vs fines 'u istom iznosu' (st. 3)

The Zakon o upravnom postupku of Brčko District, čl. 266: an obligation to allow or tolerate something, or to perform an act only the
obligor can perform, is enforced by coercive fines (st. 1). Each time the obligor misses the
deadline, the threatened measure is carried out at once, a new deadline is set and a **new, stricter**
measure is threatened (st. 2). St. 3 caps the first fine at 100 KM and lets **every later fine be
imposed again in the same amount**. The same two paragraphs are in BIH-0007 (state čl. 274) and BIH-0008 (FBiH čl. 283).
-/

namespace BihLaw.Findings.Bih0009

/-- A coercive measure: a fine of so many KM, or direct coercion ('neposredna prisila',
čl. 267, the only other means the law names for these obligations). -/
inductive Measure where
  | fine (amount : Nat)
  | directCoercion
  deriving Repr, DecidableEq

/-- An enforcement under čl. 266 after a coercive fine has been carried out. -/
structure Round where
  /-- The obligor must allow or tolerate something and acts against it, or the act to be
  enforced is one no one else can perform for the obligor (čl. 266 st. 1). -/
  personalObligation : Bool
  /-- A coercive fine of this amount was threatened and has been carried out under st. 2 because
  the obligor let the deadline pass or acted against the obligation (0: none). -/
  fineCarriedOut : Nat
  /-- The obligor has again let the new deadline pass (or acted against the obligation in it),
  so the next measure is due. -/
  missedAgain : Bool
  deriving Repr

/-- The conduct: the next coercive measure, threatened when the fine is carried out and carried
out when the new deadline is missed. -/
abbrev Conduct := Measure

/-- Whether a measure is stricter than the fine just carried out. Direct coercion is counted as
stricter (the generous reading for st. 2; it does not change the conflict). -/
def stricterThan (prev : Nat) : Measure → Bool
  | .fine n => decide (prev < n)
  | .directCoercion => true

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 266 st. 2: "… zaprijećeno prisilno sredstvo će se odmah izvršiti, a ujedno će se odrediti novi rok za izvršenje radnje i zaprijetiti novom, strožom prisilnom mjerom."
St. 1: "Ako je izvršenik dužan da nešto dopusti ili da trpi, pa postupa protivno toj obavezi, ili ako je predmet izvršenja izvršenikova radnja koju ne može umjesto njega da izvrši drugo lice, organ koji sprovodi izvršenje prisiliće izvršenika na ispunjavanje obaveze izricanjem novčanih kazni."

Conditions encoded: an obligation of st. 1 (fines are the means), a fine carried out under st. 2,
and the new deadline missed. Compliant: the next measure, which st. 2 requires to be threatened as
'nova, strožija' and then carried out as threatened, is stricter than the fine just carried out. -/
def stricterMeasure : Duty Round Conduct :=
  { source := source "čl. 266 st. 2"
    applies := fun s => s.personalObligation = true ∧ s.fineCarriedOut > 0 ∧ s.missedAgain = true
    compliant := fun s c => stricterThan s.fineCarriedOut c = true }

/-- čl. 266 st. 3: "Prisilna novčana kazna koja se na osnovu stava 2 ovog člana izriče prvi put ne može biti veća od 100 KM. Svaka kasnija prisilna novčana kazna može biti ponovo izrečena u istom iznosu."

Conditions encoded: a later coercive fine ('svaka kasnija') in an enforcement under st. 1 and 2,
after a fine has been carried out and the new deadline missed. Allowed: a fine in the same amount
as the one before. -/
def sameAmount : Permission Round Conduct :=
  { source := source "čl. 266 st. 3"
    applies := fun s => s.personalObligation = true ∧ s.fineCarriedOut > 0 ∧ s.missedAgain = true
    allows := fun s c => c = .fine s.fineCarriedOut }

/-- Witness: an obligor who must perform an act only they can perform misses the deadline; the
threatened first fine of 100 KM, the most st. 3 allows, is carried out, and the obligor misses
the new deadline too. St. 3 allows a second fine of 100 KM ('u istom iznosu'); st. 2 requires
the next measure to be stricter than the 100 KM fine, and a fine of 100 KM is not. -/
theorem conflict : PermissionConflict sameAmount stricterMeasure :=
  ⟨⟨true, 100, true⟩, .fine 100, ⟨rfl, by decide, rfl⟩, ⟨rfl, by decide, rfl⟩, rfl,
    by simp [stricterMeasure, stricterThan]⟩

/-- Every use of st. 3 breaches st. 2: in every round where st. 3 applies, the fine it allows is
not stricter than the one before. -/
theorem conflict_everywhere (s : Round) (_ : sameAmount.applies s) (c : Conduct)
    (h : sameAmount.allows s c) : ¬ stricterMeasure.compliant s c := by
  simp only [sameAmount] at h
  subst h
  simp [stricterMeasure, stricterThan]

/-! ## As a genuine conflict (MH-261, added in the MH-266 cross-check)

The same two norms in `BihLaw.Defeasible`, unchanged: no exceptions, no priority data. -/

def sameAmountNorm : Norm Round Conduct := sameAmount.toNorm
def stricterMeasureNorm : Norm Round Conduct := stricterMeasure.toNorm

/-- No priority rule reconciles st. 3 with st. 2: they are paragraphs of one act (so *lex
posterior* does not order them), with the same conditions (so neither is *lex specialis*), and
neither says it prevails or gives way. The collision `conflict` proves is genuine. -/
theorem genuine : GenuineConflict sameAmountNorm stricterMeasureNorm := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0009
