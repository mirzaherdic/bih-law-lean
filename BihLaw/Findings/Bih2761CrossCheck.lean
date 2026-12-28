import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2761, cross-check: counsel refused the file during the investigation vs a lawyer's access to files held by state bodies

Second formalization, written in MH-2759 from the claim and the articles alone.

Zakon o krivičnom postupku Federacije Bosne i Hercegovine (ZKP), 35/03, in force 1. 8. 2003 (čl. 459):

* čl. 61 st. 1: 'U toku istrage, branitelj ima pravo da razmatra spise i razgleda pribavljene predmete koji idu u korist osumnjičenom. Ovo
  pravo se branitelju može uskratiti ako je riječ o spisima i predmetima čije bi otkrivanje moglo dovesti u opasnost cilj istrage.'
* čl. 61 st. 2: 'Izuzetno od stava (1) ovog člana, tužitelj će istovremeno sa prijedlogom za određivanje pritvora … dostaviti i dokaze bitne
  za procjenu zakonitosti pritvora i radi obavještavanja branitelja.'
* čl. 53 st. 2: 'Za branitelja se može uzeti advokat pod uvjetima koji su propisani Zakonom o advokaturi Federacije Bosne i Hercegovine,
  pravni zastupnici kantonalnih, kao i federalnih institucija (zavoda/kancelarija za pravnu pomoć) koji imaju položen pravosudni ispit …'

Zakon o advokaturi Federacije Bosne i Hercegovine (ZA), 1/25 of 10. 1. 2025, in force on the eighth day (čl. 130), 18. 1. 2025:

* čl. 38 st. 1: 'Advokat ima pravo da, u cilju pružanja pravne pomoći, od državnih, odnosno drugih nadležnih organa, ustanova, privrednih
  društava i drugih organizacija traži i pravovremeno dobije informacije, spise i dokaze koji su u njihovom posjedu ili pod njihovom kontrolom.'
* čl. 38 st. 2: 'Državni, odnosno drugi nadležni organi, ustanove i privredna društva dužna su da, u skladu s ovim zakonom, advokatu omoguće
  pristup informacijama, spisima i dokazima iz stava (1) ovog člana.'
* čl. 4 tač. d: legal aid includes 'zastupanje i odbranu'. Čl. 2 st. 1 tač. a: 'advokat' is a person in the register of the Bar Association.

**Clauses.** 'U skladu s ovim zakonom' points to the ZA itself, which sets no limit on this access; neither law has a clause on the other.

**Priority.** The ZA is later. Whether the ZKP norm is the special one turns on what is compared. Counsel need not be a lawyer: čl. 53 st. 2
also admits the representatives of legal aid offices, whom ZA čl. 38 does not cover. Compared as written, the conditions cross and the later ZA
prevails (`settled_as_written`). Compared for counsel who are lawyers, the refusal is strictly narrower and earlier, the rules point opposite
ways, and the conflict is genuine (`conflict`). No words of either law decide which comparison is right.
-/

namespace BihLaw.Findings.Bih2761CrossCheck

/-- Who asks for the file. -/
inductive Requester where
  /-- 'advokat' (ZA čl. 2 st. 1 tač. a). -/
  | lawyer
  /-- 'pravni zastupnik' of a legal aid office, who may be counsel (ZKP čl. 53 st. 2). -/
  | legalAidOffice
  deriving Repr, DecidableEq

/-- Who holds the file. -/
inductive Holder where
  /-- The prosecutor or the police: the file of the investigation. -/
  | prosecution
  /-- Another state or competent body, institution or company. -/
  | otherBody
  /-- Someone ZA čl. 38 st. 2 does not bind. -/
  | privatePerson
  deriving Repr, DecidableEq

/-- A request for a file or for an object kept as evidence. -/
structure Request where
  requester : Requester
  /-- The requester is counsel of the suspect ('branitelj') and asks as such. -/
  counsel : Bool
  /-- The requester asks in order to give other legal aid. -/
  otherAid : Bool
  holder : Holder
  /-- 'U toku istrage'. -/
  investigation : Bool
  /-- 'koji idu u korist osumnjičenom'. -/
  favourable : Bool
  /-- Evidence relevant to the lawfulness of detention, with a proposal for detention made (ZKP čl. 61 st. 2). -/
  detentionEvidence : Bool
  deriving Repr

/-- What the holder does with the request while the investigation runs. -/
inductive Answer where
  | access
  | refusal
  deriving Repr, DecidableEq

/-- 'u cilju pružanja pravne pomoći': defence is legal aid (ZA čl. 4 tač. d). -/
def Request.forLegalAid (r : Request) : Prop := r.counsel = true ∨ r.otherAid = true

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := article }

def za : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/25", article := "čl. 38 st. 1 and 2" }

/-- The danger to the investigation. -/
def endangers : OpenTerm Request :=
  { term := "čije bi otkrivanje moglo dovesti u opasnost cilj istrage"
    source := zkp "čl. 61 st. 1"
    decidedBy := "the prosecutor who conducts the investigation"
    why := "it is a forecast about one investigation, and the law gives no test for it" }

/-- ZKP čl. 61 st. 2 (quoted above): the evidence on detention is delivered, also to inform counsel. -/
def detentionException : Exception Request :=
  { source := zkp "čl. 61 st. 2", holds := fun r => r.detentionEvidence = true }

/-- ZKP čl. 61 st. 1, second sentence (quoted above). Conditions: counsel asks, during the investigation, for files or objects of the
investigation that are in the suspect's favour ('ovo pravo' is the right of the first sentence) and whose disclosure could endanger its aim.
Allowed: refusal, and access too ('može'). -/
def mayRefuse : Norm Request Answer :=
  { source := zkp "čl. 61 st. 1"
    enacted := 20030801
    scope := fun r => r.counsel = true ∧ r.investigation = true ∧ r.holder = .prosecution ∧ r.favourable = true ∧ endangers.Holds r
    exceptions := [detentionException]
    deontic := .permission fun _ _ => True }

/-- The same permission for counsel who are lawyers: the part that meets ZA čl. 38. -/
def mayRefuseLawyer : Norm Request Answer :=
  { mayRefuse with scope := fun r => r.requester = .lawyer ∧ mayRefuse.scope r }

/-- ZA čl. 38 st. 2 with st. 1 (quoted above). Conditions: a lawyer asks, to give legal aid, for what a state or other competent body, an
institution or a company holds. Compliant: access. -/
def mustGiveAccess : Norm Request Answer :=
  { source := za
    enacted := 20250118
    scope := fun r => r.requester = .lawyer ∧ r.forLegalAid ∧ r.holder ≠ .privatePerson
    deontic := .duty fun _ c => c = .access }

/-- A lawyer who defends a suspect asks the prosecutor, during the investigation, for a witness statement in the suspect's favour. No detention
is proposed. -/
def witness : Request :=
  { requester := .lawyer, counsel := true, otherAid := false, holder := .prosecution, investigation := true, favourable := true
    detentionEvidence := false }

theorem access_applies : mustGiveAccess.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide⟩

theorem not_detention : ∀ e ∈ mayRefuse.exceptions, ¬ e.holds witness := by
  intro e he
  cases he with
  | head => exact Bool.false_ne_true
  | tail _ h => cases h

theorem collision (h : Determined [endangers] witness) : Collide mayRefuse mustGiveAccess witness :=
  ⟨⟨⟨rfl, rfl, rfl, rfl, h _ (List.Mem.head _)⟩, not_detention⟩, access_applies, .refusal, trivial, Answer.noConfusion⟩

/-! ## Compared for counsel who are lawyers -/

/-- Every such refusal concerns a lawyer who asks a state body for a file in order to give legal aid; other requests of lawyers remain. -/
theorem special : PrevailsBy .specialis mayRefuseLawyer mustGiveAccess :=
  ⟨rfl, rfl, fun _ h => ⟨h.1, Or.inl h.2.1, by rw [h.2.2.2.1]; decide⟩,
    { witness with investigation := false }, ⟨rfl, Or.inl rfl, by decide⟩, fun h => Bool.false_ne_true h.2.2.1⟩

theorem later : PrevailsBy .posterior mustGiveAccess mayRefuseLawyer :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness in words: a lawyer defending a suspect asks the prosecutor, during the investigation, for a witness statement in the suspect's
favour, and the prosecutor finds that disclosure could endanger the aim of the investigation. ZKP čl. 61 st. 1 lets the prosecutor refuse. ZA
čl. 38 obliges the prosecutor, a state body that holds the statement, to give the lawyer access. The special rule is the earlier one. -/
theorem conflict (h : Determined [endangers] witness) : GenuineConflict mayRefuseLawyer mustGiveAccess :=
  ⟨witness, ⟨⟨⟨rfl, (collision h).1.1⟩, not_detention⟩, access_applies, .refusal, trivial, Answer.noConfusion⟩,
    unsettled_specialis_posterior special later⟩

/-! ## Compared as written: counsel from a legal aid office is counsel too -/

/-- The witness with counsel from a legal aid office. -/
def officeCounsel : Request := { witness with requester := .legalAidOffice }

theorem not_special (h : endangers.Holds officeCounsel) : ¬ MoreSpecific mayRefuse mustGiveAccess :=
  not_moreSpecific_of (t := officeCounsel) ⟨rfl, rfl, rfl, rfl, h⟩ (fun h => Requester.noConfusion h.1)

/-- If a file asked for by counsel from a legal aid office can ever be such a file, the conditions cross and the later ZA prevails. -/
theorem settled_as_written (h : endangers.Holds officeCounsel) : Settled mustGiveAccess mayRefuse := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special h hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- So, compared as written, there is no genuine conflict. -/
theorem no_conflict_as_written (h : endangers.Holds officeCounsel) : ¬ GenuineConflict mayRefuse mustGiveAccess :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr (settled_as_written h)) hg

/-! ## Controls -/

/-- The evidence on detention (ZKP čl. 61 st. 2) is outside the collision. -/
theorem no_collision_on_detention (r : Request) (h : r.detentionEvidence = true) : ¬ Collide mayRefuse mustGiveAccess r :=
  not_collide_of_defeated_left ⟨detentionException, List.Mem.head _, h⟩

/-- Another reading of 'pravovremeno' (ZA čl. 38 st. 1): access once the indictment is filed (ZKP čl. 61 st. 3) is in time, so the duty does
not ask for access while the investigation runs. Not taken: st. 2 gives no such delay, and the defence needs the file when it asks. -/
def accessLaterEnough : Norm Request Answer :=
  { mustGiveAccess with deontic := .duty fun r c => r.investigation = true ∨ c = .access }

theorem no_collision_if_later_is_timely (r : Request) : ¬ Collide mayRefuse accessLaterEnough r := by
  intro ⟨ha, _, _, _, hn⟩
  exact hn (Or.inl ha.1.2.1)

end BihLaw.Findings.Bih2761CrossCheck
