import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0102: acting member of a bank's management board: only a person with the Agency's prior consent may be appointed (ZoB čl. 66 st. 1; the 90-day acting chair of čl. 65 st. 12) vs the bank must appoint an acting member without consent, with no time limit (Odluka o saglasnostima čl. 8 st. 6)

Zakon o bankama (Službene novine Federacije BiH 27/17, with 22/25 and 59/26 applied in corpus/; čl. 65, 66
and 69 unchanged by both) and the Agency's Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja
saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti
(Službene novine Federacije BiH 90/17, not amended). Formalized in MH-338.

The texts. Law: 'Članom uprave banke može biti imenovano samo lice koje je dobilo prethodnu saglasnost
Agencije za obavlјanje funkcije člana uprave.' (čl. 66 st. 1); 'Na izdavanje prethodne saglasnosti za
obavlјanje funkcije člana uprave na odgovarajući način primjenjuju se odredbe člana 65. ovog zakona.' (st. 2);
'U slučaju da je predsjednik uprave razriješen ili iz drugog razloga spriječen da obavlja funkciju
predsjednika uprave u trajanju dužem od mjesec dana, nadzorni odbor banke može, bez prethodne saglasnosti
Agencije, imenovati novog predsjednika uprave kao vršioca dužnosti najduže na period od 90 dana od dana
imenovanja, pri čemu mora ispunjavati uslove za imenovanje članova uprave propisane ovim zakonom.' (čl. 65
st. 12). Odluka čl. 8 st. 6: 'Ako banka, prilikom razrješenja postojećeg člana uprave nema prijedlog za novog
kandidata, dužna je dostaviti Agenciji odluku kojom se reguliše privremeno preuzimanje poslova člana uprave
koji se razrješava. Banka je dužna, u ovom slučaju, imenovati vršioca dužnosti člana uprave bez saglasnosti
Agencije, a Agenciji dostaviti zahtjev za davanje prethodne saglasnosti za novog kandidata za člana uprave u
roku od 45 dana prije isteka mandata vršioca dužnosti.' For the chair the Odluka repeats the law's 90 days
(čl. 7 st. 17); for members it sets no limit.

Readings decided here (MH-336 left them open).
* An acting appointment is an appointment to the management board within čl. 66 st. 1: čl. 65 st. 12 needs
  an express 'bez prethodne saglasnosti Agencije' to let the supervisory board appoint an acting chair,
  which it would not need if acting appointees fell outside st. 1.
* Čl. 66 st. 2 does not carry čl. 65 st. 12 over to members. St. 2 applies čl. 65 'na izdavanje prethodne
  saglasnosti', to the issuing of consent (čl. 65 st. 2–11: the application, documents, programme, interview,
  grounds for refusal); st. 12 is not about issuing consent but an exception to needing it, and exceptions to
  the consent requirement are written expressly in this law (čl. 65 st. 12 for the chair; čl. 69 st. 7, an
  acting chair or member after the Agency revokes a consent, which is not this case). On this reading the
  Odluka's acting member without consent collides with čl. 66 st. 1 from the day of the appointment
  (`conflict`).
* If st. 2 were read to carry st. 12 over, the law would allow an acting member without consent for up to
  90 days after a dismissal. The Odluka leaves the acting mandate to the bank ('45 dana prije isteka mandata
  vršioca dužnosti', no limit), so an acting member for, say, 180 days is allowed by the Odluka and forbidden
  by the law on that reading too (`conflict_if_carried_over`). Only reading the Odluka's undefined mandate as
  the law's 90 days removes the conflict on that reading (`compatible_if_carried_over_and_limited`).
* Rank: a bylaw against its law, neither yielding: `unsettled_of_rank_ne` (the law prevails, `superior`,
  but that does not settle a conflict).
-/

namespace BihLaw.Findings.Bih0102

/-- A bank in the Federation changing a member of its management board. -/
structure Case where
  /-- The bank dismisses a member of the management board during the chair's mandate (Odluka čl. 8 st. 6,
  'promjena članova uprave u toku trajanja mandata predsjednika uprave'). -/
  memberDismissed : Bool
  /-- The bank has a proposal for a new candidate when it dismisses the member. -/
  candidateProposed : Bool
  deriving Repr

/-- Conduct: whether the bank appoints an acting member, whether that person holds the Agency's consent, and
for how many days the acting mandate runs. -/
structure Conduct where
  appointsActing : Bool
  actingHasConsent : Bool
  actingDays : Nat
  deriving Repr

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- Odluka čl. 8 st. 6: "Ako banka, prilikom razrješenja postojećeg člana uprave nema prijedlog za novog
kandidata, … Banka je dužna, u ovom slučaju, imenovati vršioca dužnosti člana uprave bez saglasnosti
Agencije, a Agenciji dostaviti zahtjev … u roku od 45 dana prije isteka mandata vršioca dužnosti."

Conditions encoded: a member dismissed during the mandate, no proposal for a new candidate. Allowed (and
required): appointing an acting member, without consent, for a mandate the bank sets. -/
def actingWithoutConsent : Norm Case Conduct :=
  { source := odlukaSource "čl. 8 st. 6"
    scope := fun s => s.memberDismissed = true ∧ s.candidateProposed = false
    deontic := .permission fun _ c => c.appointsActing = true }

/-- ZoB čl. 66 st. 1: "Članom uprave banke može biti imenovano samo lice koje je dobilo prethodnu saglasnost
Agencije za obavlјanje funkcije člana uprave."

Conditions encoded: an appointment to the management board (every case). Compliant: an acting member, if
appointed, holds the Agency's consent. -/
def consentOnly : Norm Case Conduct :=
  { source := zobSource "čl. 66 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c.appointsActing = true → c.actingHasConsent = true }

/-- The reading not taken: čl. 66 st. 1 with čl. 65 st. 12 carried over by st. 2: after a dismissal an acting
member may serve without consent for up to 90 days (the conditions for members are not modelled; the witness
does not turn on them). -/
def consentOnlyCarriedOver : Norm Case Conduct :=
  { source := zobSource "čl. 66 st. 1–2, čl. 65 st. 12"
    scope := fun _ => True
    deontic := .duty fun s c => c.appointsActing = true →
      c.actingHasConsent = true ∨ (s.memberDismissed = true ∧ c.actingDays ≤ 90) }

/-- A member dismissed mid-term, no candidate proposed. -/
def witness : Case := { memberDismissed := true, candidateProposed := false }

/-- An acting member without consent, for 180 days. -/
def sixMonths : Conduct := { appointsActing := true, actingHasConsent := false, actingDays := 180 }

theorem collide : Collide actingWithoutConsent consentOnly witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨sixMonths, rfl, fun h => Bool.noConfusion (h rfl)⟩⟩

/-- The witness in words: a bank in the Federation dismisses a member of its management board in the middle
of the chair's mandate and has no candidate to propose. Odluka čl. 8 st. 6 obliges it to appoint an acting
member without the Agency's consent and leaves the length of the acting mandate to the bank, which sets six
months. ZoB čl. 66 st. 1 allows only a person with the Agency's prior consent to be appointed to the
management board, and no provision of the law exempts an acting member appointed after a dismissal. A bylaw
against its law, neither yielding: the conflict is genuine (the law prevails where they collide). -/
theorem conflict : GenuineConflict actingWithoutConsent consentOnly :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the reading not taken the six-month acting member still collides with the law. -/
theorem conflict_if_carried_over : GenuineConflict actingWithoutConsent consentOnlyCarriedOver :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      ⟨sixMonths, rfl, fun h => by
        rcases h rfl with e | ⟨_, e⟩
        · exact Bool.noConfusion e
        · exact absurd e (by decide)⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Odluka read with its acting mandate limited to the law's 90 days. -/
def actingWithoutConsentLimited : Norm Case Conduct :=
  { actingWithoutConsent with
    deontic := .permission fun _ c => c.appointsActing = true ∧ c.actingDays ≤ 90 }

/-- Only on both the carried-over reading of the law and the limited reading of the Odluka is there no
collision. -/
theorem compatible_if_carried_over_and_limited (s : Case) :
    ¬ Collide actingWithoutConsentLimited consentOnlyCarriedOver s := by
  intro ⟨⟨⟨hd, _⟩, _⟩, _, ⟨c, ⟨_, hdays⟩, hn⟩⟩
  exact hn fun _ => Or.inr ⟨hd, hdays⟩

end BihLaw.Findings.Bih0102
