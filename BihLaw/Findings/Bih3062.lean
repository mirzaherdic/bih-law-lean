import BihLaw.Defeasible

/-!
# BIH-3062: residence application filed after the time limit but while the visa or residence still runs, the fine paid: not rejected (state Zakon o strancima čl. 85 st. 2) vs rejected as untimely (rulebook on foreigners čl. 79 st. 1 tač. c)

Formalized in MH-2121.

**The law.** Čl. 82 st. 4, 5: the application is filed at the latest 15 days before the visa, the visa-free stay or the residence runs out (an extension also at the earliest 60 days before). Čl. 85 st. 1 tač. c: it is rejected if it 'je podnesen suprotno rokovima iz člana 82. … st. (4) i (5)'.
St. 2: 'Izuzetno od stava (1) tačke c) ovog člana, zahtjev … neće se odbaciti ako je zahtjev podnesen u roku važenja vize za dugoročni boravak (Viza D), bezviznog režima ili privremenog boravka i ako je stranac platio novčanu kaznu za prekršaj iz člana 135. … stav (6) ovog zakona.'

**The rulebook**, čl. 79 st. 1 tač. c: 'Zahtjev za odobrenje ili produženje privremenog boravka u BiH odbacuje se zaključkom: … c) ako je zahtjev podnesen neblagovremeno'. No exception there or elsewhere in the rulebook.

**Is the saved application 'neblagovremen'?** The rulebook does not define the word and sets no time limit of its own; the law's are the only ones (the rulebook sends to them in čl. 36 st. 4: 'u roku iz člana 82. Zakona').
* *Yes*, by the law's own words: it is filed against the limits of čl. 82, which is why the law needs an exception to save it and a fine for it. On this reading the two collide (`conflict`).
* *No*, if the word is read through the whole law: untimely and not saved by čl. 85 st. 2. Then nothing collides (`no_collision_if_read_through_the_law`). For it: čl. 79 as a whole repeats čl. 85, and st. 2 sends to it. Against it: where čl. 79 depends on an article of the law it names it (st. 2), and tač. c names none.
  No words decide.

**Other grounds.** The law saves the application only from rejection for lateness; an application not filed in person or without biometric data is rejected anyway (čl. 85 st. 1 tač. a, b). `otherGround` keeps those out of the law's ban.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given. The law's rule is the narrower one, which would settle the pair between two laws, not here.
-/

namespace BihLaw.Findings.Bih3062

open BihLaw

/-- An application for approval or extension of temporary residence filed in BiH. -/
structure Application where
  /-- days from filing to the end of the Visa D, the visa-free stay or the residence; `none`: it had already run out -/
  daysLeft : Option Nat
  /-- an extension (čl. 82 st. 5), otherwise a first approval (st. 4) -/
  extension : Bool
  /-- the fine of čl. 135 st. 6 is paid -/
  finePaid : Bool
  /-- a ground of čl. 85 st. 1 tač. a or b: not filed as čl. 82 st. 3 and 6 ask, or biometric data refused -/
  otherGround : Bool
  deriving Repr

/-- What the Service does with the application. -/
inductive Handling where
  | reject
  /-- decides on the merits -/
  | examine
  deriving DecidableEq, Repr

/-- Filed against the limits of čl. 82 st. 4, 5: later than 15 days before the end, or an extension earlier than 60 days before it. -/
def AgainstTheLimits (s : Application) : Prop :=
  match s.daysLeft with
  | none => True
  | some d => d < 15 ∨ (s.extension = true ∧ 60 < d)

/-- Filed while the visa, the visa-free stay or the residence still ran, and the fine paid (čl. 85 st. 2). -/
def Saved (s : Application) : Prop := s.daysLeft.isSome = true ∧ s.finePaid = true

/-- Law čl. 85 st. 2 (quoted above). Conditions: filed against the limits, in the time of validity, the fine paid; no other ground of rejection. Compliant: not rejecting. -/
def notRejected : Norm Application Handling :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 85 st. 2" }
    scope := fun s => AgainstTheLimits s ∧ Saved s ∧ s.otherGround = false
    deontic := .duty fun _ c => c ≠ .reject }

/-- Rulebook čl. 79 st. 1 tač. c (quoted above), 'neblagovremeno' as filed against the limits of the law. Compliant: rejecting. -/
def untimelyRejected : Norm Application Handling :=
  { source := { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
                gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 79 st. 1 tač. c" }
    scope := AgainstTheLimits
    deontic := .duty fun _ c => c = .reject }

/-- An extension asked for ten days before the residence runs out, the fine paid. -/
def tenDaysBefore : Application := { daysLeft := some 10, extension := true, finePaid := true, otherGround := false }

theorem late : AgainstTheLimits tenDaysBefore := Or.inl (by decide)

theorem collide : Collide notRejected untimelyRejected tenDaysBefore :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨late, ⟨rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl late, fun _ h => h.1 h.2⟩

/-- The witness in words: a foreigner asks for an extension in person ten days before the residence runs out, five days after the last day for it, and has paid the fine. The law forbids rejecting the application; the rulebook orders an untimely one rejected. -/
theorem conflict : GenuineConflict notRejected untimelyRejected :=
  ⟨tenDaysBefore, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails notRejected untimelyRejected tenDaysBefore :=
  (superior_beats_posterior (a := notRejected) (b := untimelyRejected) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- The other reading: an application the law saves is not 'neblagovremen' for the rulebook. -/
def untimelyAndNotSaved : Norm Application Handling :=
  { untimelyRejected with exceptions := [{ source := notRejected.source, holds := Saved }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_read_through_the_law : ¬ GenuineConflict notRejected untimelyAndNotSaved :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1.2.1

/-- Control: without the fine, or after the visa or residence ran out, the law saves nothing and both reject. -/
theorem no_collision_if_not_saved (s : Application) (h : ¬ Saved s) : ¬ Collide notRejected untimelyRejected s :=
  fun hc => h hc.1.1.2.1

end BihLaw.Findings.Bih3062
