import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3946: a claim is never served by e-mail (RS Zakon o parničnom postupku čl. 337 st. 1) vs submissions are always served by e-mail on advocates, companies and others (čl. 337v st. 4)

Formalized in MH-2640. Act: Zakon o parničnom postupku (Službeni glasnik Republike Srpske 58/03 to 29/26; the corpus's consolidation, not an official
one; quoted here in Latin letters). Čl. 337 st. 1 and čl. 337v are both of 27/24 (its čl. 9 and 10).

* Čl. 337 st. 1: 'Pismena se dostavljaju preko pošte, … i putem elektronske pošte, a pismena iz člana 347. ovog zakona se ne mogu dostavljati putem
  elektronske pošte.'
* Čl. 347 st. 1: 'Ako se dostavlja tužba, a tuženi kome se tužba ima dostaviti se ne zatekne …'; st. 3 lets other documents be served in the same way
  if the law says so or the court finds more caution needed.
* Čl. 337v st. 4: 'Putem elektronske pošte se pismena (podnesci) uvijek dostavljaju organima …, privrednim društvima, ustanovama, advokatima, notarima, …
  i svim drugim pravnim i fizičkim licima koji se pismenim putem obrate sudu radi dostave na ovaj način.'
* Čl. 337v st. 3: 'Ako sud utvrdi da dostava putem elektronske pošte nije moguća, pismeno se dostavlja na način propisan odredbama ovog zakona o dostavljanju.'
* Čl. 334 st. 1 names the claim first among the 'podnesci'.

**Do the closing words of čl. 337v st. 4 limit the whole list to those who asked?** Read here: no. 'Koji se … obrate sudu' follows 'svim drugim', so it
describes the others; 'uvijek' would say little if each body had to ask first, and st. 5 (a ruling served on 'podnosiocu zahtjeva') has its use for the
others. This is an inference. The other reading (`ListReading.onlyWhoAsked`) narrows the clash and does not remove it: `conflict_on_every_reading` takes
a defendant who asked and was granted it.

**'Pismena iz člana 347.'**: the claim, whoever the defendant is, or only where čl. 347 itself governs the service (natural persons at home or at work;
legal persons have čl. 349). The witness is a natural person sued on a private debt, so it stands on both. A clash with a company needs the first
(`collision_company`).

**Priority**: one act and one amendment; neither paragraph names the other. The conditions cross: one kind of document and every recipient, against every
submission and some recipients. That the ban is the exception for the document that opens the case is a sensible purpose the law does not state:
`no_conflict_if_ban_is_exception`. Čl. 337v st. 3 speaks of what the court finds not possible, read as a fact, not as a legal bar; with the bar in it the
result is the same control.

Outside the situations: service abroad (čl. 338) and at an agreed address (čl. 337a).
-/

namespace BihLaw.Findings.Bih3946

open BihLaw

inductive Document where
  | claim
  /-- another submission served under čl. 347 st. 3, for more caution -/
  | cautious
  | otherSubmission
  /-- a judgment, a ruling or a summons: no 'podnesak' -/
  | ofTheCourt
  deriving DecidableEq, Repr

structure Service where
  document : Document
  /-- the recipient is of a kind čl. 337v st. 4 names (a body, a company, an institution, an advocate, a notary, …) -/
  named : Bool
  /-- the recipient asked the court in writing for service by e-mail, and the ruling of čl. 337v st. 5 grants it -/
  asked : Bool
  /-- service falls under čl. 347: a natural person, not in a matter of a registered activity (čl. 349 st. 5) -/
  under347 : Bool
  /-- the court found service by e-mail not possible (čl. 337v st. 3) -/
  notPossible : Bool
  deriving DecidableEq, Repr

inductive Channel where
  | email
  /-- post, an authorised legal person or an official of the court -/
  | byHand
  deriving DecidableEq, Repr

inductive ListReading where
  | asWritten
  | onlyWhoAsked
  deriving DecidableEq, Repr

inductive DocReading where
  | everyClaim
  | onlyUnder347
  deriving DecidableEq, Repr

def zpp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26", article }

def ListReading.covers : ListReading → Service → Prop
  | .asWritten, s => s.named = true ∨ s.asked = true
  | .onlyWhoAsked, s => s.asked = true

def DocReading.covers : DocReading → Service → Prop
  | .everyClaim, _ => True
  | .onlyUnder347, s => s.under347 = true

/-- Čl. 337 st. 1, last limb, with čl. 347 (quoted above). Condition encoded: a document of čl. 347. Compliant: any channel but e-mail. -/
def neverByEmail (d : DocReading) : Norm Service Channel :=
  { source := zpp "čl. 337 st. 1"
    scope := fun s => (s.document = .claim ∨ s.document = .cautious) ∧ d.covers s
    deontic := .duty fun _ c => c ≠ .email }

/-- Čl. 337v st. 3 (quoted above): e-mail is not possible, so the other rules on service apply. -/
def emailFails : Exception Service := { source := zpp "čl. 337v st. 3", holds := fun s => s.notPossible = true }

/-- Čl. 337v st. 4 (quoted above). Conditions encoded: a submission ('pismena (podnesci)'); a recipient the paragraph covers. Compliant: e-mail. -/
def alwaysByEmail (l : ListReading) : Norm Service Channel :=
  { source := zpp "čl. 337v st. 4"
    scope := fun s => s.document ≠ .ofTheCourt ∧ l.covers s
    exceptions := [emailFails]
    deontic := .duty fun _ c => c = .email }

/-- A claim against an advocate on a private debt; the advocate asked for service by e-mail and was granted it. -/
def advocateWhoAsked : Service := ⟨.claim, true, true, true, false⟩

theorem unsettled (d : DocReading) (l : ListReading) :
    ¬ Settled (neverByEmail d) (alwaysByEmail l) ∧ ¬ Settled (alwaysByEmail l) (neverByEmail d) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.claim, false, false, true, false⟩) ⟨.inl rfl, by cases d <;> simp [DocReading.covers]⟩
      (by cases l <;> simp [alwaysByEmail, ListReading.covers]))
    (not_moreSpecific_of (t := ⟨.otherSubmission, true, true, true, false⟩)
      ⟨by decide, by cases l <;> simp [ListReading.covers]⟩ (by simp [neverByEmail]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem collide_of_scopes {d : DocReading} {l : ListReading} {s : Service} (h₁ : (neverByEmail d).scope s)
    (h₂ : (alwaysByEmail l).scope s) (h₃ : s.notPossible = false) : Collide (neverByEmail d) (alwaysByEmail l) s :=
  ⟨Norm.applies_of_no_exceptions rfl h₁, ⟨h₂, by simp [alwaysByEmail, emailFails, h₃]⟩, fun _ hc => hc.1 hc.2⟩

/-- Witness: `advocateWhoAsked`. Its document is the claim of čl. 347 and the recipient lives under that article, so e-mail is barred; the claim is a
submission and the recipient is both named in čl. 337v st. 4 and one who asked, so e-mail is ordered. It holds on each reading of both paragraphs. -/
theorem conflict_on_every_reading (d : DocReading) (l : ListReading) : GenuineConflict (neverByEmail d) (alwaysByEmail l) :=
  ⟨advocateWhoAsked,
    collide_of_scopes ⟨.inl rfl, by cases d <;> simp [DocReading.covers, advocateWhoAsked]⟩
      ⟨by decide, by cases l <;> simp [ListReading.covers, advocateWhoAsked]⟩ rfl,
    unsettled d l⟩

/-- The two paragraphs as written, on the same witness. -/
theorem conflict : GenuineConflict (neverByEmail .everyClaim) (alwaysByEmail .asWritten) := conflict_on_every_reading _ _

/-- As written, a claim against a company that never asked collides too. -/
theorem collision_company : GenuineConflictAt (neverByEmail .everyClaim) (alwaysByEmail .asWritten) ⟨.claim, true, false, false, false⟩ :=
  ⟨collide_of_scopes ⟨.inl rfl, trivial⟩ ⟨by decide, .inl rfl⟩ rfl, unsettled _ _⟩

/-- Control: if the list is limited to those who asked, nothing collides for one who did not. -/
theorem no_collision_if_not_asked (d : DocReading) (s : Service) (h : s.asked = false) :
    ¬ Collide (neverByEmail d) (alwaysByEmail .onlyWhoAsked) s := by
  rintro ⟨_, ⟨⟨_, ha⟩, _⟩, _⟩
  exact Bool.noConfusion (h.symm.trans ha)

/-- Control: if e-mail is found not possible (čl. 337v st. 3), nothing collides. -/
theorem no_collision_if_not_possible (d : DocReading) (l : ListReading) (s : Service) (h : s.notPossible = true) :
    ¬ Collide (neverByEmail d) (alwaysByEmail l) s :=
  not_collide_of_defeated_right ⟨emailFails, List.Mem.head _, h⟩

/-- The reading not taken: the ban of čl. 337 st. 1 is an exception of čl. 337v st. 4 (or a case of 'nije moguća' in its st. 3). -/
def alwaysUnlessBarred (d : DocReading) (l : ListReading) : Norm Service Channel :=
  { alwaysByEmail l with exceptions := [emailFails, { source := zpp "čl. 337 st. 1", holds := (neverByEmail d).scope }] }

theorem no_conflict_if_ban_is_exception (d : DocReading) (l : ListReading) :
    ¬ GenuineConflict (neverByEmail d) (alwaysUnlessBarred d l) := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.Mem.tail _ (List.Mem.head _), hg.1.1.1⟩) hg

end BihLaw.Findings.Bih3946
