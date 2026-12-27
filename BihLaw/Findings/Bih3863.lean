import BihLaw.Defeasible

/-!
# BIH-3863: Review of whether confinement in a psychiatric institution is still needed: every nine months (RS Zakon o krivičnom postupku čl. 383e st. 1) vs every year (RS Krivični zakonik čl. 74 st. 2; Zakon o izvršenju krivičnih i prekršajnih sankcija čl. 224 st. 2)

Formalized in MH-2588 and **rejected**: the court that reviews the confinement every nine months honours all three laws (`no_collision`, `not_genuine`).

* Zakon o krivičnom postupku RS ("ZKP") čl. 383e st. 1 (91/17): 'Суд који је у првом степену изрекао мјеру безбједности обавезног психијатријског лијечења и чувања у здравственој установи, по приједлогу здравствене установе, органа старатељства
  или осуђеног, односно по службеној дужности, на сваких девет мјесеци ће испитати да ли је престала потреба за лијечењем и чувањем у здравственој установи.' St. 2: the court then ends the measure if the need has ceased.
* Krivični zakonik RS ("KZ") čl. 74 st. 2: 'Mjeru bezbjednosti iz stava 1. ovog člana sud će obustaviti kad utvrdi da je prestala potreba za liječenjem i čuvanjem učinioca u zdravstvenoj ustanovi. Sud svake godine ponovo odlučuje da li je
  liječenje i čuvanje u zdravstvenoj ustanovi i dalje potrebno.'
* Zakon o izvršenju krivičnih i prekršajnih sankcija RS ("ZIKS") čl. 224 st. 2: the last sentence again, in the same words.

**Reading.** The rules protect a confined person against being forgotten: each says how long the court may at most let pass before it looks again. None forbids an earlier look. KZ čl. 74 st. 2 itself orders the measure ended 'kad utvrdi' that the need has
ceased, at any time, and ZKP čl. 383e st. 1 has the court act on proposals too. That is an inference, no express clause. Two longest intervals never clash: the shorter meets both. A court that lets ten months pass breaks the ZKP and not the others: a
stricter rule beside a milder one.

**One act or two.** 'Испитати' and 'ponovo odlučuje' may be two acts. A review that ends in a decision is both, so the result is the same (`Review.decides`).

**Control: the intervals as fixed terms** (no earlier, no later). Then the norms collide (`collide_if_fixed`), but *posterior* settles both pairs: ZKP čl. 383e (91/17, 4. 10. 2017, in force on the eighth day, 12. 10. 2017) is later than the KZ (64/17, in force
18. 7. 2017; no amendment touched st. 2), and the ZIKS (63/18, 11. 7. 2018, in force 19. 7. 2018) later than both (`settled_zkp_over_code`, `settled_execution_over_zkp`). So the pair is no finding on that reading either.
-/

namespace BihLaw.Findings.Bih3863

/-- A person under a security measure. -/
structure Confinement where
  /-- compulsory psychiatric treatment and custody in a health institution, imposed by the court of first instance, is being carried out -/
  inInstitution : Bool
  deriving Repr

/-- How the court reviews the confinement. -/
structure Review where
  /-- months between one review and the next -/
  months : Nat
  /-- each review ends in a decision whether the confinement is still needed -/
  decides : Bool
  deriving Repr

inductive Reading where
  /-- the longest time that may pass (the reading followed) -/
  | longest
  /-- a fixed interval, no shorter and no longer -/
  | fixed
  deriving DecidableEq, Repr

/-- The interval meets the prescribed one. -/
def Reading.Meets : Reading → Nat → Nat → Prop
  | .longest, months, prescribed => months ≤ prescribed
  | .fixed, months, prescribed => months = prescribed

def zkpSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске", gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article := "čl. 383e st. 1" }

def codeSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article := "čl. 74 st. 2" }

def executionSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article := "čl. 224 st. 2" }

/-- ZKP čl. 383e st. 1 (quoted above); dated by 91/17, which wrote it. Condition: the measure in an institution is being carried out. Compliant: the court examines every nine months. -/
def nineMonths (r : Reading) : Norm Confinement Review :=
  { source := zkpSource, enacted := 20171012, scope := fun s => s.inInstitution = true, deontic := .duty fun _ c => r.Meets c.months 9 }

/-- KZ čl. 74 st. 2 and ZIKS čl. 224 st. 2 (quoted above). Condition: the same. Compliant: the court decides again every year. -/
def everyYear (source : Source) (enacted : Nat) (r : Reading) : Norm Confinement Review :=
  { source, enacted, scope := fun s => s.inInstitution = true, deontic := .duty fun _ c => c.decides = true ∧ r.Meets c.months 12 }

def code (r : Reading) : Norm Confinement Review := everyYear codeSource 20170718 r

def execution (r : Reading) : Norm Confinement Review := everyYear executionSource 20180719 r

/-- A review every nine months that ends in a decision meets all three rules. -/
theorem no_collision (src : Source) (e : Nat) (s : Confinement) : ¬ Collide (nineMonths .longest) (everyYear src e .longest) s :=
  fun ⟨_, _, hc⟩ => hc ⟨9, true⟩ ⟨(by decide : 9 ≤ 9), rfl, (by decide : 9 ≤ 12)⟩

/-- ZKP čl. 383e against KZ čl. 74 st. 2, and against ZIKS čl. 224 st. 2: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict (nineMonths .longest) (code .longest) ∧ ¬ GenuineConflict (nineMonths .longest) (execution .longest) :=
  ⟨fun ⟨s, h, _⟩ => no_collision _ _ s h, fun ⟨s, h, _⟩ => no_collision _ _ s h⟩

/-! ## Control: the intervals as fixed terms -/

theorem collide_if_fixed (src : Source) (e : Nat) : Collide (nineMonths .fixed) (everyYear src e .fixed) ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ ⟨h1, _, h2⟩ => absurd (h1.symm.trans h2) (by decide : ¬ 9 = 12)⟩

/-- Same conditions, one legal order and rank, no clause: the later act settles the pair. -/
theorem settled_of_later {a b : Norm Confinement Review} (hp : PrevailsBy .posterior a b) (hs : ∀ s, a.scope s → b.scope s) (hr : ¬ b.source.rank.Above a.source.rank)
    (hj : a.source.jurisdiction ≠ .state) (ho : ¬ b.outranks a.source) (hy : ¬ a.yields b.source) (hv : ¬ b.overrides a.source) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hp⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ht => ht.2 (hs t ht.1)
  | posterior => exact Nat.lt_asymm hp.2.2.2.2 h.2.2.2.2
  | express => exact h.elim hy fun h => hv h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact hr h.2
    · exact hj (hp.1.trans h.1)
    · exact ho h

theorem settled_zkp_over_code : Settled (nineMonths .fixed) (code .fixed) :=
  settled_of_later ⟨rfl, rfl, by decide, by decide, by decide⟩ (fun _ h => h) (Nat.lt_irrefl _) (by decide) (fun h => h) (fun h => h) (fun h => h)

theorem settled_execution_over_zkp : Settled (execution .fixed) (nineMonths .fixed) :=
  settled_of_later ⟨rfl, rfl, by decide, by decide, by decide⟩ (fun _ h => h) (Nat.lt_irrefl _) (by decide) (fun h => h) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih3863
