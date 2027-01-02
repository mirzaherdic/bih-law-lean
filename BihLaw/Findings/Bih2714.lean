import BihLaw.Defeasible

/-!
# BIH-2714: from which day the three years since a disciplinary dismissal are counted (FBiH decree 95/22 čl. 13 tač. c vs appointments law čl. 7 st. 1 tač. b)

Formalized in MH-3079. Decree: 95/22, on the bodies of the federal institutions of social protection. Laws: appointments law (12/03, 34/03, 65/13); ZUSZ (64/22).

* Decree čl. 13 tač. c: the candidate must prove 'da nije otpušten iz državne službe kao rezultat disciplinske mjere … u periodu od tri godine prije dana prijavljivanja'.
* Decree čl. 22 st. 2: 'Komisija će isključiti iz dalje konkursne procedure kandidata za koga se … utvrdi da ne ispunjava opšte i posebne uslove'.
* Decree čl. 24 st. 1: candidates found to meet 'opšte i posebne uslove' 'uvrštavaju se na Listu uspješnih kandidata'.
* Decree čl. 14 st. 1: proof of 'opštih uslova utvrđenih odredbama propisa o ministarskim, vladinim i drugim imenovanjima, kao i odredbama ove uredbe'.
* Appointments law čl. 7 st. 1: 'a) da su stariji od 18 godina. b) da nisu otpušteni … u periodu od tri godine prije dana objavljivanja upražnjene pozicije, c) da se na njih ne odnosi član IX. 1. Ustava'.
* Appointments law čl. 10 st. 1 to 3: the commission examines the applications received in time, draws up 'listu s užim izborom najboljih kandidata koji ispunjavaju kriterije za imenovanje'; nobody who is not
  favourably assessed by the criteria is put on it.
* ZUSZ čl. 47 st. 1, 55 st. 1, 62 st. 1: the general conditions are those of the appointments law. St. 3 of čl. 47 (and its parallels) leaves to the Government only the procedure of proof and the documents.

**Two directions.**
1. Dismissed less than three years before the publication, more than three years before the application (the claim as MH-1610 recorded it): **no collision** (`no_conflict_before_publication`). Decree čl. 14 st. 1
   names the law's general conditions beside its own, so a candidate must meet both, and the decree does not order the commission to enter one who fails the law's. If čl. 13 were the whole list, they would collide
   (`conflict_if_decree_list_complete`).
2. Dismissed after the publication and before the application: the decree has the candidate excluded, and the law's conditions are met. This is the finding (`conflict`).

**What direction 2 rests on.** The law lists only the best, which the commission decides (`best`, hypothesis). The exclusion also falls away if the decree's day is one of the 'standardi' of čl. 7 st. 2 of the law
(`no_conflict_if_standard`), or if decree čl. 7 st. 2 ('kandidati moraju ispunjavati uslove javnog konkursa s danom njegove objave') moves the test back to the publication (`no_conflict_if_tested_at_publication`).

**Priority.** A bylaw against a law of one legal order: never settled; the law prevails.
-/

namespace BihLaw.Findings.Bih2714

/-- An applicant for the boards or the post of director. Days are written `YYYYMMDD`. -/
structure Candidate where
  adult : Bool
  citizen : Bool
  /-- The day of a dismissal from the civil service as a disciplinary measure. -/
  dismissed : Option Nat
  /-- Čl. IX.1 of the Constitution of BiH applies to the person. -/
  barredByIX1 : Bool
  published : Nat
  applied : Nat
  /-- The application is complete and in time. -/
  inOrder : Bool
  /-- The special conditions of ZUSZ (čl. 47 st. 2, 55 st. 2, 62 st. 2) are met. -/
  special : Bool

inductive Outcome where
  | excluded
  | listed
  deriving DecidableEq, Repr

/-- Dismissed in the three years before `day` (three years are 30000 in `YYYYMMDD`). -/
def DismissedBefore (s : Candidate) (day : Nat) : Prop :=
  ∃ d, s.dismissed = some d ∧ d < day ∧ day ≤ d + 30000

/-- The general conditions of the appointments law, čl. 7 st. 1. -/
def LawConditions (s : Candidate) : Prop :=
  s.adult = true ∧ ¬ DismissedBefore s s.published ∧ s.barredByIX1 = false

/-- Decree čl. 13 tač. a to d; `day` is the day the three years are counted from. -/
def DecreeConditions (s : Candidate) (day : Nat) : Prop :=
  s.citizen = true ∧ s.adult = true ∧ ¬ DismissedBefore s day ∧ s.barredByIX1 = false

def decree (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim ustanovama socijalne zaštite",
    gazette := "Službene novine Federacije BiH 95/22", article }

def appointments (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- 'Najboljih kandidata' (čl. 10 st. 2 of the appointments law): which of the candidates who meet the conditions are the best ones. -/
def best : OpenTerm Candidate :=
  { term := "najboljih kandidata", source := appointments "čl. 10 st. 2", decidedBy := "the selection commission",
    why := "the law names principles (čl. 3) and no measure or number; the commission weighs the candidates" }

/-- Decree čl. 22 st. 2 with čl. 13 (quoted above): an application in order, a general condition of the decree not met. -/
def exclude (day : Candidate → Nat) : Norm Candidate Outcome :=
  { source := decree "čl. 22 st. 2, čl. 13 tač. c"
    scope := fun s => s.inOrder = true ∧ ¬ DecreeConditions s (day s)
    deontic := .duty fun _ c => c = .excluded }

/-- Appointments law čl. 10 st. 1, 2 with čl. 7 st. 1 (quoted above): an application in order, all conditions of the laws met, one of the best. `standard`: the decree's conditions are further standards of čl. 7 st. 2. -/
def shortlist (standard : Prop) : Norm Candidate Outcome :=
  { source := appointments "čl. 10 st. 2, čl. 7 st. 1"
    scope := fun s => s.inOrder = true ∧ LawConditions s ∧ s.special = true ∧ best.Holds s
    exceptions := [{ source := appointments "čl. 7 st. 2"
                     holds := fun s => standard ∧ ¬ DecreeConditions s s.applied }]
    deontic := .duty fun _ c => c = .listed }

/-- Vacancy published on 5. 1. 2026, dismissal on 9. 1. 2026, application on 15. 1. 2026. -/
def witness : Candidate :=
  { adult := true, citizen := true, dismissed := some 20260109, barredByIX1 := false, published := 20260105, applied := 20260115, inOrder := true, special := true }

theorem witness_meets_law : LawConditions witness :=
  ⟨rfl, fun ⟨d, hd, h, _⟩ => by cases hd; exact absurd h (by decide), rfl⟩

theorem witness_fails_decree : ¬ DecreeConditions witness witness.applied :=
  fun h => h.2.2.1 ⟨20260109, rfl, by decide, by decide⟩

/-- The witness in words: a candidate dismissed from the civil service four days after the vacancy was published applies six days later and is otherwise among the best. The decree has the commission exclude them, since
the dismissal came before the application; under the law it is no bar, since it did not come before the publication, and the commission puts them on the list. -/
theorem conflict (h : best.Holds witness) : GenuineConflict (exclude (·.applied)) (shortlist False) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, witness_fails_decree⟩,
      ⟨⟨rfl, witness_meets_law, rfl, h⟩, fun e he hh => by rw [List.mem_singleton.mp he] at hh; exact hh.1⟩,
      fun _ hc => Outcome.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If the decree's conditions are standards the law lets be added, nothing collides. -/
theorem no_conflict_if_standard : ¬ GenuineConflict (exclude (·.applied)) (shortlist True) :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.mem_singleton.mpr rfl) ⟨trivial, h.1.1.2⟩

/-- If decree čl. 7 st. 2 moves the test to the day of publication, the dismissal excludes nobody the law's condition does not exclude: a citizen who meets the law's conditions is not excluded. -/
theorem no_conflict_if_tested_at_publication (s : Candidate) (hc : s.citizen = true) :
    ¬ GenuineConflictAt (exclude (·.published)) (shortlist False) s :=
  fun h => h.1.1.1.2 ⟨hc, h.1.2.1.1.2.1.1, h.1.2.1.1.2.1.2.1, h.1.2.1.1.2.1.2.2⟩

/-- Decree čl. 24 st. 1: who meets the general and special conditions is entered on the list. `both`: the general conditions are also those of the law (decree čl. 14 st. 1). -/
def enter (both : Prop) : Norm Candidate Outcome :=
  { source := decree "čl. 24 st. 1, čl. 13 tač. c, čl. 14 st. 1"
    scope := fun s => s.inOrder = true ∧ DecreeConditions s s.applied ∧ s.special = true ∧ (both → LawConditions s)
    deontic := .duty fun _ c => c = .listed }

/-- Appointments law čl. 10 st. 3 with čl. 7 st. 1: who does not meet the law's conditions is not listed. -/
def notListed : Norm Candidate Outcome :=
  { source := appointments "čl. 10 st. 3, čl. 7 st. 1 tač. b"
    scope := fun s => ¬ LawConditions s
    deontic := .duty fun _ c => c ≠ .listed }

/-- Direction 1, the reading taken: both sets of conditions must be met, so no case falls under both norms. -/
theorem no_conflict_before_publication : ¬ GenuineConflict (enter True) notListed :=
  fun ⟨_, h, _⟩ => h.2.1.1 (h.1.1.2.2.2 trivial)

/-- Dismissal on 10. 1. 2023, vacancy published on 5. 1. 2026, application on 12. 1. 2026. -/
def early : Candidate := { witness with dismissed := some 20230110, applied := 20260112 }

/-- Direction 1, the reading not taken: decree čl. 13 is the whole list. -/
theorem conflict_if_decree_list_complete : GenuineConflict (enter False) notListed :=
  ⟨early,
    ⟨Norm.applies_of_no_exceptions rfl
        ⟨rfl, ⟨rfl, rfl, fun ⟨d, hd, _, h⟩ => by cases hd; exact absurd h (by decide), rfl⟩, rfl, fun h => h.elim⟩,
      Norm.applies_of_no_exceptions rfl fun h => h.2.1 ⟨20230110, rfl, by decide, by decide⟩,
      fun _ h => h.2 h.1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2714
