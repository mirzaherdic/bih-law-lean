import BihLaw.Defeasible

/-!
# BIH-3098, cross-check (MH-3698)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Act: Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi
(Službene novine Srednjobosanskog kantona 4/13), read whole.

## Readings

* *čl. 19 st. 1* covers every subject, 'ako nastavnim planom i programom nije propisano drugačije'. That condition stands in the
  sentence itself, so it is in `scope`. A curriculum that says nothing of written checks, nor of the number or form of
  checks, has not provided otherwise. If its silence were enough, nothing would collide (`no_collision_if_silence_is_otherwise`).
* *čl. 15 st. 1* ('samo iz onih nastavnih predmeta') is a ban on graded written checks in the other subjects.
* *Which rule is the special one* depends on how the two are cut. With the proviso in `scope` the conditions cross and
  nothing orders them (`conflict`). With the proviso kept apart as an exception the ban is the narrower rule and
  prevails (`settled_if_proviso_exception`). With 'samo' read as one rule for all subjects, čl. 19 is the narrower one
  (`settled_if_ban_general`).
* *čl. 15 st. 3* says how often learning 'može se … provjeravati' in a subject without prescribed written forms, and does not
  say in which form. The article's title is '(Broj pisanih provjera)', so the number may be one of written checks.
  On that reading one written check is allowed there and nothing collides (`no_collision_if_st3_allows_writing`);
  against it, st. 1 has 'samo' and st. 4 lists its own exception.
-/

namespace BihLaw.Findings.Bih3098CrossCheck

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article }

/-- One pupil in one subject the pupil attends and is graded in, in one half-year, in a school that is not an art
school (there commissions set the ways of assessment, čl. 10 st. 4). -/
structure Predmet where
  /-- The curriculum prescribes written forms of checking for the subject. -/
  propisaniPisaniOblici : Bool
  /-- The curriculum provides otherwise than one written and one oral check in a half-year. -/
  propisanoDrugacije : Bool
  /-- The pupil is one 's teškoćama' (čl. 15 st. 4). -/
  ucenikSTeskocama : Bool
  /-- The planned written check was given up in an exceptional situation (čl. 17 st. 6; added after the comparison). -/
  odustalo : Bool

/-- The graded checks of the half-year; the initial test is not graded and not counted (čl. 12). -/
structure Provjere where
  pisanih : Nat
  usmenih : Nat

/-- čl. 17 st. 6: "U iznimnim situacijama moguće je odgoditi planiranu pisanu provjeru ili odustati od pisanoga
provjeravanja utvrđenog "okvirnim vremenskim planom pisanih provjera"." -/
def odustajanje : Exception Predmet :=
  { source := pravilnik "čl. 17 st. 6", holds := fun s => s.odustalo = true }

/-- čl. 19 st. 1: "(1) Učenikov uspjeh u svakom predmetu ocjenjuje se, prema elementima iz člana 18. ovoga pravilnika,
najmanje kroz jedno pisano i jedno usmeno provjeravanje i ocjenjivanje, u pojedinom polugodištu, ako nastavnim planom
i programom nije propisano drugačije." -/
def najmanjeJednoPisano : Norm Predmet Provjere :=
  { source := pravilnik "čl. 19 st. 1",
    scope := fun s => s.propisanoDrugacije = false,
    exceptions := [odustajanje],
    deontic := .duty fun _ c => 1 ≤ c.pisanih ∧ 1 ≤ c.usmenih }

/-- čl. 15 st. 4: "(4) Iznimno od stava (1) ovoga člana, učenici s teškoćama mogu se pisanim oblikom provjeravati i
ocjenjivati iz svih nastavnih predmeta." -/
def teskoce : Exception Predmet :=
  { source := pravilnik "čl. 15 st. 4", holds := fun s => s.ucenikSTeskocama = true }

/-- čl. 15 st. 1: "(1) Učenikovo znanje se provjerava pisanim oblikom i ocjenjuje samo iz onih nastavnih predmeta za
koje su nastavnim planom i programom propisani pisani oblici provjeravanja." -/
def samoGdjeJePropisano : Norm Predmet Provjere :=
  { source := pravilnik "čl. 15 st. 1",
    scope := fun s => s.propisaniPisaniOblici = false,
    exceptions := [teskoce],
    deontic := .duty fun _ c => c.pisanih = 0 }

/-- A pupil without difficulties in a subject whose curriculum prescribes no written forms and is silent on the number
and form of checks. -/
def witness : Predmet :=
  { propisaniPisaniOblici := false, propisanoDrugacije := false, ucenikSTeskocama := false,
    odustalo := false }

/-- In `witness` čl. 19 st. 1 asks for a graded written check in the half-year, since the curriculum does not provide
otherwise; čl. 15 st. 1 allows none, since it prescribes no written forms. One act, conditions that cross (a subject with
prescribed written forms; a subject whose curriculum provides for oral checks alone), no clause on priority. -/
theorem conflict : GenuineConflict najmanjeJednoPisano samoGdjeJePropisano := by
  refine ⟨witness, ⟨⟨rfl, by simp [najmanjeJednoPisano, odustajanje, witness]⟩,
    ⟨rfl, by simp [samoGdjeJePropisano, teskoce, witness]⟩, ?_⟩, ?_⟩
  · intro c ⟨⟨h1, _⟩, h2⟩
    have h2' : c.pisanih = 0 := h2
    omega
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, false, false⟩) rfl (by simp [samoGdjeJePropisano]))
      (not_moreSpecific_of (t := ⟨false, true, false, false⟩) rfl (by simp [najmanjeJednoPisano]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: for a pupil with difficulties the ban is lifted. -/
theorem no_collision_with_difficulties (s : Predmet) (h : s.ucenikSTeskocama = true) :
    ¬ Collide najmanjeJednoPisano samoGdjeJePropisano s :=
  not_collide_of_defeated_right ⟨teskoce, by simp [samoGdjeJePropisano], h⟩

/-- The other reading: a curriculum without written forms has thereby provided otherwise. -/
def najmanjeJednoPisanoSutnja : Norm Predmet Provjere :=
  { najmanjeJednoPisano with
    scope := fun s => s.propisanoDrugacije = false ∧ s.propisaniPisaniOblici = true }

theorem no_collision_if_silence_is_otherwise (s : Predmet) :
    ¬ Collide najmanjeJednoPisanoSutnja samoGdjeJePropisano s := by
  intro ⟨⟨⟨_, ha⟩, _⟩, ⟨hb, _⟩, _⟩
  have hb' : s.propisaniPisaniOblici = false := hb
  rw [hb'] at ha
  cases ha

/-- The other reading: čl. 15 st. 3 lets a subject without prescribed written forms be checked in writing too. -/
def samoGdjeJePropisanoUzStav3 : Norm Predmet Provjere :=
  { samoGdjeJePropisano with exceptions := [teskoce,
      { source := pravilnik "čl. 15 st. 3", holds := fun s => s.propisaniPisaniOblici = false }] }

theorem no_collision_if_st3_allows_writing (s : Predmet) :
    ¬ Collide najmanjeJednoPisano samoGdjeJePropisanoUzStav3 s := by
  intro ⟨_, ⟨hb, he⟩, _⟩
  exact he { source := pravilnik "čl. 15 st. 3", holds := fun s => s.propisaniPisaniOblici = false }
    (by simp [samoGdjeJePropisanoUzStav3]) hb

/-- The same duty with its proviso kept apart as an exception. -/
def najmanjeJednoPisanoIzuzetak : Norm Predmet Provjere :=
  { najmanjeJednoPisano with
    scope := fun _ => True
    exceptions := [odustajanje,
      { source := pravilnik "čl. 19 st. 1", holds := fun s => s.propisanoDrugacije = true }] }

/-- Then the ban is strictly narrower and prevails: *lex specialis*. -/
theorem settled_if_proviso_exception : Settled samoGdjeJePropisano najmanjeJednoPisanoIzuzetak :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨true, false, false, false⟩, trivial, by simp [samoGdjeJePropisano]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 15 st. 1 read as one rule for every subject: a written check only if the curriculum prescribes written forms. -/
def samoOpceRavnanje : Norm Predmet Provjere :=
  { samoGdjeJePropisano with
    scope := fun _ => True
    deontic := .duty fun s c => c.pisanih = 0 ∨ s.propisaniPisaniOblici = true }

/-- Then the duty, with its proviso in `scope`, is the narrower one and prevails. -/
theorem settled_if_ban_general : Settled najmanjeJednoPisano samoOpceRavnanje :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨true, true, false, false⟩, trivial, by simp [najmanjeJednoPisano]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3098CrossCheck
