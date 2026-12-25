import BihLaw.Defeasible

/-!
# BIH-2108 (rejected): a request for content that no state institution holds: rejected by a conclusion, or refused by a decision (state Zakon o slobodi pristupa informacijama čl. 26 st. 5 against čl. 26 st. 6 tač. c)

Formalized in MH-1556. Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).

* Čl. 26 st. 5: 'Institucija BiH će zaključkom … odbaciti zahtjev … ako ne posjeduje informaciju i ne može uz razumno uloženi trud utvrditi koja institucija BiH posjeduje
  informaciju, odnosno nema saznanja gdje se informacija nalazi.' Čl. 23 st. 8: the same 'zbog nenadležnosti', where it cannot find 'koja institucija BiH je vlasnik informacije'.
* Čl. 26 st. 6 tač. c: 'Institucija BiH će rješenjem odbiti zahtjev ako … se traži informacija koja se ne smatra informacijom u smislu člana 5. stav (1) tačka c)'.
* Čl. 5: 'Izrazi koji se koriste u ovom zakonu imaju sljedeće značenje: … c) informacija podrazumijeva svaki sadržaj u posjedu institucija BiH, zabilježen u bilo kojoj formi …'.

**The two divide the field.** The finding's case is a request where the institution knows that no institution of BiH holds the content. By čl. 5 tač. c such content is not an 'informacija'.
St. 5 uses that word in the defined sense, and its other words agree: it asks *which* institution holds the information and *where* it is, and st. 8 of čl. 23 rejects for lack of competence,
which supposes that another institution is competent. So st. 5 is for information that some institution holds and nobody can locate, tač. c for content that is no information.
They never govern one request (`not_genuine`), and each keeps its cases (`both_have_cases`).

An institution that cannot find a holder and does not know that there is none proceeds under st. 5: tač. c needs the finding that the content is no information.

**What the rejection rests on**: the defined sense of the word in st. 5. Tač. c itself speaks loosely of an 'informacija koja se ne smatra informacijom', but says so. Read in the
ordinary sense, st. 5 would also cover content nobody holds, the conditions would cross, and nothing in the act would order the two (`conflict_if_ordinary_sense`).
-/

namespace BihLaw.Findings.Bih2108

open BihLaw

/-- Who holds the content asked for, as the institution has established it. -/
inductive Holder where
  | thisInstitution
  /-- another institution of BiH, known or to be found with reasonable effort -/
  | findable
  /-- another institution of BiH, not to be found with reasonable effort -/
  | notFindable
  /-- no institution of BiH -/
  | nobody
  deriving DecidableEq, Repr

/-- A proper request to a state institution. -/
structure Request where
  holder : Holder
  /-- recorded in some form -/
  recorded : Bool
  deriving DecidableEq, Repr

inductive Answer where
  /-- a conclusion (zaključak) rejecting the request -/
  | conclusion
  /-- a decision (rješenje) refusing it -/
  | decision
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- Čl. 5 tač. c: held by an institution of BiH, and recorded. (Content that is held was made, applied or received; nothing turns on it.) -/
def IsInformation (r : Request) : Prop := r.holder ≠ .nobody ∧ r.recorded = true

/-- St. 5's own condition: the institution does not hold it and cannot find which one does. -/
def NotLocated (r : Request) : Prop := r.holder = .notFindable ∨ r.holder = .nobody

/-- Čl. 26 st. 5 with čl. 23 st. 8 (quoted above), 'informacija' in the sense of čl. 5 tač. c. -/
def reject : Norm Request Answer :=
  { source := src "čl. 26 st. 5"
    scope := fun r => NotLocated r ∧ IsInformation r
    deontic := .duty fun _ a => a = .conclusion }

/-- Čl. 26 st. 6 tač. c (quoted above). -/
def refuse : Norm Request Answer :=
  { source := src "čl. 26 st. 6 tač. c"
    scope := fun r => ¬ IsInformation r
    deontic := .duty fun _ a => a = .decision }

/-- **The rejection**: no request falls under both. -/
theorem not_genuine : ¬ GenuineConflict reject refuse :=
  fun ⟨_, h⟩ => h.1.2.1.1 h.1.1.1.2

theorem both_have_cases : reject.applies ⟨.notFindable, true⟩ ∧ refuse.applies ⟨.nobody, true⟩ ∧ refuse.applies ⟨.thisInstitution, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun h => Holder.noConfusion h, rfl⟩,
    Norm.applies_of_no_exceptions rfl (fun h => h.1 rfl), Norm.applies_of_no_exceptions rfl (fun h => Bool.noConfusion h.2)⟩

/-- The reading **not** taken: 'informacija' in st. 5 in its ordinary sense. -/
def rejectOrdinary : Norm Request Answer := { reject with scope := NotLocated }

theorem conflict_if_ordinary_sense : GenuineConflict rejectOrdinary refuse := by
  refine ⟨⟨.nobody, true⟩, ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl (fun h => h.1 rfl),
    fun _ h => Answer.noConfusion (h.1.symm.trans h.2)⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.notFindable, true⟩) (Or.inl rfl) (fun h => h ⟨fun h => Holder.noConfusion h, rfl⟩))
    (not_moreSpecific_of (t := ⟨.thisInstitution, false⟩) (fun h => Bool.noConfusion h.2)
      (fun h => h.elim (fun h => Holder.noConfusion h) (fun h => Holder.noConfusion h)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2108
