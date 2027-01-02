import BihLaw.Findings.Bih4104

/-!
# BIH-4113: the title 'doktor/doktorica' after an integrated study of 300 or 360 ECTS: awarded in Kanton Sarajevo (titles rulebook 46/23 čl. 6, Zakon o visokom obrazovanju čl. 88 tač. c) vs no title may be awarded that the framework law or the state titles rulebook does not provide, and the law gives the doctor's title for the third cycle (Okvirni zakon čl. 6 st. 3, 4)

Formalized in MH-3650.

* Framework law čl. 6 st. 4: 'Osim zvanja koja se dodjeljuju honoris causa (počasni doktorat nauka), ne mogu se dodjeljivati nikakva druga zvanja koja nisu predviđena ovim zakonom, odnosno Pravilnikom o
  korištenju akademskih titula, te sticanju naučnih i stručnih zvanja.' By st. 5 the Council of Ministers makes that rulebook.
* Framework law čl. 5 st. 1, 6 st. 1 to 3: the titles the law itself provides: of a finished undergraduate study, of master, and of doctor (of science) at the end of the third cycle.
* Cantonal rulebook čl. 6, applied from 1. 10. 2024 (čl. 14 st. 1): 'Završetkom integrisanog studija koji traje pet ili šest godina studija, sa ostvarenih 300 odnosno 360 ECTS bodova, stiče se akademska titula
  odnosno zvanje magistar/magistra … odnosno zvanje doktor/doktorica za određenu stručnu oblast'. Cantonal law čl. 88 tač. c: 'integrisani studij koji vodi do … stručnog zvanja doktora ili ekvivalenta'.

**What is not known.** Whether the state titles rulebook was ever made, and whether it provides this title. The act lists of Službeni glasnik BiH that could be read (2007 to 2026) show none; 66 issues were not
conclusive (`documentation/leads/mh-3481-ks-higher-rulebooks.md`). The theorem takes as a hypothesis that it does not provide the title (`providedByStateRulebook`), which holds also if it was never made.

**The reading taken.** The ban holds with or without the rulebook, and 'zvanje doktor' after an integrated study is not the title čl. 6 st. 3 provides for the third cycle.

**The readings not taken**, each a control. No words decide between them and the one taken:
* the ban waits for the rulebook (`no_collision_if_ban_waits`);
* the title is an 'ekvivalent' of one the law names in čl. 5 st. 1 (`no_collision_if_equivalent`);
* the state rulebook provides it (`no_collision_if_rulebook_provides`).

Čl. 5 st. 3 takes the medical studies out of st. 1 (cycles and ECTS), not out of čl. 6. Which studies lead to the title is in the List of čl. 10 of the cantonal rulebook, which is not in the corpus; here it is
part of the situation that the study is one of them.
-/

namespace BihLaw.Findings.Bih4113

open BihLaw

/-- What was finished. -/
inductive Study where
  | firstCycle
  | secondCycle
  | integrated
  | thirdCycle
  deriving DecidableEq

inductive Title where
  | bachelor
  | master
  /-- 'Doktor/doktorica za određenu stručnu oblast'. -/
  | professionalDoctor
  /-- 'Doktor nauka'. -/
  | doctorOfScience
  deriving DecidableEq

/-- A person to whom an institution in Kanton Sarajevo awards a title. -/
structure Graduate where
  study : Study
  years : Nat
  ects : Nat
  /-- The study is one that leads to the professional title of doctor (law čl. 88 tač. c; the List of rulebook čl. 10). -/
  leadsToDoctor : Bool
  /-- The title is awarded from 1. 10. 2024 on (rulebook čl. 14 st. 1). -/
  sinceOctober2024 : Bool
  /-- The title is given honoris causa. -/
  honorary : Bool
  /-- The institution is a theological faculty, college or academy (framework law čl. 65 st. 1). -/
  theological : Bool
  /-- The state titles rulebook has been made. -/
  stateRulebookMade : Bool

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def titlesSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o stjecanju i korištenju akademskih titula, stručnih i naučnih/umjetničkih zvanja na visokoškolskim ustanovama na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 46/23, 3/24, 41/24", article }

/-- The titles the framework law itself provides (čl. 5 st. 1, 6 st. 1 to 3). An integrated study holds the first and the second cycle. -/
def providedByLaw : Study → Title → Bool
  | .firstCycle, .bachelor => true
  | .secondCycle, .master => true
  | .integrated, .bachelor => true
  | .integrated, .master => true
  | .thirdCycle, .doctorOfScience => true
  | _, _ => false

/-- Framework law čl. 6 st. 4: whether the state rulebook provides a title for a graduate. -/
def providedByStateRulebook : OpenTerm (Graduate × Title) :=
  { term := "predviđena ovim zakonom, odnosno Pravilnikom o korištenju akademskih titula, te sticanju naučnih i stručnih zvanja"
    source := frameworkSource "čl. 6 st. 4"
    decidedBy := "the Council of Ministers of BiH, which makes the rulebook (čl. 6 st. 5); the record is Službeni glasnik BiH"
    why := "no act list that could be read shows the rulebook, and 66 issues were not conclusive, so neither its existence nor its content is known" }

/-- Framework law čl. 6 st. 4, quoted above. Exceptions: titles honoris causa (the same paragraph) and theological institutions (čl. 65 st. 1). Compliant: a title the law or the state rulebook provides. -/
def onlyProvidedTitles : Norm Graduate Title :=
  { source := frameworkSource "čl. 6 st. 4"
    enacted := 20070815
    scope := fun _ => True
    exceptions := [⟨frameworkSource "čl. 6 st. 4", fun s => s.honorary = true⟩, ⟨frameworkSource "čl. 65 st. 1", fun s => s.theological = true⟩]
    deontic := .duty fun s t => providedByLaw s.study t = true ∨ providedByStateRulebook.Holds (s, t) }

/-- A five- or six-year integrated study with 300 or 360 ECTS that leads to the title of doctor. -/
def Graduate.DoctorCase (s : Graduate) : Prop :=
  s.study = .integrated ∧ ((s.years = 5 ∧ s.ects = 300) ∨ (s.years = 6 ∧ s.ects = 360)) ∧ s.leadsToDoctor = true

/-- Cantonal rulebook čl. 6, quoted above. Conditions: such a study, a title awarded from 1. 10. 2024. Allowed: the professional title of doctor. -/
def doctorAfterIntegrated : Norm Graduate Title :=
  { source := titlesSource "čl. 6"
    enacted := 20231103
    scope := fun s => s.DoctorCase ∧ s.sinceOctober2024 = true
    deontic := .permission fun _ t => t = .professionalDoctor }

/-- Cantonal law čl. 88 tač. c, quoted above. It gives no length or ECTS itself (čl. 89 st. 3: at least 300, at least 360). -/
def lawDoctorAfterIntegrated : Norm Graduate Title :=
  { source := Bih4104.lawSource "čl. 88 tač. c"
    enacted := 20220916
    scope := fun s => s.study = .integrated ∧ s.leadsToDoctor = true
    deontic := .permission fun _ t => t = .professionalDoctor }

/-- The ban governs every ordinary award at an institution that is not theological. -/
theorem ban_applies {s : Graduate} (hh : s.honorary = false) (ht : s.theological = false) : onlyProvidedTitles.applies s := by
  refine ⟨trivial, fun e he => ?_⟩
  rcases List.mem_cons.1 he with rfl | he
  · show ¬ s.honorary = true
    rw [hh]; exact Bool.noConfusion
  · rw [List.mem_singleton.1 he]
    show ¬ s.theological = true
    rw [ht]; exact Bool.noConfusion

/-- The professional title of doctor is not among the law's own titles, whatever was studied. -/
theorem professionalDoctor_not_in_law (x : Study) : providedByLaw x .professionalDoctor = false := by cases x <;> rfl

/-- A graduate of a six-year integrated study of medicine of 360 ECTS, awarded the title on 1. 3. 2025; no state rulebook known. -/
def physician : Graduate :=
  { study := .integrated, years := 6, ects := 360, leadsToDoctor := true, sinceOctober2024 := true, honorary := false, theological := false, stateRulebookMade := false }

theorem barred {s : Graduate} (h : ¬ providedByStateRulebook.Holds (s, .professionalDoctor)) :
    ¬ (providedByLaw s.study .professionalDoctor = true ∨ providedByStateRulebook.Holds (s, .professionalDoctor)) := by
  rintro (h1 | h1)
  · rw [professionalDoctor_not_in_law] at h1
    exact Bool.noConfusion h1
  · exact h h1

/-- **Witness**: a student of medicine finishes an integrated study of six years and 360 ECTS and is awarded the title of doctor on 1. 3. 2025. The cantonal rulebook allows it. The framework law does not
name the title for such a study, so if the state rulebook does not provide it either (the hypothesis), it may not be awarded. -/
theorem conflict (h : ¬ providedByStateRulebook.Holds (physician, .professionalDoctor)) :
    GenuineConflict doctorAfterIntegrated onlyProvidedTitles :=
  ⟨physician,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inr ⟨rfl, rfl⟩, rfl⟩, rfl⟩, ban_applies rfl rfl, .professionalDoctor, rfl, barred h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The canton's law collides in the same way as its rulebook. -/
theorem conflict_with_cantonal_law (h : ¬ providedByStateRulebook.Holds (physician, .professionalDoctor)) :
    GenuineConflict lawDoctorAfterIntegrated onlyProvidedTitles :=
  ⟨physician,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ban_applies rfl rfl, .professionalDoctor, rfl, barred h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- If the state rulebook provides the title, nothing collides. -/
theorem no_collision_if_rulebook_provides {s : Graduate} (h : providedByStateRulebook.Holds (s, .professionalDoctor)) :
    ¬ Collide doctorAfterIntegrated onlyProvidedTitles s := by
  rintro ⟨_, _, t, ht, hn⟩
  have ht' : t = .professionalDoctor := ht
  subst ht'
  exact hn (Or.inr h)

/-- The ban read as waiting for the rulebook that is to complete the list. -/
def banOnceRulebookMade : Norm Graduate Title :=
  { onlyProvidedTitles with scope := fun s => s.stateRulebookMade = true }

theorem no_collision_if_ban_waits {s : Graduate} (h : s.stateRulebookMade = false) : ¬ Collide doctorAfterIntegrated banOnceRulebookMade s := by
  intro hc
  have h' : s.stateRulebookMade = true := hc.2.1.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- 'Ili ekvivalenta' (čl. 5 st. 1) read to take in the traditional professional title after an integrated study. -/
def equivalentCounts : Norm Graduate Title :=
  { onlyProvidedTitles with
    deontic := .duty fun s t => providedByLaw s.study t = true ∨ (s.study = .integrated ∧ t = .professionalDoctor) ∨ providedByStateRulebook.Holds (s, t) }

theorem no_collision_if_equivalent (s : Graduate) : ¬ Collide doctorAfterIntegrated equivalentCounts s := by
  rintro ⟨⟨⟨⟨hi, _⟩, _⟩, _⟩, _, t, ht, hn⟩
  exact hn (Or.inr (Or.inl ⟨hi, ht⟩))

end BihLaw.Findings.Bih4113
