import BihLaw.Defeasible

/-!
# BIH-3051: lecturers at seminars, exhibitors at fairs and competitors at sports events working in BiH up to 90 days: without a certificate of registration of work (state Zakon o strancima čl. 77 st. 1, 3) vs only after obtaining it (rulebook čl. 50 st. 1, 6)

Formalized in MH-2119.

**The law**, čl. 77 st. 1: 'Stranci koji u BiH borave na osnovu viznog, bezviznog ili prethodno odobrenog privremenog boravka mogu raditi u BiH bez radne dozvole do 90 dana u godini dana ako obavljaju poslove kao: …', items a) to m). St. 3: 'Stranci iz stava (1) ovog člana, izuzev stranaca iz stava (1)
tač. h), i) i l) ovog člana, mogu raditi u BiH bez radne dozvole, uz prethodno pribavljenu potvrdu o prijavi rada.' H) are lecturers at organised professional meetings and seminars, i) participants in fairs and exhibitions where their employer exhibits, l) participants in sports events and competitions.

**The rulebook**, čl. 50 st. 1: 'Stranac iz člana 77. stav (1) Zakona može raditi u BiH bez radne dozvole, na osnovu prethodno pribavljene potvrde o prijavi rada …, do 90 dana u godini dana.' St. 6: the foreigner of st. 1 'dužan je prije početka rada pribaviti potvrdu o prijavi rada. Stranac ne može početi raditi
u BiH prije nego mu je izdata potvrda o prijavi rada.' No exception; čl. 58 and 59 list the documents for the certificate of the groups h) and i).

**The doubt: what does 'izuzev' take the three groups out of?** Out of the certificate, or out of the work without a work permit? Not the second: st. 1 itself gives all its groups, these three included, work without a permit for 90 days; the only thing st. 3 adds is the certificate. Read the other way, items h), i) and
l) of st. 1 would be empty. The fine for working without the certificate is likewise only for a breach 'članu 77. … st. (3) i (5)' (čl. 135 st. 1 tač. g), which does not bind them. `no_collision_if_excluded_from_work` is the control.

**Other provisions.** Čl. 77 st. 7 binds the employer, and čl. 96 st. 1 tač. j (residence cancelled for work 'bez izdate potvrde o prijavi rada') presupposes that one is needed; neither says who needs it. The Ministry may regulate the look of the certificate and the 'postupanje prilikom izdavanja' (čl. 104 st. 1), not
widen the circle of those who need it.

**Priority.** A bylaw against its law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih3051

open BihLaw

/-- The items of čl. 77 st. 1. -/
inductive Job where
  | a | b | c | d | e | f | g
  /-- lecturers at organised professional meetings and seminars -/
  | h
  /-- participants in fairs or exhibitions at which their employer exhibits -/
  | i
  | j | k
  /-- participants in sports events and competitions -/
  | l
  | m
  deriving DecidableEq, Repr

/-- 'izuzev stranaca iz stava (1) tač. h), i) i l)'. -/
def Job.named : Job → Bool
  | .h | .i | .l => true
  | _ => false

/-- A foreigner who is to work in BiH. -/
structure Worker where
  /-- the kind of work, if it is one of čl. 77 st. 1 -/
  job : Option Job
  /-- stays on a visa, visa-free or on temporary residence approved before -/
  lawfulStay : Bool
  /-- days of such work in the year, this work included -/
  days : Nat
  deriving Repr

/-- What the foreigner does. -/
inductive Conduct where
  | notWorking
  | worksWithCertificate
  | worksWithoutCertificate
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 50 st. 1, 6" }

/-- The conditions of čl. 77 st. 1, which čl. 50 st. 1 of the rulebook repeats. -/
def FirstParagraph (s : Worker) : Prop := (∃ w, s.job = some w) ∧ s.lawfulStay = true ∧ s.days ≤ 90

/-- Law čl. 77 st. 3: the groups it does not name need the certificate first. -/
def certificateNeeded : Exception Worker :=
  { source := law "čl. 77 st. 3"
    holds := fun s => ∃ w, s.job = some w ∧ w.named = false }

/-- Law čl. 77 st. 1 (quoted above): work without further conditions; st. 3 takes out those who need the certificate. -/
def mayWork : Norm Worker Conduct :=
  { source := law "čl. 77 st. 1, 3"
    scope := FirstParagraph
    exceptions := [certificateNeeded]
    deontic := .permission fun _ c => c = .worksWithCertificate ∨ c = .worksWithoutCertificate }

/-- Rulebook čl. 50 st. 1 and 6 (quoted above): no foreigner of čl. 77 st. 1 works before the certificate is issued. -/
def certificateFirst : Norm Worker Conduct :=
  { source := rulebook
    scope := FirstParagraph
    deontic := .duty fun _ c => c ≠ .worksWithoutCertificate }

/-- A foreigner who stays in BiH lawfully and works two days in the year in the kind of work `w`. -/
def worker (w : Job) : Worker := { job := some w, lawfulStay := true, days := 2 }

theorem collide (w : Job) (hk : w.named = true) : Collide mayWork certificateFirst (worker w) := by
  refine ⟨⟨⟨⟨w, rfl⟩, rfl, by show 2 ≤ 90; decide⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨w, rfl⟩, rfl, by show 2 ≤ 90; decide⟩,
    .worksWithoutCertificate, Or.inr rfl, fun h => h rfl⟩
  intro e he
  rw [List.mem_singleton.1 he]
  intro ⟨w', hk', hn⟩
  cases hk'
  exact Bool.noConfusion (hk.symm.trans hn)

/-- In each of the three groups. -/
theorem conflict_each (w : Job) (hk : w.named = true) : GenuineConflictAt mayWork certificateFirst (worker w) :=
  ⟨collide w hk, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A professor from abroad lectures for two days at a professional seminar in Sarajevo and has no certificate. The law lets them work: they are in item h), and st. 3 asks the certificate of the others. The rulebook forbids them to begin. -/
theorem conflict : GenuineConflict mayWork certificateFirst :=
  ⟨worker .h, conflict_each .h rfl⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails mayWork certificateFirst (worker .h) :=
  (superior_beats_posterior (a := mayWork) (b := certificateFirst) rfl (by decide) (fun h => h) (fun h => h)
    (collide .h rfl).1 (collide .h rfl).2.1).2

/-- Control: for the other groups of st. 1 the law asks for the certificate too, and nothing collides. -/
theorem no_collision_for_the_others (s : Worker) (w : Job) (hj : s.job = some w) (hk : w.named = false) :
    ¬ Collide mayWork certificateFirst s :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) ⟨w, hj, hk⟩

/-- The reading not taken: 'izuzev' takes the three groups out of the work without a work permit. -/
def mayWorkIfNotNamed : Norm Worker Conduct :=
  { mayWork with
    exceptions := [certificateNeeded, { source := law "čl. 77 st. 3", holds := fun s => ∃ w, s.job = some w ∧ w.named = true }] }

/-- Control: on that reading nothing collides, and st. 1 by itself lets nobody work: its items h), i) and l) are empty. -/
theorem no_collision_if_excluded_from_work (s : Worker) : ¬ mayWorkIfNotNamed.applies s := by
  intro ⟨⟨⟨w, hk⟩, _⟩, hall⟩
  cases hn : w.named with
  | false => exact hall _ (List.mem_cons_self _ _) ⟨w, hk, hn⟩
  | true => exact hall _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ⟨w, hk, hn⟩

end BihLaw.Findings.Bih3051
