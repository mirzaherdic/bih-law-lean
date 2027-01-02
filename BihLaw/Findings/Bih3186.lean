import BihLaw.Defeasible

/-!
# BIH-3186: court president who applies during the first term for a further term in the same post: not invited to the interview (Poslovnik VSTV čl. 49 st. 6 tač. c) vs may be appointed again (Zakon o VSTV čl. 25 st. 2, 27 st. 2, 28 st. 2)

Formalized in MH-2197.

* Poslovnik čl. 49 st. 6: 'Bez obzira na broj bodova ostvaren po kriteriju stručnosti, kandidat neće biti pozvan na razgovor ukoliko je: … c) predsjednik suda ili glavni tužilac, a prijavio se za upražnjenu poziciju za vrijeme
  trajanja prvog mandata na koji je imenovan'. St. 7 frees candidates from the same institution from tač. a and b only.
* Zakon o VSTV čl. 28 st. 2: 'Predsjednik se imenuje na mandat od četiri (4) godine i može biti ponovo imenovan.' Čl. 25 st. 2 and 27 st. 2: the same, with six years.
* Zakon o VSTV čl. 40: 'Nijedna osoba ne može se imenovati na dužnost sudije ili tužioca ukoliko se s njom ne obavi razgovor.' By čl. 4 st. 5 a 'sudija' includes the president of a court. So an appointment includes an interview.

**Which competitions fall in the first term.** Poslovnik čl. 34 st. 2 has a competition cover posts 'za koje je moguće procijeniti da će ostati upražnjene, u pravilu u narednih 12 mjeseci'. The post of a president whose term ends within
the year is advertised while the term runs, and the application falls in it. A competition announced after the term has ended, while the president stays on under čl. 89 of the law, is outside tač. c (`apart_if_applied_after_term`).

**'Upražnjenu poziciju'** is read as any post advertised in a competition, as čl. 33 st. 1 of the rules uses the words; it does not leave out the candidate's own post. Two readings are not taken:
* tač. c means only posts other than the candidate's own, which is not yet vacant: no collision (`apart_if_only_other_posts`);
* the law only says that a second term is not barred and leaves to the Council's rules who is heard and when (čl. 35): no collision (`apart_if_left_to_rules`). Against it: čl. 35 lets the Council regulate the procedure, and tač. c
  excludes a person whatever their results.

An interview of the last two years for a post of the same level is taken over (čl. 49 st. 2). That case is left out of both norms by the situation type: every candidate here has had none.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16, 35 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision
(`unsettled_of_rank_ne`). Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3186

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- The courts whose presidents the three cited articles are about. -/
inductive Court where
  /-- čl. 25: entity supreme courts -/
  | supreme
  /-- čl. 27: district and cantonal courts -/
  | district
  /-- čl. 28: basic and municipal courts -/
  | basic
  deriving DecidableEq, Repr

/-- An application in a competition, by a candidate without an interview for a post of that level in the last two years. -/
structure Application where
  court : Court
  /-- the candidate is the president of a court of that kind -/
  president : Bool
  /-- the post applied for is the one the candidate holds -/
  ownPost : Bool
  /-- the candidate is serving, or has just served, the first term -/
  firstTerm : Bool
  /-- the term was still running on the day of the application -/
  termRunning : Bool
  deriving DecidableEq, Repr

/-- What the Council does with the application. -/
structure Handling where
  interviewed : Bool
  appointed : Bool
  deriving DecidableEq, Repr

/-- Čl. 49 st. 6 tač. c (quoted above). Conditions: a court president; the application was made while the first term was running. Compliant: no interview. -/
def noInterview : Norm Application Handling :=
  { source := rules "čl. 49 st. 6 tač. c"
    scope := fun a => a.president = true ∧ a.firstTerm = true ∧ a.termRunning = true
    deontic := .duty fun _ c => c.interviewed = false }

/-- Čl. 25 st. 2, 27 st. 2 or 28 st. 2, with čl. 40 (quoted above). Conditions: the president of a court of that kind applies for the same post again. Allowed: to interview and appoint the president. -/
def appointedAgain (k : Court) : Norm Application Handling :=
  { source := lawOnCouncil (match k with | .supreme => "čl. 25 st. 2; čl. 40" | .district => "čl. 27 st. 2; čl. 40" | .basic => "čl. 28 st. 2; čl. 40")
    scope := fun a => a.court = k ∧ a.president = true ∧ a.ownPost = true
    deontic := .permission fun _ c => c.interviewed = true ∧ c.appointed = true }

/-- The president applies for a second term in the last year of the first. -/
def lastYear (k : Court) : Application := { court := k, president := true, ownPost := true, firstTerm := true, termRunning := true }

theorem noInterview_applies (k : Court) : noInterview.applies (lastYear k) := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
theorem appointedAgain_applies (k : Court) : (appointedAgain k).applies (lastYear k) := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- Witness: `lastYear`, for each kind of court. The law lets the Council interview and appoint the president for a second term; the rules of procedure forbid the interview without which there is no appointment. -/
theorem conflict_at (k : Court) : GenuineConflict (appointedAgain k) noInterview :=
  ⟨lastYear k, ⟨appointedAgain_applies k, noInterview_applies k, ⟨true, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by cases k <;> decide) (fun h => h) (fun h => h)⟩

/-- The president of a municipal or basic court (term of four years). -/
theorem conflict : GenuineConflict (appointedAgain .basic) noInterview := conflict_at .basic

/-- The law is the norm to apply. -/
theorem law_prevails (k : Court) : Prevails (appointedAgain k) noInterview (lastYear k) :=
  (superior_beats_posterior (a := appointedAgain k) (b := noInterview) rfl (show Rank.Above .law .bylaw by decide) (fun h => h) (fun h => h)
    (appointedAgain_applies k) (noInterview_applies k)).2

/-- Control: an application made after the term has ended is outside tač. c. -/
theorem apart_if_applied_after_term (k : Court) (a : Application) (h : a.termRunning = false) : ¬ Collide (appointedAgain k) noInterview a :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2)

/-- Tač. c on a reading not taken: only posts other than the candidate's own. -/
def noInterviewOtherPosts : Norm Application Handling :=
  { noInterview with scope := fun a => noInterview.scope a ∧ a.ownPost = false }

/-- Control: on that reading nothing collides. -/
theorem apart_if_only_other_posts (k : Court) (a : Application) : ¬ Collide (appointedAgain k) noInterviewOtherPosts a :=
  fun hc => Bool.noConfusion (hc.2.1.1.2.symm.trans hc.1.1.2.2)

/-- The law on the other reading not taken: čl. 35 lets the rules of procedure say who is not heard. -/
def appointedAgainUnderRules (k : Court) : Norm Application Handling :=
  { appointedAgain k with exceptions := [⟨lawOnCouncil "čl. 35", noInterview.scope⟩] }

/-- Control: on that reading nothing collides. -/
theorem apart_if_left_to_rules (k : Court) (a : Application) : ¬ Collide (appointedAgainUnderRules k) noInterview a :=
  fun ⟨h1, h2, _⟩ => h1.2 _ (List.mem_singleton.mpr rfl) h2.1

end BihLaw.Findings.Bih3186
