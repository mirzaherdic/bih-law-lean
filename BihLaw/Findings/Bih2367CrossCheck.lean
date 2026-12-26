import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2367, cross-check (MH-2182)

Second formalization, written without reading `BihLaw.Findings.Bih2367` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**State law.** Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, čl. 88:

* st. 1 tač. g: "Mandat sudije ili tužioca prestaje: … g) kada je pravosnažnom presudom osuđen za krivično djelo za
  koje je zakonom predviđena kazna zatvora."
* st. 4: "Mandat sudije ili tužioca iz tač. (e) i (f) ističe na dan koji utvrdi Vijeće, a iz tačke g) stav (1) ovog
  člana na dan pravosnažnosti presude." So tač. g needs no decision of the Council; dismissal is a case of its own (tač. e).
* čl. 17 tač. 1: the Council appoints the judges of all courts "sa izuzetkom ustavnih sudova entitetâ".

**Constitution of Republika Srpska**, čl. 127 st. 1: "Sudije, osim rezervnih sudija, imenuju se doživotno, ukoliko ovim
ustavom nije drugačije utvrđeno, osim ako ne podnesu ostavku, ako se ne penzionišu ili ne budu razrješeni s razlogom od
strane Visokog sudskog i tužilačkog savjeta u skladu sa zakonom. Sudijama isto tako, može izuzetno prestati sudijska
funkcija kao rezultat procesa odabira nakon reorganizacije sudova za vreme prelaznog perioda, …".

* 'ukoliko ovim ustavom nije drugačije utvrđeno': the only other rule is čl. 118, on judges of the Constitutional Court. Its
  st. 2 dismisses a judge "kada bude osuđen za krivično djelo koje ga čini nedostojnim", a ground čl. 127 does not name.
* The law fixes the retirement age and the conditions of service; no clause leaves further grounds of termination to it.

**The conduct.** Whether, once the judgment is final, the judge is treated as holding the office.

**Reading.** 'razrješeni … od strane … savjeta' is an act of the Council. The other reading, that a mandate the law ends
for a stated reason is a dismissal with cause under the law, is the control `no_conflict_if_ending_is_dismissal`.
-/

namespace BihLaw.Findings.Bih2367CrossCheck

open BihLaw

/-- A judge, on a day after the facts below. -/
structure Situation where
  /-- a judge of a court in Republika Srpska -/
  courtInRs : Bool
  /-- the court is an entity's constitutional court, whose judges the Council does not appoint -/
  constitutionalCourt : Bool
  /-- a reserve judge ('rezervni sudija') -/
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
  { jurisdiction := .rs, rank := .constitution,
    act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- Čl. 88 st. 1 tač. g with st. 4: a judge (of a court whose judges the Council appoints) convicted by a final judgment
of an offence for which the law prescribes imprisonment; the mandate ends the day the judgment is final. -/
def mandateEnds : Norm Situation Conduct :=
  { source := vstv "čl. 88 st. 1 tač. g, st. 4",
    scope := fun s => s.constitutionalCourt = false ∧ s.finallyConvicted = true ∧ s.prisonPrescribed = true,
    deontic := .duty fun _ c => c.holdsOffice = false }

/-- The ways out the article names itself: resignation, retirement, dismissal by the Council, and the selection
after the reorganisation of the courts. -/
def waysOut : List (Exception Situation) :=
  [{ source := ustav "čl. 127 st. 1", holds := fun s => s.resigned = true },
   { source := ustav "čl. 127 st. 1", holds := fun s => s.retired = true },
   { source := ustav "čl. 127 st. 1", holds := fun s => s.dismissedByCouncil = true },
   { source := ustav "čl. 127 st. 1", holds := fun s => s.reorganisation = true }]

/-- 'imenuju se doživotno': a judge in Republika Srpska, not of the Constitutional Court (čl. 118) and not a reserve
judge, holds the office for life, save for the `waysOut`. -/
def forLife : Norm Situation Conduct :=
  { source := ustav "čl. 127 st. 1",
    scope := fun s => s.courtInRs = true ∧ s.constitutionalCourt = false ∧ s.reserve = false,
    exceptions := waysOut,
    deontic := .duty fun _ c => c.holdsOffice = true }

/-- A regular judge of a court in Republika Srpska, finally convicted of an offence punishable by imprisonment, who has not resigned or
retired and whom the Council has not dismissed. -/
def witness : Situation :=
  { courtInRs := true, constitutionalCourt := false, reserve := false, finallyConvicted := true, prisonPrescribed := true,
    resigned := false, retired := false, dismissedByCouncil := false, reorganisation := false }

theorem conflict_at : GenuineConflictAt mandateEnds forLife witness := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [forLife, waysOut, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;> simp [witness]
  · intro c h
    have h1 : c.holdsOffice = false := h.1
    have h2 : c.holdsOffice = true := h.2
    rw [h1] at h2
    cases h2

/-- A judge of a basic court is finally convicted of an offence punishable by imprisonment, has not resigned or
retired, and the Council has not dismissed the judge. By the state law the mandate ended the day the judgment became final;
by the Constitution of Republika Srpska the judge holds the office. Two legal orders, neither norm yielding: genuine. -/
theorem conflict : GenuineConflict mandateEnds forLife :=
  ⟨witness, conflict_at⟩

/-- The reading not taken: a mandate that ends under čl. 88 st. 1 tač. g counts as a dismissal with cause under the law. -/
def forLifeUnlessLawEnds : Norm Situation Conduct :=
  { forLife with
    exceptions := { source := ustav "čl. 127 st. 1", holds := mandateEnds.scope } :: waysOut }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_ending_is_dismissal : ¬ GenuineConflict mandateEnds forLifeUnlessLawEnds := by
  intro ⟨_, h⟩
  exact h.1.2.1.2 _ (List.mem_cons_self ..) h.1.1.1

end BihLaw.Findings.Bih2367CrossCheck
