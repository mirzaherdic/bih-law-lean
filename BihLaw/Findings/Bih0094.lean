import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0094: replacing a supervisory board member whose consent the Agency revoked: the general meeting must appoint a new member at its first, urgently convened session (ZoB čl. 53 st. 4) vs only a person with the Agency's prior consent may be appointed (ZoB čl. 51 st. 1)

Zakon o bankama (Službene novine Federacije BiH 27/17, with 22/25 and 59/26 applied in corpus/; čl. 44, 51,
52 and 53 unchanged by both). Read with the Agency's Odluka o uslovima i postupku za izdavanje i odbijanje
izdavanja saglasnosti … (Službene novine Federacije BiH 90/17). Formalized in MH-338.

The texts. 'Ako Agencija ukine saglasnost za imenovanje člana nadzornog odbora, skupština banke dužna je, na
prvoj narednoj sjednici, koja mora biti hitno sazvana, donijeti odluku o razrješenju člana nadzornog odbora i
imenovanju novog člana.' (čl. 53 st. 4); 'Ukidanje saglasnosti Agencije znači prestanak obavlјanja funkcije
člana nadzornog odbora banke.' (st. 2). 'Članom nadzornog odbora banke može biti imenovano samo lice koje je
dobilo prethodnu saglasnost Agencije za obavlјanje funkcije člana nadzornog odbora.' (čl. 51 st. 1); the
application needs the documents of st. 3 and the bank's own assessment of the candidate (st. 6 tač. b). An
extraordinary general meeting is announced at least 14 days ahead (čl. 44 st. 3). The Odluka: the Agency
decides 'u roku od 30 dana od dana podnošenja urednog odnosno kompletnog zahtjeva' (čl. 6 st. 16), after an
interview (st. 15).

The collision. When the Agency revokes a member's consent and the bank has no candidate who already holds the
Agency's consent, the earliest session the bank can hold (14 days) comes before any consent can be given
(a complete application, the bank's assessment, an interview, up to 30 days). If the session must be held
then, čl. 53 st. 4 obliges the meeting to appoint a new member there and čl. 51 st. 1 forbids appointing
anyone without consent: no conduct honours both.

Modelling choices.
* Open term: 'koja mora biti hitno sazvana'. The law fixes no period. If urgency allows the bank to convene
  the session once a candidate has the Agency's consent, the meeting appoints that candidate and both norms
  are honoured (`compatible_if_waiting_allowed`); the law itself accepts such a gap after a dismissal the bank
  starts (čl. 52 st. 2: the application 'najkasnije 30 dana od dana razrješenja'). The conflict exists only if
  the body enforcing čl. 53 st. 4 determines that a convening which awaits the consent procedure is not
  urgent (`urgency.Holds`, a hypothesis of `conflict`).
* Conduct: whether the convening awaits the consent procedure, and whom the meeting appoints (nobody, a
  candidate with consent, a person without consent). A candidate with consent can be appointed only once the
  Agency has consented: at a session that awaited the procedure, or if such a candidate is at hand anyway
  (`consentedCandidateAtHand`).
* Situation type: the first general meeting after a revocation. Čl. 51 st. 1 governs every appointment; over
  that wider type čl. 53 st. 4 would be strictly narrower and the framework's *lex specialis* would let it
  prevail, i.e. require an appointment without consent. That reading is not taken: čl. 53 st. 4 has no 'bez
  prethodne saglasnosti', and where this law lets a bank appoint without consent it says so (čl. 65 st. 12,
  the acting chair of the management board 'bez prethodne saglasnosti Agencije … najduže na period od 90
  dana'; čl. 69 st. 7, an acting member after the Agency revokes a management board consent). Čl. 53 st. 4
  governs when and what the meeting decides, čl. 51 st. 1 who may be appointed: cumulative rules, neither an
  exception to the other. The situation type therefore holds the post-revocation session only, and both norms
  have the same conditions there (`unsettled_within_act`). The cross-check should weigh this choice.
-/

namespace BihLaw.Findings.Bih0094

/-- The first general meeting of a bank in the Federation after the Agency revoked the consent of a member
of its supervisory board (čl. 53 st. 1, 2). -/
structure Session where
  /-- A candidate who already holds the Agency's prior consent is at hand for a session convened without
  awaiting a consent procedure. -/
  consentedCandidateAtHand : Bool
  deriving Repr

/-- Whom the meeting appoints to the vacant seat. -/
inductive Appointee where
  | nobody
  | withConsent
  | withoutConsent
  deriving Repr, DecidableEq

/-- Conduct: whether the session is convened only after the consent procedure for a new candidate, and the
appointment made at it. -/
structure Conduct where
  awaitsConsent : Bool
  appointee : Appointee
  deriving Repr

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Čl. 53 st. 4. `Holds s`: in `s`, convening the session only after the consent procedure for a new
candidate is not 'hitno'. -/
def urgency : OpenTerm Session :=
  { term := "koja mora biti hitno sazvana"
    source := zobSource "čl. 53 st. 4"
    decidedBy := "Agencija za bankarstvo FBiH in supervision, under review of the courts"
    why := "the law fixes no period; whether awaiting the consent procedure (up to 30 days from a complete application, Odluka 90/17 čl. 6 st. 16) is still urgent is a judgement" }

/-- Čl. 53 st. 4: "Ako Agencija ukine saglasnost za imenovanje člana nadzornog odbora, skupština banke dužna
je, na prvoj narednoj sjednici, koja mora biti hitno sazvana, donijeti odluku o razrješenju člana nadzornog
odbora i imenovanju novog člana."

Conditions encoded: the revocation (the situation type). Compliant: a session convened urgently (awaiting the
consent procedure only where that is still urgent) at which a new member is appointed. -/
def replace : Norm Session Conduct :=
  { source := zobSource "čl. 53 st. 4"
    scope := fun _ => True
    deontic := .duty fun s c => (c.awaitsConsent = true → ¬ urgency.Holds s) ∧ c.appointee ≠ .nobody }

/-- Čl. 51 st. 1: "Članom nadzornog odbora banke može biti imenovano samo lice koje je dobilo prethodnu
saglasnost Agencije za obavlјanje funkcije člana nadzornog odbora."

Conditions encoded: an appointment to the supervisory board (every situation of the type). Compliant: nobody
without consent is appointed; a candidate with consent can only be appointed once the consent exists. -/
def consentOnly : Norm Session Conduct :=
  { source := zobSource "čl. 51 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c.appointee ≠ .withoutConsent ∧
      (c.appointee = .withConsent → c.awaitsConsent = true ∨ s.consentedCandidateAtHand = true) }

/-- The bank has no candidate with consent when the consent is revoked. -/
def witness : Session := { consentedCandidateAtHand := false }

theorem collide (h : urgency.Holds witness) : Collide replace consentOnly witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨hw, hn⟩, ⟨hu, hc⟩⟩
  cases ha : c.awaitsConsent with
  | true => exact hw ha h
  | false =>
    cases hp : c.appointee with
    | nobody => exact hn hp
    | withoutConsent => exact hu hp
    | withConsent =>
      rcases hc hp with e | e
      · rw [ha] at e; exact Bool.noConfusion e
      · exact Bool.noConfusion e

/-- The witness in words: the Agency revokes the consent of a member of a bank's supervisory board on 1 March
(čl. 53 st. 1); his function ends (st. 2). The bank has no candidate holding the Agency's consent. It convenes
the general meeting at once, for 15 March, the earliest date the 14 days' notice allows (čl. 44 st. 3); a
consent for a new candidate needs a complete application, the bank's assessment and an interview, and the
Agency has 30 days to decide (Odluka čl. 6 st. 15–16). If the session could not lawfully wait for that
procedure (the hypothesis), čl. 53 st. 4 obliges the meeting on 15 March to appoint a new member and čl. 51
st. 1 forbids appointing anyone without the Agency's consent. Both provisions are of one act, with the same
conditions in this situation type, and neither says it prevails: the conflict is genuine if 'hitno' is
determined so. -/
theorem conflict (h : urgency.Holds witness) : GenuineConflict replace consentOnly :=
  ⟨witness, collide h,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other determination: if urgency allows the bank to convene the session once a candidate has the
Agency's consent, it appoints that candidate there and both norms are honoured. -/
theorem compatible_if_waiting_allowed (s : Session) (h : ¬ urgency.Holds s) :
    ¬ Collide replace consentOnly s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨true, .withConsent⟩
    ⟨⟨fun _ => h, fun e => Appointee.noConfusion e⟩,
      ⟨fun e => Appointee.noConfusion e, fun _ => Or.inl rfl⟩⟩

end BihLaw.Findings.Bih0094
