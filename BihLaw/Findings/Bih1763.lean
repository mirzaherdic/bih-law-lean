import BihLaw.Defeasible

/-!
# BIH-1763 (rejected): a request for a document with a secrecy marking: a notice without a decision, or a refusal by a decision (state Zakon o slobodi pristupa informacijama čl. 26 st. 2 tač. d and st. 3 against čl. 26 st. 6 tač. a)

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).

* Čl. 2 st. 2: 'Odredbe ovog zakona ne primjenjuju se na informacije za koje postoji obaveza čuvanja tajnosti, u skladu s posebnim propisima
  kojima se uređuje oblast tajnih podataka.'
* Čl. 26 st. 2 tač. d: 'Institucija BiH ne donosi rješenje po zahtjevu u slučaju … kad obavještava podnosioca zahtjeva da za informaciju
  postoji obaveza zaštite, odnosno čuvanja tajnosti, shodno članu 2. st. (2) i (3) ovog zakona'; st. 3: written notice within eight days, with
  an appeal.
* Čl. 26 st. 6 tač. a: 'Institucija BiH će rješenjem odbiti zahtjev ako … su ispunjeni uslovi propisani u članu 19. st. (4), (6) i (7)'.
* Čl. 19 st. 4 tač. a and b: access may be limited if serious harm to national security and international relations, or to public order, can
  reasonably be expected, 'ako informacija nosi oznaku tajnosti, u skladu sa zakonom ili općim aktom donesenim na osnovu zakona kojim se
  propisuje tajnost podataka'.
* Čl. 20 st. 1: publication in the public interest despite an exception of the act.

Rejected in MH-1277. **The act itself says which one applies.** A document classified under the Zakon o zaštiti tajnih podataka (54/05, 12/09;
ZTP) must be kept secret as long as it is marked (ZTP čl. 11 st. 1, 24 st. 2). That is the case of ZOSPI čl. 2 st. 2, which takes such information
out of the act's provisions, čl. 19 and čl. 26 st. 6 included. What the institution does instead is čl. 26 st. 2 tač. d, written for exactly
this case by its reference to čl. 2 st. 2. So the refusal is defeated wherever the notice is due (`refusal_defeated`), and the two never govern
one request (`not_genuine`).

**Čl. 19 st. 4 tač. a and b keep cases of their own** (`refusal_has_cases`): their words are wider than those of čl. 2 st. 2, a marking under *a* law or
a general act based on a law that prescribes the secrecy of data, not only under the regulations on the field of classified information. An
example of such secrecy outside the ZTP is the official secret of the indirect tax law (čl. 13 st. 7 'čuvaju se kao službena tajna u skladu sa
zakonom'), if the data bear a marking and concern those interests.

**What remains in doubt.** Čl. 28 st. 8 lets the appeals council ask the Ministry of Security, as the authority of ZTP čl. 75, for an opinion on
the information of čl. 19 st. 4 tač. a, and čl. 23 st. 9 sends a request for a document classified under the law on the secrecy of data to its
owner. They suggest that the drafters also had ZTP documents in mind in čl. 19. But both can be followed on the reading taken: the owner
gives the notice, a notice can be appealed to the same council (čl. 26 st. 3, čl. 28 st. 3), and the Ministry can be asked about a marking made
under another act. They do not say that čl. 2 st. 2 is not to be applied. If it did not reach čl. 26 st. 6, the conflict would be genuine
(`conflict_if_not_excluded`): that is what the rejection rests on.
-/

namespace BihLaw.Findings.Bih1763

open BihLaw

/-- Under what the document is marked secret. -/
inductive Marking where
  | none
  /-- under the regulations on classified information (ZTP); the marking stands, so the duty of secrecy does too -/
  | classified
  /-- under another law that prescribes the secrecy of data, or a general act based on it -/
  | otherLaw
  deriving DecidableEq, Repr

/-- A proper request to the state institution that owns the document (čl. 23 st. 1, 3 and 9). -/
structure Request where
  marking : Marking
  /-- The document concerns national security, international relations or public order (čl. 19 st. 4 tač. a, b). -/
  protectedInterest : Bool
  /-- The institution publishes it in the public interest (čl. 20 st. 1). -/
  published : Bool
  deriving DecidableEq, Repr

/-- How the institution answers. -/
inductive Answer where
  /-- a written notice, no decision (čl. 26 st. 2 and 3) -/
  | notice
  /-- a decision refusing the request (čl. 26 st. 6) -/
  | refusal
  /-- a decision giving access (čl. 26 st. 4) -/
  | access
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- The harm of čl. 19 st. 4: a forecast the institution makes. -/
def harm : OpenTerm Request :=
  { term := "ako se može razumno očekivati da bi omogućavanjem pristupa informaciji nastala ozbiljna šteta",
    source := src "čl. 19 st. 4",
    decidedBy := "the institution deciding on the request, under review by the appeals council and the court",
    why := "the act gives no measure of serious harm or of what can reasonably be expected" }

/-- Čl. 2 st. 2: a duty of secrecy under the special regulations on classified information. -/
def excluded : Exception Request :=
  { source := src "čl. 2 st. 2", holds := fun r => r.marking = .classified }

/-- Čl. 26 st. 2 tač. d with st. 3 (quoted above). Condition encoded: the duty of secrecy of čl. 2 st. 2. Čl. 2 st. 2 is no exception to it:
the point refers to it as its own condition. (Its second reference, to a st. 3 that čl. 2 does not have, is empty.) -/
def noticeOnly : Norm Request Answer :=
  { source := src "čl. 26 st. 2 tač. d"
    scope := fun r => r.marking = .classified
    deontic := .duty fun _ a => a = .notice }

/-- Čl. 26 st. 6 tač. a with čl. 19 st. 4 tač. a and b (quoted above). Conditions encoded: a secrecy marking under a law or a general act, one
of the interests, and the expected harm. Exceptions: čl. 20 st. 1 (published in the public interest) and those given. -/
def refuse (es : List (Exception Request)) : Norm Request Answer :=
  { source := src "čl. 26 st. 6 tač. a"
    scope := fun r => r.marking ≠ .none ∧ r.protectedInterest = true ∧ harm.Holds r
    exceptions := { source := src "čl. 20 st. 1", holds := fun r => r.published = true } :: es
    deontic := .duty fun _ a => a = .refusal }

/-- Wherever the notice is due, čl. 2 st. 2 takes the case out of čl. 26 st. 6. -/
theorem refusal_defeated {r : Request} (h : noticeOnly.applies r) : (refuse [excluded]).Defeated r :=
  ⟨excluded, by simp [refuse], h.1⟩

/-- **BIH-1763 is no genuine conflict**: the two never govern one request. -/
theorem not_genuine : ¬ GenuineConflict noticeOnly (refuse [excluded]) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr (refusal_defeated h.1.1)) h

/-- A request for a document marked under another law that prescribes secrecy, not published. -/
def otherSecret : Request := ⟨.otherLaw, true, false⟩

/-- Čl. 26 st. 6 tač. a with čl. 19 st. 4 tač. a and b is not emptied by čl. 2 st. 2. -/
theorem refusal_has_cases (h : harm.Holds otherSecret) : (refuse [excluded]).applies otherSecret := by
  refine ⟨⟨by decide, rfl, h⟩, ?_⟩
  intro e he
  simp only [refuse, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun hp => Bool.noConfusion hp
  · exact fun hc => Marking.noConfusion hc

/-- A request for a document classified under the ZTP on national security, not published. -/
def classifiedDocument : Request := ⟨.classified, true, false⟩

/-- What the rejection rests on: if čl. 2 st. 2 did not reach čl. 26 st. 6, the institution would have to give a notice without a decision and
refuse by a decision, and nothing in the act would order the two. -/
theorem conflict_if_not_excluded (h₁ : harm.Holds classifiedDocument) (h₂ : harm.Holds otherSecret) :
    GenuineConflict noticeOnly (refuse []) := by
  refine ⟨classifiedDocument, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨by decide, rfl, h₁⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [refuse, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun hp => Bool.noConfusion hp
  · intro a ⟨ha, hb⟩
    exact Answer.noConfusion (ha.symm.trans hb)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.classified, false, false⟩) rfl (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := otherSecret) ⟨by decide, rfl, h₂⟩ (fun h => Marking.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1763
