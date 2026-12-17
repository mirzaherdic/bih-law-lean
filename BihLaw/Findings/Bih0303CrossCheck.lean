import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0303, cross-check (MH-504)

Second formalization, written without reading `BihLaw.Findings.Bih0303` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/pravilnik-o-ocjenjivanju-ucenika-u-nastavi-i-polaganju-ispita-u-srednjoj-skoli/` (24/19, the
Ministry's copy) and `corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20,
55/23, 59/26 applied by hand).

**The bylaw.** Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (24/19),
adopted by the Minister under the law's čl. 78 st. 11 ("Ministar donosi pravilnik o ocjenjivanju učenika
u nastavi i polaganju ispita u srednjoj školi"):

* čl. 1: "Овим правилником прописују се критеријуми и начин оцјењивања ученика у настави, начин и
  вријеме полагања испита у средњој школи".
* čl. 26 st. 1 (lead-in): "Оцјена из владања се смањује у случају када је ученику изречена
  васпитнодисциплинска мјера за повреду обавезе ученика и неоправданог изостајања са наставе …, и то:"
  and t. 5: "ако ученик неоправдано изостане са наставе више од 26 часова, престаје му статус редовног
  ученика." No decision, no body, no procedure: the status ends of itself once the count passes 26.

**The law.** Zakon o srednjem obrazovanju i vaspitanju:

* čl. 86 st. 1: "Učenik gubi status redovnog učenika: 1) završavanjem obrazovanja, 2) ispisivanjem iz
  škole, 3) isključenjem iz škole, 4) napuštanjem škole, 5) kada izgubi pravo na redovno školovanje."
  st. 3: "Postupak i uslovi za utvrđivanje prestanka statusa redovnog učenika utvrđuju se aktima škole."
* čl. 83 st. 2 t. 11: a graver breach ('teža povreda obaveze učenika') is "neopravdano izostajanje sa
  nastave i drugih oblika obrazovno-vaspitnog rada".
* čl. 83 st. 1: "Isključenje iz škole kao vaspitno-disciplinska mjera može se izreći samo za težu
  povredu obaveze učenika."
* čl. 83 st. 3: "Na osnovu odluke nastavničkog vijeća o isključenju učenika iz škole, direktor škole
  donosi rješenje o isključenju učenika iz škole."
* čl. 83 st. 4: the pupil or parent "ima pravo da podnese žalbu na rješenje o isključenju učenika iz
  škole školskom odboru u roku od osam dana od dana prijema rješenja."

Read together: unexcused absence ends regular status, under the law, only through expulsion (čl. 86 st. 1
t. 3), which takes the teachers' council's decision and the director's rješenje, open to appeal. The
other grounds of čl. 86 st. 1 are facts of another kind (completion, withdrawal, leaving the school) or a
loss of the right that the law itself states (čl. 77 st. 7, čl. 84 st. 11).

**The collision.** A regular pupil has 27 unexcused lessons, keeps attending, and no one has decided on
expulsion. The bylaw lets the school treat the pupil's regular status as ended (it ended of itself); the
law forbids ending it without the teachers' council's decision and the director's rješenje. A bylaw
against its law, neither yielding: genuine (`unsettled_of_rank_ne`); the law is to be applied
(`law_prevails`).

**Readings.**

* The bylaw's t. 5 is read as what it says: an end of status by operation of the rule, not a measure the
  teachers' council imposes (that is st. 2, which repeats the law). As a norm it is a permission (here
  read as the weakest thing it gives): the school may treat the status as ended.
* 'Kada izgubi pravo na redovno školovanje' (čl. 86 st. 1 t. 5) is not read as filled by the bylaw: the
  Minister's bylaw rests on čl. 78 st. 11 (assessment and examinations), and the conditions for ending
  the status are left to the school's acts (čl. 86 st. 3), not to the Minister.
* After the comparison with `BihLaw.Findings.Bih0303` (MH-504): the blind version folded every other ground
  of čl. 86 st. 1 into one `Bool` the witness set to false. T. 4 ('napuštanjem škole') and t. 5 are open
  terms the school determines under its acts (st. 3), so they are now `OpenTerm`s and the theorems take as
  hypotheses that neither is met in the witness, as the first module does (docs/method.md, "Open terms").
* The law's duty is encoded in its weakest form: ending the status for absence needs the council's
  decision and the director's rješenje (the appeal of st. 4 presupposes the rješenje). A stricter reading
  (the appeal decided, the decision final) only widens the clash.
-/

namespace BihLaw.Findings.Bih0303CrossCheck

open BihLaw

/-- A regular pupil of a secondary school, with the count of unexcused lessons and the steps taken. -/
structure Situation where
  /-- the pupil has the status of a regular pupil ('status redovnog učenika') -/
  regularPupil : Bool
  /-- lessons missed without excuse ('neopravdano izostane sa nastave … časova') -/
  unexcusedLessons : Nat
  /-- čl. 83 st. 3: the teachers' council decided to expel the pupil -/
  councilDecision : Bool
  /-- čl. 83 st. 3: the director issued the rješenje on expulsion -/
  directorRjesenje : Bool
  /-- čl. 86 st. 1 t. 1: education completed -/
  completed : Bool
  /-- čl. 86 st. 1 t. 2: withdrawn from the school ('ispisivanjem iz škole') -/
  withdrawn : Bool
  deriving Repr, DecidableEq

/-- Whether the school treats the pupil's regular status as ended. -/
structure Conduct where
  endStatus : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Law čl. 86 st. 1 t. 4: 'napuštanjem škole'. Added after the comparison (see below). -/
def leftSchool : OpenTerm Situation :=
  { term := "napuštanjem škole", source := lawSrc "čl. 86 st. 1 tač. 4",
    decidedBy := "the school, under its acts (čl. 86 st. 3), under review of the school board and the courts",
    why := "the law does not say when a pupil has left the school; st. 3 leaves the conditions to the school's acts" }

/-- Law čl. 86 st. 1 t. 5: 'kada izgubi pravo na redovno školovanje'. Added after the comparison. -/
def lostRight : OpenTerm Situation :=
  { term := "kada izgubi pravo na redovno školovanje", source := lawSrc "čl. 86 st. 1 tač. 5",
    decidedBy := "the school, under the law and its acts (čl. 86 st. 3), under review of the school board and the courts",
    why := "the law names cases (čl. 77 st. 7, čl. 84 st. 11) but no closed list; st. 3 leaves the conditions to the school's acts" }

/-- Bylaw čl. 26 st. 1 t. 5: "ако ученик неоправдано изостане са наставе више од 26 часова, престаје му
статус редовног ученика." Conditions: a regular pupil, more than 26 unexcused lessons. Permission: treat
the regular status as ended, with no decision required. -/
def statusEndsOfItself : Norm Situation Conduct :=
  { source := bylawSrc "čl. 26 st. 1 tač. 5",
    scope := fun s => s.regularPupil = true ∧ 26 < s.unexcusedLessons,
    deontic := .permission fun _ c => c.endStatus = true }

/-- Law čl. 86 st. 1 with čl. 83 st. 1–4: regular status is lost only on a ground of čl. 86 st. 1; for
unexcused absence (a graver breach, čl. 83 st. 2 t. 11) that is expulsion (t. 3), imposed "na osnovu
odluke nastavničkog vijeća" by the director's "rješenje o isključenju", open to appeal. Conditions: a
regular pupil. Duty: end the status only on another ground of čl. 86 st. 1 (t. 4 and 5 as open terms) or with
the council's decision and the director's rješenje. -/
def lossOnlyByLaw : Norm Situation Conduct :=
  { source := lawSrc "čl. 86 st. 1",
    scope := fun s => s.regularPupil = true,
    deontic := .duty fun s c =>
      c.endStatus = true → (s.completed = true ∨ s.withdrawn = true ∨ leftSchool.Holds s ∨ lostRight.Holds s ∨
        (s.councilDecision = true ∧ s.directorRjesenje = true)) }

/-- A regular pupil with 27 unexcused lessons who still attends; no expulsion decided. -/
def witness : Situation :=
  { regularPupil := true, unexcusedLessons := 27, councilDecision := false, directorRjesenje := false,
    completed := false, withdrawn := false }

theorem collide (hl : ¬ leftSchool.Holds witness) (hr : ¬ lostRight.Holds witness) :
    Collide statusEndsOfItself lossOnlyByLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl rfl, ⟨⟨true⟩, rfl, ?_⟩⟩
  intro h
  rcases h rfl with h | h | h | h | ⟨h, _⟩
  · cases h
  · cases h
  · exact hl h
  · exact hr h
  · cases h

/-- The pupil has 27 unexcused lessons and still attends; nobody has decided on expulsion. The bylaw lets
the school treat the regular status as ended (čl. 26 st. 1 t. 5); the law lets it end, for absence, only by
the teachers' council's decision and the director's rješenje (čl. 86 st. 1 t. 3, čl. 83 st. 1–4). A bylaw
against its law, neither yielding: genuine. -/
theorem conflict (hl : ¬ leftSchool.Holds witness) (hr : ¬ lostRight.Holds witness) :
    GenuineConflict statusEndsOfItself lossOnlyByLaw :=
  ⟨witness, collide hl hr, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails (hl : ¬ leftSchool.Holds witness) (hr : ¬ lostRight.Holds witness) :
    Prevails lossOnlyByLaw statusEndsOfItself witness :=
  (superior_beats_posterior (a := lossOnlyByLaw) (b := statusEndsOfItself) rfl (by decide)
    (fun h => h) (fun h => h) (collide hl hr).2.1 (collide hl hr).1).2

/-- Control: once the teachers' council has decided and the director has issued the rješenje, ending the
status honours the law too, so there is no collision. -/
theorem no_collision_after_expulsion :
    ¬ Collide statusEndsOfItself lossOnlyByLaw
      { witness with councilDecision := true, directorRjesenje := true } := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => Or.inr (Or.inr (Or.inr (Or.inr ⟨rfl, rfl⟩)))

/-- Control: at 26 unexcused lessons the bylaw's t. 5 does not apply (it needs more than 26). -/
theorem no_collision_at_26 :
    ¬ Collide statusEndsOfItself lossOnlyByLaw { witness with unexcusedLessons := 26 } := by
  intro ⟨h, _, _⟩
  exact absurd h.1.2 (by decide)

end BihLaw.Findings.Bih0303CrossCheck
