import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2368, cross-check (MH-2182)

Second formalization, written without reading `BihLaw.Findings.Bih2368` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**State law.** Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, čl. 88:

* st. 1: "Mandat sudije ili tužioca prestaje: … f) ako se dokaže na osnovu medicinske dokumentacije da je trajno izgubio
  radnu sposobnost za vršenje dužnosti sudije ili tužioca. g) kada je pravosnažnom presudom osuđen za krivično djelo za
  koje je zakonom predviđena kazna zatvora."
* st. 4: "Mandat sudije ili tužioca iz tač. (e) i (f) ističe na dan koji utvrdi Vijeće, a iz tačke g) stav (1) ovog
  člana na dan pravosnažnosti presude." Dismissal after disciplinary proceedings is tač. e, apart from both.
* čl. 17 tač. 1: the Council appoints the judges of Brčko District too.

**Statut Brčko distrikta**, čl. 73 st. 1: "Svako imenovanje sudija u Distriktu je doživotno, osim u slučaju ostavke ili
obaveznog penzionisanja s navršenih sedamdeset (70) godina života ili ukoliko su smijenjeni zbog dokazanog kršenja dužnosti."

* Lost capacity is no way out here: 'obavezno penzionisanje' is tied to the age of 70, and illness is no breach of duty.
* A conviction alone is no dismissal ('smijenjeni'), and the offence may have nothing to do with the judge's duties.
* Čl. 70 gives the Council the appointment and dismissal of the District's judges "prema odredbama ovog statuta i primjenjivim
  zakonima Bosne i Hercegovine": both together, so it does not make čl. 73 give way (no `yields`).
* Čl. 1 st. 4: laws of BiH "direktno su primjenljivi na cijeloj teritoriji Distrikta"; "Zakoni i odluke svih vlasti Distrikta
  moraju biti u skladu s važećim zakonima … Bosne i Hercegovine". So both norms govern. The second sentence speaks of the
  District's laws and decisions, not of the Statute; were it read to reach the Statute, the state law would prevail as
  the superior norm, which does not settle a collision either.

**The conduct.** Whether the judge is treated as holding the office.
-/

namespace BihLaw.Findings.Bih2368CrossCheck

open BihLaw

/-- A judge, on a day after the facts below. -/
structure Situation where
  /-- a judge of the Osnovni sud or the Apelacioni sud of Brčko District -/
  brckoJudge : Bool
  /-- medical records prove that the judge has permanently lost the capacity to do the work of a judge -/
  incapacityProved : Bool
  /-- the day the Council fixed for the end of the mandate for that reason (čl. 88 st. 4) has come -/
  councilDayReached : Bool
  /-- convicted by a final judgment -/
  finallyConvicted : Bool
  /-- of an offence for which the law prescribes imprisonment -/
  prisonPrescribed : Bool
  resigned : Bool
  /-- completed years of age -/
  age : Nat
  /-- dismissed for a proven breach of duty -/
  dismissedForBreach : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the judge is treated as holding the office -/
  holdsOffice : Bool
  deriving Repr, DecidableEq

def vstv (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

def statut (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution,
    act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
    article }

/-- Čl. 88 st. 1 tač. f with st. 4: the permanent loss of capacity is proved by medical records and the day the Council
fixed has come. The article speaks of every judge; `brckoJudge` is no condition of it. -/
def endsByIncapacity : Norm Situation Conduct :=
  { source := vstv "čl. 88 st. 1 tač. f, st. 4",
    scope := fun s => s.incapacityProved = true ∧ s.councilDayReached = true,
    deontic := .duty fun _ c => c.holdsOffice = false }

/-- Čl. 88 st. 1 tač. g with st. 4: convicted by a final judgment of an offence for which the law prescribes
imprisonment; the mandate ends the day the judgment is final. -/
def endsByConviction : Norm Situation Conduct :=
  { source := vstv "čl. 88 st. 1 tač. g, st. 4",
    scope := fun s => s.finallyConvicted = true ∧ s.prisonPrescribed = true,
    deontic := .duty fun _ c => c.holdsOffice = false }

/-- The ways out čl. 73 st. 1 names: resignation, compulsory retirement at 70, dismissal for a proven breach of duty. -/
def waysOut : List (Exception Situation) :=
  [{ source := statut "čl. 73 st. 1", holds := fun s => s.resigned = true },
   { source := statut "čl. 73 st. 1", holds := fun s => 70 ≤ s.age },
   { source := statut "čl. 73 st. 1", holds := fun s => s.dismissedForBreach = true }]

/-- 'Svako imenovanje sudija u Distriktu je doživotno', save for the `waysOut`. -/
def forLife : Norm Situation Conduct :=
  { source := statut "čl. 73 st. 1",
    scope := fun s => s.brckoJudge = true,
    exceptions := waysOut,
    deontic := .duty fun _ c => c.holdsOffice = true }

/-- A judge of the Osnovni sud aged 50, proved by medical records to have permanently lost the capacity for the work; the
Council fixed the day the mandate ends and it has come. No resignation, no breach of duty, no conviction. -/
def incapacitated : Situation :=
  { brckoJudge := true, incapacityProved := true, councilDayReached := true, finallyConvicted := false,
    prisonPrescribed := false, resigned := false, age := 50, dismissedForBreach := false }

/-- A judge of the Osnovni sud aged 50, finally convicted of an offence punishable by imprisonment, for example causing a
road accident in private life; not dismissed for a breach of duty. -/
def convicted : Situation :=
  { brckoJudge := true, incapacityProved := false, councilDayReached := false, finallyConvicted := true,
    prisonPrescribed := true, resigned := false, age := 50, dismissedForBreach := false }

/-- The Statute governs each Brčko judge who has not left in one of its three ways. -/
theorem forLife_applies {s : Situation} (hb : s.brckoJudge = true) (hr : s.resigned = false) (ha : s.age < 70)
    (hd : s.dismissedForBreach = false) : forLife.applies s := by
  refine ⟨hb, ?_⟩
  intro e he
  simp only [forLife, waysOut, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · simp [hr]
  · exact Nat.not_le.mpr ha
  · simp [hd]

/-- The office cannot both have ended and be held. -/
theorem no_common_conduct (c : Conduct) : ¬ (c.holdsOffice = false ∧ c.holdsOffice = true) := by
  intro ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- The incapacitated judge: by the state law the mandate has ended; by the Statute the appointment is for life and none of
its three ways out has occurred. Two legal orders, neither norm yielding: genuine. -/
theorem conflict : GenuineConflict endsByIncapacity forLife :=
  ⟨incapacitated,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, forLife_applies rfl rfl (by decide) rfl, no_common_conduct⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the convicted judge, on tač. g. -/
theorem conflict_conviction : GenuineConflict endsByConviction forLife :=
  ⟨convicted,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, forLife_applies rfl rfl (by decide) rfl, no_common_conduct⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2368CrossCheck
