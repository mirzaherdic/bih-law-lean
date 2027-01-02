import BihLaw.Defects

/-!
# BIH-2757 (rejected): request for temporary cessation 30 days ahead for a sudden impediment (FBiH Zakon o advokaturi čl. 45 st. 2)

Formalized in MH-1979 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

**The text.**
* Čl. 45 st. 1: 'Advokat ima pravo na privremeni prestanak prava na obavljanje advokature za vrijeme trajanja sljedećih razloga: a) radi stručnog usavršavanja ili drugih opravdanih razloga i za vrijeme privremene
  spriječenosti, dok traju ti razlozi; b) za vrijeme privremene spriječenosti uslijed bolesti, porodiljnog odsustva, odsustva za skrb djeteta i drugih članova porodice.'
* Čl. 45 st. 2: 'Advokat je dužan najkasnije 30 dana prije početka korištenja prava iz stava (1) tačka a) ovog člana i u roku od 30 dana od nastanka privremene spriječenosti iz stava (1) tačka b) ovog člana, dostaviti
  regionalnoj komori obrazložen zahtjev …'

**The reading taken** (`not_impossible`): for item a) the period runs to the beginning of the *use of the right*, which the lawyer chooses, not to the beginning of the impediment. The same paragraph counts from the impediment
('od nastanka privremene spriječenosti') where it means it, in item b). Who is struck by a flood applies at once and uses the right from the 31st day; who is prevented for a shorter time does not use it and owes no request.
The first 30 days without the right cost nothing by themselves: čl. 42 st. 1 tač. j ends the right only after more than six months without practice.

**The reading not taken** (`impossible_if_use_begins_with_impediment`): the right is used from the first day of the impediment. Only then is every request late.
-/

namespace BihLaw.Findings.Bih2757

open BihLaw

/-- A sudden impediment outside item b), not known before the day it begins. -/
structure Impediment where
  /-- Day on which it begins. -/
  begins : Nat
  /-- Days it lasts. -/
  lasts : Nat
  deriving DecidableEq, Repr

/-- What the lawyer does: when the request is filed and from which day the right is used (`none`: not at all). -/
structure Conduct where
  request : Nat
  useFrom : Option Nat
  deriving DecidableEq, Repr

inductive Start where
  /-- The lawyer chooses the day from which the right is used. -/
  | chosen
  /-- The right is used from the first day of the impediment. -/
  | withImpediment
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 45 st. 2, first case (quoted above). A request cannot name an impediment before it begins; the right lasts only while the reason lasts (st. 1 tač. a); between request and use lie at least 30 days. -/
def request (r : Start) : Norm Impediment Conduct :=
  { source := src "čl. 45 st. 2"
    scope := fun _ => True
    deontic := .duty fun s c =>
      (∀ d, c.useFrom = some d → s.begins ≤ c.request ∧ c.request + 30 ≤ d ∧ d < s.begins + s.lasts) ∧
      (r = .withImpediment → c.useFrom = some s.begins) }

/-- The rejection: whatever the impediment, some conduct keeps the duty. -/
theorem not_impossible : ¬ ImpossibleDuty (request .chosen) :=
  not_impossibleDuty_of_meetable rfl fun _ _ =>
    ⟨{ request := 0, useFrom := none }, fun _ h => Option.noConfusion h, fun h => Start.noConfusion h⟩

/-- And not only by leaving the right unused: whoever is prevented for more than 30 days applies at once and uses it from the 31st day. -/
theorem right_can_be_used (s : Impediment) (h : 30 < s.lasts) :
    ∃ r, ∀ d, d = s.begins + 30 → s.begins ≤ r ∧ r + 30 ≤ d ∧ d < s.begins + s.lasts :=
  ⟨s.begins, fun d hd => by omega⟩

/-- The reading not taken: if the right is used from the first day of the impediment, no request is in time. -/
theorem impossible_if_use_begins_with_impediment : ImpossibleDuty (request .withImpediment) := by
  refine (impossibleDuty_iff rfl).2 ⟨{ begins := 152, lasts := 42 }, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h, hu⟩
  have h := h _ (hu rfl)
  simp only at h
  omega

end BihLaw.Findings.Bih2757
