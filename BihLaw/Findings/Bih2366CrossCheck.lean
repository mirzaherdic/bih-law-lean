import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2366, cross-check (MH-2182)

Second formalization, written without reading `BihLaw.Findings.Bih2366` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**State law.** Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, čl. 88:

* st. 1 tač. g: "Mandat sudije ili tužioca prestaje: … g) kada je pravosnažnom presudom osuđen za krivično djelo za
  koje je zakonom predviđena kazna zatvora."
* st. 4: "Mandat sudije ili tužioca iz tač. (e) i (f) ističe na dan koji utvrdi Vijeće, a iz tačke g) stav (1) ovog
  člana na dan pravosnažnosti presude." So tač. g needs no decision of the Council; dismissal is a case of its own
  (tač. e: "u slučaju njegovog razrješenja od strane Vijeća kao rezultat disciplinskog postupka").
* čl. 17 tač. 1: the Council appoints the judges of all courts "sa izuzetkom ustavnih sudova entitetâ".

**Constitution of the Federation.** Three clauses, one for each kind of court, with the same content:

* čl. IV.C.6 tač. 3 (Supreme Court; st. 5 of the article since Amendment CXXIII, 79/22, which leaves its words alone):
  "Sudije Vrhovnog suda, osim rezervnih sudija, imenuju se doživotno, ukoliko ovim ustavom nije drugačije utvrđeno, osim
  ako ne podnesu ostavku, ako se ne penzionišu ili ne budu s razlogom smijenjeni od strane Visokog sudskog i tužilačkog
  vijeća, u skladu sa zakonom."
* čl. V.11 tač. 3 (cantonal courts): the same, "osim sudija u rezervi", without the proviso on this constitution.
* čl. VI.7 tač. 4 (municipal courts): the same, 'smijenjeni' without 's razlogom'.
* Each adds one more way out: "može izuzetno prestati sudijska funkcija kao rezultat procesa odabira nakon reorganizacije …
  za vrijeme prelaznog perioda". That it is named as an exception shows that the list before it is closed.

No other provision of the Constitution lets the office of these judges end ('ukoliko ovim ustavom nije drugačije utvrđeno').
The law fixes the retirement age and the conditions of service; no clause leaves further grounds of termination to it.

**The conduct.** Whether, once the judgment is final, the judge is treated as holding the office.

**Reading.** 'smijenjeni od strane … vijeća' is an act of the Council. The other reading, that a mandate the law ends
for a stated reason is a dismissal with cause under the law, is the control `no_conflict_if_ending_is_dismissal`.
-/

namespace BihLaw.Findings.Bih2366CrossCheck

open BihLaw

inductive Court where
  | supreme
  | cantonal
  | municipal
  /-- the Constitutional Court of the Federation and every court outside the Federation's three kinds -/
  | other
  deriving Repr, DecidableEq

/-- A judge, on a day after the facts below. -/
structure Situation where
  court : Court
  /-- the court is an entity's constitutional court, whose judges the Council does not appoint -/
  constitutionalCourt : Bool
  /-- a reserve judge ('rezervni sudija', 'sudija u rezervi') -/
  reserve : Bool
  /-- convicted by a final judgment -/
  finallyConvicted : Bool
  /-- of an offence for which the law prescribes imprisonment -/
  prisonPrescribed : Bool
  resigned : Bool
  retired : Bool
  /-- dismissed by a decision of the Council -/
  dismissedByCouncil : Bool
  /-- not chosen in the selection after the reorganisation of the courts in the transitional period -/
  reorganisation : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the judge is treated as holding the office -/
  holdsOffice : Bool
  deriving Repr, DecidableEq

def vstv (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Čl. 88 st. 1 tač. g with st. 4: a judge (of a court whose judges the Council appoints) convicted by a final judgment
of an offence for which the law prescribes imprisonment; the mandate ends the day the judgment is final. -/
def mandateEnds : Norm Situation Conduct :=
  { source := vstv "čl. 88 st. 1 tač. g, st. 4",
    scope := fun s => s.constitutionalCourt = false ∧ s.finallyConvicted = true ∧ s.prisonPrescribed = true,
    deontic := .duty fun _ c => c.holdsOffice = false }

/-- The ways out the three clauses name themselves: resignation, retirement, dismissal by the Council, and the selection
after the reorganisation of the courts. -/
def waysOut : List (Exception Situation) :=
  [{ source := ustav "čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4", holds := fun s => s.resigned = true },
   { source := ustav "čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4", holds := fun s => s.retired = true },
   { source := ustav "čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4", holds := fun s => s.dismissedByCouncil = true },
   { source := ustav "čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4", holds := fun s => s.reorganisation = true }]

/-- 'imenuju se doživotno': a judge of the Supreme Court, a cantonal or a municipal court, not a reserve judge, holds the
office for life, save for the `waysOut`. -/
def forLife : Norm Situation Conduct :=
  { source := ustav "čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4",
    scope := fun s => s.court ≠ .other ∧ s.constitutionalCourt = false ∧ s.reserve = false,
    exceptions := waysOut,
    deontic := .duty fun _ c => c.holdsOffice = true }

/-- A regular judge of court `k`, finally convicted of an offence punishable by imprisonment, who has not resigned or
retired and whom the Council has not dismissed. -/
def witness (k : Court) : Situation :=
  { court := k, constitutionalCourt := false, reserve := false, finallyConvicted := true, prisonPrescribed := true,
    resigned := false, retired := false, dismissedByCouncil := false, reorganisation := false }

theorem conflict_at (k : Court) (hk : k ≠ .other) : GenuineConflictAt mandateEnds forLife (witness k) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨hk, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [forLife, waysOut, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [witness]
  · intro c h
    have h1 : c.holdsOffice = false := h.1
    have h2 : c.holdsOffice = true := h.2
    rw [h1] at h2
    cases h2

/-- A judge of a municipal court is finally convicted of an offence punishable by imprisonment, has not resigned or
retired, and the Council has not dismissed the judge. By the state law the mandate ended the day the judgment became final;
by the Constitution of the Federation the judge holds the office. Two legal orders, neither norm yielding: genuine. -/
theorem conflict : GenuineConflict mandateEnds forLife :=
  ⟨witness .municipal, conflict_at .municipal (by decide)⟩

/-- Each of the three clauses collides, so the finding does not rest on one kind of court. -/
theorem conflict_every_court :
    GenuineConflictAt mandateEnds forLife (witness .supreme) ∧
    GenuineConflictAt mandateEnds forLife (witness .cantonal) ∧
    GenuineConflictAt mandateEnds forLife (witness .municipal) :=
  ⟨conflict_at _ (by decide), conflict_at _ (by decide), conflict_at _ (by decide)⟩

/-- The reading not taken: a mandate that ends under čl. 88 st. 1 tač. g counts as a dismissal with cause under the law. -/
def forLifeUnlessLawEnds : Norm Situation Conduct :=
  { forLife with
    exceptions := { source := ustav "čl. IV.C.6 tač. 3, V.11 tač. 3, VI.7 tač. 4", holds := mandateEnds.scope } :: waysOut }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_ending_is_dismissal : ¬ GenuineConflict mandateEnds forLifeUnlessLawEnds := by
  intro ⟨_, h⟩
  exact h.1.2.1.2 _ (List.mem_cons_self ..) h.1.1.1

end BihLaw.Findings.Bih2366CrossCheck
