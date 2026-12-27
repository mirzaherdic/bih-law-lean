import BihLaw.Defeasible

/-!
# BIH-3912: an extract from the main book of the register: for everyone, without proof of an interest (state Okvirni zakon čl. 4) vs for the subject's representative, a member of its governing body or an authority (RS Zakon o registraciji poslovnih subjekata čl. 2 tač. t, čl. 86 st. 1)

Formalized in MH-2600.

**The state framework law** ("OZ"):
* čl. 4 st. 1 tač. h: 'svako može, bez dokazivanja pravnog interesa, razgledati podatke upisane u Glavnoj knjizi Registra i javne podatke iz Zbirke isprava Registra, te zahtijevati da mu se izda izvod …'; an interest is asked for only for the collection of documents, by law.
* čl. 4 st. 2: 'Ostvarenje prava uvida u podatke Glavne knjige Registra, koja se vodi u elektronskom obliku, te davanje izvoda iz nje, dužan je omogućiti svaki registarski sud …'
* čl. 3 tač. l: an extract is a certified document 'koja se izdaje na zahtjev zainteresiranog lica' with the data asked for. Beside 'svako … bez dokazivanja pravnog interesa' this means whoever asks.

**The RS registration law** ("Reg"):
* čl. 2 tač. t: 'izvod iz Registra je javna isprava …, koja se izdaje na zahtjev lica ovlašćenog za zastupanje subjekta upisa, odnosno člana organa upravljanja subjekta upisa, odnosno nadležnog organa na propisan način'.
* čl. 86 st. 1: on the request of the same three the court 'dužan je izdati izvod iz Registra. Uvjerenje, odnosno potvrdu o činjenicama upisanim u Registar sud izdaje na pismeni zahtjev zainteresovanog lica'.
* čl. 2 tač. s: 'zainteresovano lice je fizičko ili pravno lice koje ima pravni interes …'. Čl. 2 tač. u: the confirmation ('potvrda') holds a single current datum; tač. ć: the certificate ('uvjerenje') holds data no longer valid.
* čl. 3 tač. e: the data of the main book are open to all without proof of an interest. That is access to the data, not a document.

**Is Reg a limit?** It has no 'only'. But it defines the extract by who may ask for it, and čl. 86 st. 1 sets a different document beside it for others. FBiH has the same sentence (ZR čl. 78 st. 2) and, before it, one that gives the extract to everyone (st. 1); Reg has no such sentence.
If the list only names those to whom the court is bound, nothing collides (`no_collision_if_list_not_closed`).

**Is the confirmation the state law's extract under another name?** For a person without a legal interest it makes no difference: Reg gives that person no document at all (`conflict_if_confirmation_counts`). With an interest it would (`no_collision_if_confirmation_counts`).

**Priority.** Two legal orders; neither law yields.
-/

namespace BihLaw.Findings.Bih3912

open BihLaw

inductive Applicant where
  | representative
  | governingBodyMember
  | authority
  | anyoneElse
  deriving DecidableEq, Repr

/-- A request to an RS registration court for a document on the current data of a business subject in the main book. -/
structure Request where
  applicant : Applicant
  /-- the applicant has a legal interest (Reg čl. 2 tač. s) -/
  legalInterest : Bool
  deriving Repr

/-- What the court issues. -/
inductive Issued where
  | extract
  /-- 'potvrda', 'uvjerenje' -/
  | confirmation
  | nothing
  deriving DecidableEq, Repr

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 42/04", article }

/-- OZ čl. 4 st. 1 tač. h (quoted above). No condition on the applicant. Allowed: that the extract is issued to whoever asks. -/
def everyone : Norm Request Issued :=
  { source := oz "čl. 4 st. 1 tač. h"
    scope := fun _ => True
    deontic := .permission fun _ d => d = .extract }

/-- OZ čl. 4 st. 2 (quoted above): the same as the duty of every registration court. -/
def courtMustIssue : Norm Request Issued :=
  { source := oz "čl. 4 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ d => d = .extract }

/-- Reg čl. 86 st. 1 with čl. 2 tač. t and s (quoted above). Every request. Compliant: an extract for the three; for others no extract, and a confirmation only if they have a legal interest. -/
def threeApplicants : Norm Request Issued :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
                gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26", article := "čl. 2 tač. t, čl. 86 st. 1" }
    scope := fun _ => True
    deontic := .duty fun s d =>
      (s.applicant ≠ .anyoneElse → d = .extract) ∧
      (s.applicant = .anyoneElse → d ≠ .extract ∧ (d = .confirmation → s.legalInterest = true)) }

/-- Someone who thinks of dealing with the company and has no legal interest yet. -/
def witness : Request := ⟨.anyoneElse, false⟩

/-- Witness: a person who thinks of doing business with a company asks an RS registration court for an extract with its current data. OZ lets everyone have it; under Reg only the company's representative, a member of its governing body or an authority gets one. -/
theorem conflict : GenuineConflict everyone threeApplicants :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, .extract, rfl, fun h => (h.2 rfl).1 rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for the court, which OZ čl. 4 st. 2 binds to issue the extract. -/
theorem conflict_for_the_court : GenuineConflict courtMustIssue threeApplicants :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, fun _ h => (h.2.2 rfl).1 h.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- OZ čl. 4 st. 2 met also by a confirmation, taken as an extract under another name. -/
def confirmationCounts : Norm Request Issued :=
  { courtMustIssue with deontic := .duty fun _ d => d = .extract ∨ d = .confirmation }

/-- Without a legal interest the collision stays. -/
theorem conflict_if_confirmation_counts : GenuineConflict confirmationCounts threeApplicants :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => h.1.elim (h.2.2 rfl).1 (fun hc => Bool.noConfusion ((h.2.2 rfl).2 hc))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With a legal interest, on that reading, the confirmation meets both laws. -/
theorem no_collision_if_confirmation_counts (s : Request) (ha : s.applicant = .anyoneElse) (hi : s.legalInterest = true) :
    ¬ Collide confirmationCounts threeApplicants s :=
  fun h => h.2.2 .confirmation ⟨Or.inr rfl, fun hn => absurd ha hn, fun _ => ⟨fun e => Issued.noConfusion e, fun _ => hi⟩⟩

/-- The three applicants of Reg: both laws give the extract. -/
theorem no_collision_for_the_three (s : Request) (h : s.applicant ≠ .anyoneElse) : ¬ Collide courtMustIssue threeApplicants s :=
  fun hc => hc.2.2 .extract ⟨rfl, fun _ => rfl, fun e => absurd e h⟩

/-- Reg read as binding the court towards the three and saying nothing on an extract for others. -/
def listNotClosed : Norm Request Issued :=
  { threeApplicants with deontic := .duty fun s d => s.applicant ≠ .anyoneElse → d = .extract }

theorem no_collision_if_list_not_closed (s : Request) : ¬ Collide courtMustIssue listNotClosed s :=
  fun h => h.2.2 .extract ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3912
