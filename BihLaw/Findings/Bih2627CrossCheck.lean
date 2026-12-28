import BihLaw.Defeasible

/-!
# BIH-2627, cross-check (MH-2760): the Commission's extended time against the 60 days of the administrative procedure law

Written from the articles, before the first module was opened. Days are counted from the day the proper request was handed in (day 0).

* Pravilnik o radu Komisije (Službene novine Federacije BiH 5/24) čl. 13 st. 1: 'Stručno mišljenje Komisija je dužna donijeti najkasnije u roku od 30
  dana, od dana prijema zahtjeva.' St. 2: 'Izuzetno ukoliko je za donošenje stručnog mišljenja potrebno pribaviti dodatne dokaze rok iz stava (1) ovog
  člana može se produžiti najviše za još 30 dana.' St. 5: 'Ukoliko Komisija nakon prikupljenih svih dodatnih informacija u roku iz stava (1) ovog člana
  nije u mogućnosti donijeti stručno mišljenje, produžava se rok za prikupljanje novih činjenica na period od dodatnih 60 dana.'
* Zakon o upravnom postupku (2/98, 48/99, 61/22) čl. 216 st. 2: 'U ostalim slučajevima kad se postupak pokreće povodom zahtjeva stranke … nadležni organ
  je dužan donijeti rješenje i dostaviti ga stranci najkasnije u roku od 60 dana, ako posebnim propisom nije određen kraći rok.'
* The same law čl. 202 st. 4: 'Kad je zakonom ili drugim propisom određeno da je nadležni organ dužan da prije donošenja rješenja pribavi mišljenje
  drugog organa, rješenje se može donijeti samo poslije pribavljenog mišljenja.' St. 5: the opinion is due 'u roku od 15 dana …, ako posebnim propisima
  nije određen drugi rok'; only when that time has passed may the body decide without it.
* Zakon o zaštiti civilnih žrtava rata (60/23) čl. 41 st. 1: the status 'utvrđuje se i na osnovu stručnog mišljenja Komisije'; čl. 5: the rules on
  administrative procedure apply except where that law itself regulates the procedure. It sets no time limit for the decision or the opinion.

**No clause reconciles them.** Čl. 216 st. 2 gives way only to a *shorter* time of a special regulation, and by čl. 2 only a federal *law* may regulate
the procedure otherwise. Čl. 202 st. 5 lets a special regulation set another time for the opinion; it does not lengthen the time for the decision, and
while the other time runs the body may not decide without the opinion. The opinion is evidence on the matter itself, not a preliminary question
(čl. 142), for which the proceedings could be interrupted.

**The weak points**, proved as controls: nothing collides if the Commission does not use its extension beyond day 60 (`honoured_if_early`), so the
conflict is one of permission; nor if the 60 days ran only from the receipt of the opinion (`honoured_if_counted_from_opinion`). For the second,
point 9 of the Uputstvo 6/24 ('po pribavljanju potrebne dokumentacije … pridržavati se rokova') gives some support, but it is a bylaw and
čl. 216 st. 1 counts 'od dana predaje urednog zahtjeva'.
-/

namespace BihLaw.Findings.Bih2627CrossCheck

/-- Whose status is asked for (čl. 10 st. 1 of the law on civilian victims of war). -/
inductive Status where
  /-- Tač. b, a survivor of sexual violence. -/
  | survivor
  /-- Tač. b, a child born of the act. -/
  | child
  /-- Tač. a or c, st. 2: no opinion of the Commission is needed. -/
  | other
  deriving DecidableEq

structure Case where
  status : Status
  /-- Started by the party's proper request, or ex officio in the party's interest. -/
  startedForParty : Bool
  /-- Čl. 216 st. 1: no separate examination is needed and nothing else prevents a decision at once. -/
  decidableAtOnce : Bool
  /-- Čl. 216 st. 4 with 139: the case can be decided in the shortened procedure. -/
  shortened : Bool
  /-- A shorter time for the decision set by a special regulation. -/
  shorterTime : Option Nat
  /-- The day the Commission received the request. -/
  received : Nat
  /-- Pravilnik čl. 13 st. 2: further evidence has to be obtained, and the time was extended. -/
  extendedForEvidence : Bool
  /-- Pravilnik čl. 13 st. 5: with all further information collected in the time of st. 1, the Commission is not able to give the opinion. -/
  unableAfterCollecting : Bool

/-- What happens: the day of the opinion and the day the decision is made and served. -/
structure Course where
  opinion : Nat
  served : Nat

/-- The last day for the opinion: 30 days from receipt, 60 with the extension of st. 2, 90 with that of st. 5. St. 2 and 5 together are not added up;
that reading would only lengthen the time. -/
def lastOpinionDay (s : Case) : Nat :=
  s.received + (if s.unableAfterCollecting then 90 else if s.extendedForEvidence then 60 else 30)

def needsOpinion (s : Case) : Prop := s.status = .survivor ∨ s.status = .child

/-- Pravilnik čl. 13 st. 1, 2 and 5. Conditions: a request for an opinion on one of the two statuses, and a ground of extension. Allowed: an
opinion on any day from receipt to the last day; what the municipal body does then is not its subject. -/
def extension : Norm Case Course where
  source :=
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o radu Komisije za davanje stručnog mišljenja radi utvrđivanja statusa posebne kategorije civilnih žrtava rata"
      gazette := "Službene novine Federacije BiH 5/24", article := "čl. 13 st. 1, 2 i 5" }
  scope := fun s => needsOpinion s ∧ (s.extendedForEvidence = true ∨ s.unableAfterCollecting = true)
  deontic := .permission fun s c => s.received ≤ c.opinion ∧ c.opinion ≤ lastOpinionDay s

/-- Zakon o upravnom postupku čl. 216 st. 2, with čl. 202 st. 4 and 5. Conditions: proceedings on a request or in the party's interest; not a case of
čl. 216 st. 1 or 4; no shorter time set. Required: served by day 60, and after the opinion where one is needed, or without it once the time for it
has passed (čl. 202 st. 5). -/
def decide : Norm Case Course where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 216 st. 2; čl. 202 st. 4 i 5" }
  scope := fun s => s.startedForParty = true ∧ s.decidableAtOnce = false ∧ s.shortened = false ∧ s.shorterTime = none
  deontic := .duty fun s c => c.served ≤ 60 ∧ (needsOpinion s → c.opinion ≤ c.served ∨ lastOpinionDay s < c.served)

/-- A survivor's request reaches the Commission on day 10; it collects all it can in 30 days, cannot give the opinion, and has 60 days more. -/
def witness : Case :=
  { status := .survivor, startedForParty := true, decidableAtOnce := false, shortened := false, shorterTime := none
    received := 10, extendedForEvidence := false, unableAfterCollecting := true }

/-- The same with the extension of st. 2 only: the last day is day 70. -/
def witnessEvidence : Case := { witness with extendedForEvidence := true, unableAfterCollecting := false }

theorem unsettled : ¬ Settled extension decide ∧ ¬ Settled decide extension :=
  unsettled_of_rank_ne (by simp [extension, decide]) (fun h => h) (fun h => h)

/-- The stronger fact behind the conflict: whenever the Commission gives its opinion in its time but after day 60, no day of service is lawful. -/
theorem no_lawful_day (s : Case) (o d : Nat) (hn : needsOpinion s) (hin : o ≤ lastOpinionDay s) (hlate : 60 < o) :
    ¬ (d ≤ 60 ∧ (needsOpinion s → o ≤ d ∨ lastOpinionDay s < d)) := by
  intro ⟨h60, h⟩
  rcases h hn with h | h <;> omega

/-- **BIH-2627.** The witness: request on day 0, received by the Commission on day 10, extended under st. 5; the opinion comes on day 100, as the rulebook
allows, and the decision is served the same day, the earliest čl. 202 st. 4 permits. Čl. 216 st. 2 required it by day 60. -/
theorem conflict : GenuineConflict extension decide := by
  refine ⟨witness, ⟨?_, ?_, ⟨100, 100⟩, ?_, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inr rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩
  · simp [witness, lastOpinionDay]
  · intro h
    have := h.1
    simp at this

/-- The extension of st. 2 alone collides too, on day 70. -/
theorem conflict_evidence : GenuineConflictAt extension decide witnessEvidence := by
  refine ⟨⟨?_, ?_, ⟨70, 70⟩, ?_, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩
  · simp [witnessEvidence, witness, lastOpinionDay]
  · intro h
    have := h.1
    simp at this

/-- Control: an opinion by day 60 can be followed by a decision in time. -/
theorem honoured_if_early (s : Case) (o : Nat) (h : o ≤ 60) :
    ∃ d, d ≤ 60 ∧ (needsOpinion s → o ≤ d ∨ lastOpinionDay s < d) :=
  ⟨60, Nat.le_refl _, fun _ => Or.inl h⟩

/-- Control: were the 60 days counted from the opinion, a lawful day would always exist. Čl. 216 does not count so. -/
theorem honoured_if_counted_from_opinion (o : Nat) : ∃ d, d ≤ o + 60 ∧ o ≤ d :=
  ⟨o, Nat.le_add_right _ _, Nat.le_refl _⟩

end BihLaw.Findings.Bih2627CrossCheck
