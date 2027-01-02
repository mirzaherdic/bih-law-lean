import BihLaw.Defeasible

/-!
# BIH-4080, cross-check (MH-3971): a patient's inspection of their own file on treatment for a mental disorder

Written from the articles, before the first module was opened.
* Brčko Zakon o zdravstvenoj zaštiti čl. 41 st. 1: 'Pacijent ima pravo uvida u svoju medicinsku dokumentaciju'. In force 11. 11. 2011 (čl. 190).
* Zakon o zaštiti lica s mentalnim poremećajima (12/06) čl. 14 st. 1: 'Ljekarska dokumentacija o liječenju lica s mentalnim poremećajima dostupna je isključivo sudu za
  potrebe postupka koji je u toku.' The law was adopted on 25. 1. 2006; the day of publication is not known, and any day of 2006 gives the same order.

**What is compared decides the pair.**
* *By the file*, for the patient who wants to see it: čl. 41 covers every file, čl. 14 only files on treatment of a mental disorder. Čl. 14 is the special and earlier rule,
  čl. 41 the later general one. The two rules point opposite ways and the conflict is genuine (`conflict`).
* *Each article whole*, with whoever wants to see the file: čl. 14 also shuts out everyone else (relatives, employers, authorities), and čl. 41 also covers every other file.
  The conditions cross and the later čl. 41 prevails (`settled_if_compared_whole`).
No clause of either act decides between these. A third reading: čl. 14 is about giving the file to others, and the patient is not among them (`no_conflict_if_others_only`).
For it: st. 2 speaks of the purpose for which 'se zahtijeva njeno dostavljanje', st. 4 of data for authorities with the person's consent, and čl. 13 keeps the secret from others,
not from the person; čl. 4 st. 1 and 2 give these persons the same conditions as everyone. Against it: 'isključivo sudu' has no such limit, and čl. 8, the list of the rights of these
persons, has none to see the file.
-/

namespace BihLaw.Findings.Bih4080CrossCheck

/-- A patient wants to see their own medical file. -/
structure File where
  /-- The file is on the treatment of a mental disorder. -/
  mentalTreatment : Bool

inductive Conduct where
  | show
  | refuse
  deriving DecidableEq

def health (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article := article }

def mental (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti lica s mentalnim poremećajima"
    gazette := "Službeni glasnik Brčko distrikta BiH 12/06", article := article }

theorem acts_ne : (health "čl. 41 st. 1").act ≠ (mental "čl. 14 st. 1").act := by decide

/-- Čl. 41 st. 1: the patient may see their own file, whatever it is about. -/
def mayInspect : Norm File Conduct :=
  { source := health "čl. 41 st. 1"
    enacted := 20111111
    scope := fun _ => True
    deontic := .permission fun _ c => c = .show }

/-- Čl. 14 st. 1: a file on the treatment of a mental disorder is open to the court alone, so not to the patient. -/
def courtOnly : Norm File Conduct :=
  { source := mental "čl. 14 st. 1"
    enacted := 20060202
    scope := fun s => s.mentalTreatment = true
    deontic := .duty fun _ c => c = .refuse }

def witness : File := { mentalTreatment := true }

/-- The witness: a patient treated for depression asks to see the file. Čl. 41 gives every patient that right, čl. 14 opens the file to the court alone. -/
theorem conflict : GenuineConflict mayInspect courtOnly :=
  have h := unsettled_specialis_posterior (a := courtOnly) (b := mayInspect)
    ⟨rfl, rfl, fun _ _ => trivial, { mentalTreatment := false }, trivial, fun h => Bool.noConfusion h⟩
    ⟨rfl, rfl, acts_ne, by decide, by decide⟩
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, .show, rfl, fun h => Conduct.noConfusion h⟩, h.2, h.1⟩

/-! ## Controls -/

/-- Someone wants to see a medical file. -/
structure Request where
  mentalTreatment : Bool
  /-- The person the file is about. -/
  byPatient : Bool
  /-- A court, for proceedings under way. -/
  byCourt : Bool

/-- Čl. 41 st. 1 whole. -/
def mayInspectWhole : Norm Request Conduct :=
  { source := health "čl. 41 st. 1"
    enacted := 20111111
    scope := fun s => s.byPatient = true
    deontic := .permission fun _ c => c = .show }

/-- Čl. 14 st. 1 whole: everyone but the court. -/
def courtOnlyWhole : Norm Request Conduct :=
  { source := mental "čl. 14 st. 1"
    enacted := 20060202
    scope := fun s => s.mentalTreatment = true ∧ s.byCourt = false
    deontic := .duty fun _ c => c = .refuse }

/-- Compared whole the conditions cross, and the later čl. 41 prevails: the patient sees the file. -/
theorem settled_if_compared_whole : Settled mayInspectWhole courtOnlyWhole := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_ne, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { mentalTreatment := true, byPatient := false, byCourt := false } ⟨rfl, rfl⟩
    exact Bool.noConfusion h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Čl. 14 st. 1 as a rule on giving the file to others. -/
def courtOnlyOthers : Norm Request Conduct :=
  { courtOnlyWhole with scope := fun s => s.mentalTreatment = true ∧ s.byCourt = false ∧ s.byPatient = false }

theorem no_conflict_if_others_only : ¬ GenuineConflict mayInspectWhole courtOnlyOthers :=
  fun ⟨_, hc, _⟩ => Bool.noConfusion ((show _ = true from hc.1.1).symm.trans hc.2.1.1.2.2)

end BihLaw.Findings.Bih4080CrossCheck
