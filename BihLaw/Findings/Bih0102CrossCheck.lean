import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0102, cross-check (MH-339)

Second formalization, written without reading `BihLaw.Findings.Bih0102` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26, consolidated in the corpus) and
`corpus/fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti/`
(90/17, not amended).

**The texts.**

* Zakon o bankama čl. 66 st. 1: "Članom uprave banke može biti imenovano samo lice koje je dobilo
  prethodnu saglasnost Agencije za obavlјanje funkcije člana uprave." St. 2: "Na izdavanje
  prethodne saglasnosti za obavlјanje funkcije člana uprave na odgovarajući način primjenjuju se
  odredbe člana 65. ovog zakona."
* čl. 65 st. 12: "U slučaju da je predsjednik uprave razriješen ili iz drugog razloga spriječen da
  obavlja funkciju predsjednika uprave u trajanju dužem od mjesec dana, nadzorni odbor banke može,
  bez prethodne saglasnosti Agencije, imenovati novog predsjednika uprave kao vršioca dužnosti
  najduže na period od 90 dana od dana imenovanja, pri čemu mora ispunjavati uslove za imenovanje
  članova uprave propisane ovim zakonom."
* čl. 69 st. 7: where the Agency revokes a member's consent, the supervisory board must within five
  days dismiss the member "i imenovati vršioca dužnosti".
* Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti … (Službene novine
  FBiH 90/17) čl. 8 st. 6: "U slučaju promjena članova uprave u toku trajanja mandata predsjednika
  uprave banke, banka podnosi Agenciji zahtjev za davanje prethodne saglasnosti za novog kandidata
  … Ako banka, prilikom razrješenja postojećeg člana uprave nema prijedlog za novog kandidata, dužna
  je dostaviti Agenciji odluku kojom se reguliše privremeno preuzimanje poslova člana uprave koji se
  razrješava. Banka je dužna, u ovom slučaju, imenovati vršioca dužnosti člana uprave bez
  saglasnosti Agencije, a Agenciji dostaviti zahtjev za davanje prethodne saglasnosti za novog
  kandidata za člana uprave u roku od 45 dana prije isteka mandata vršioca dužnosti."

**The collision.** During the chair's mandate the supervisory board dismisses a member of the
management board; the bank has no proposal for a successor. The Odluka requires (so allows) the
bank to appoint an acting member without the Agency's consent and sets no limit on the acting
mandate: it only ties the consent request to 45 days before that mandate ends. The bank appoints an
acting member, who meets the conditions for members, for 120 days. Čl. 66 st. 1 forbids appointing
a member without prior consent; even if čl. 65 st. 12 is carried over to members by st. 2, it allows
an acting appointment for at most 90 days. A bylaw against its law, no clause either way: genuine
(`conflict`); the law is applied (`law_prevails`).

**Readings.**

* *Is an acting member "imenovan članom uprave"?* Yes: čl. 65 st. 12 needs to say "bez prethodne
  saglasnosti" for an acting chair, which it would not if acting appointments were outside st. 1;
  the same holds for members under čl. 66 st. 1.
* *Does čl. 66 st. 2 carry čl. 65 st. 12 over to members?* St. 2 speaks of the issue of consent
  ("Na izdavanje prethodne saglasnosti"), and st. 12 is a case where no consent is issued, so it may
  well not. The model takes the reading more favourable to the Odluka: st. 12 does apply to members
  (`law66`'s second alternative). The witness (120 days) collides on either reading; on the narrower
  one any acting member without consent collides.
* *Čl. 69 st. 7* (acting member after a revocation of consent) is a different case: the witness's
  member is dismissed by the board, no consent is revoked (`revoked = false`), and čl. 8 st. 6 of
  the Odluka speaks of dismissal ("razrješenja") without a successor. Revocation cases are left out
  of the Odluka's scope here; they are its čl. 10 st. 4, not cited.
* *Who appoints.* Čl. 8 st. 6 says "banka"; management members are appointed by the supervisory
  board (čl. 65 st. 12, čl. 69 st. 7). Not modelled: both norms speak of the same appointment.
-/

namespace BihLaw.Findings.Bih0102CrossCheck

open BihLaw

/-- A vacancy on the management board of a bank with its seat in the Federation. -/
structure Situation where
  /-- a member (not the chair) of the management board is dismissed -/
  memberDismissed : Bool
  /-- the dismissal falls during the chair's mandate ("u toku trajanja mandata predsjednika uprave") -/
  duringChairMandate : Bool
  /-- the bank has no proposal for a new candidate when it dismisses ("nema prijedlog za novog kandidata") -/
  noCandidate : Bool
  /-- the vacancy follows the Agency's revocation of the member's consent (čl. 69 st. 7) -/
  revoked : Bool
  deriving Repr, DecidableEq

/-- An appointment to the vacant seat. -/
structure Conduct where
  /-- a person is appointed to the seat -/
  appoints : Bool
  /-- the appointee holds the Agency's prior consent for the function -/
  consented : Bool
  /-- appointed as acting member ("vršilac dužnosti") -/
  acting : Bool
  /-- the appointment's term, in days -/
  termDays : Nat
  /-- the appointee meets the conditions the law sets for members (čl. 64) -/
  meetsConditions : Bool
  deriving Repr, DecidableEq

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- Zakon o bankama čl. 66 st. 1, with čl. 65 st. 12 carried over by st. 2 (the reading more
favourable to the Odluka). Conditions: an appointment of a member of a bank's management board
("Članom uprave banke može biti imenovano"); every vacancy of the situation type. Lawful: no
appointment, or an appointee with prior consent ("samo lice koje je dobilo prethodnu saglasnost"),
or, when the member was dismissed ("razriješen"), an acting member who meets the members' conditions
for at most 90 days ("bez prethodne saglasnosti … kao vršioca dužnosti najduže na period od 90 dana
… pri čemu mora ispunjavati uslove"). -/
def law66 : Norm Situation Conduct :=
  { source := zob "čl. 66 st. 1–2, čl. 65 st. 12",
    enacted := 20170420,
    scope := fun _ => True,
    deontic := .duty fun s c =>
      c.appoints = false ∨ c.consented = true ∨
        (s.memberDismissed = true ∧ c.acting = true ∧ c.termDays ≤ 90 ∧ c.meetsConditions = true) }

/-- Odluka čl. 8 st. 6. Conditions: a change of a member during the chair's mandate, by dismissal,
with no proposal for a new candidate (and no revocation: that is čl. 10 st. 4). Allowed (indeed
required): appointing an acting member without the Agency's consent ("imenovati vršioca dužnosti
člana uprave bez saglasnosti Agencije"), for whatever term the bank sets (the article sets none). -/
def odluka86 : Norm Situation Conduct :=
  { source := odluka "čl. 8 st. 6",
    enacted := 20171130,
    scope := fun s => s.memberDismissed = true ∧ s.duringChairMandate = true ∧
      s.noCandidate = true ∧ s.revoked = false,
    deontic := .permission fun _ c =>
      c.appoints = true ∧ c.acting = true ∧ c.consented = false }

/-- A member dismissed during the chair's mandate, no candidate, no revocation. -/
def witness : Situation :=
  { memberDismissed := true, duringChairMandate := true, noCandidate := true, revoked := false }

/-- An acting member without consent, meeting the conditions, appointed for 120 days. -/
def acting120 : Conduct :=
  { appoints := true, consented := false, acting := true, termDays := 120, meetsConditions := true }

theorem collide : Collide odluka86 law66 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    acting120, ⟨rfl, rfl, rfl⟩, by decide⟩

/-- Bylaw against law, neither yields. -/
theorem unsettled : ¬ Settled odluka86 law66 ∧ ¬ Settled law66 odluka86 :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A member of a bank's management board is dismissed during the chair's mandate and the bank has
no successor to propose. Čl. 8 st. 6 of the Odluka has the bank appoint an acting member without the
Agency's consent, with no limit on the acting mandate; an acting member appointed so for 120 days
is lawful under the Odluka and unlawful under čl. 66 st. 1 of the Zakon o bankama, which allows an
appointment without prior consent at most for 90 days (čl. 65 st. 12, if it reaches members at
all). -/
theorem conflict : GenuineConflict odluka86 law66 :=
  ⟨witness, collide, unsettled⟩

/-- The law is applied where they collide (*lex superior*): čl. 8 st. 6 is unlawful there. -/
theorem law_prevails : Prevails law66 odluka86 witness := by
  refine ⟨collide.2.1, collide.1, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion (hp.2.1 : Rank.bylaw = Rank.law)
  | posterior => exact Rank.noConfusion (hp.2.1 : Rank.bylaw = Rank.law)
  | express =>
    rcases hp with h | h
    · exact h
    · exact Rank.noConfusion (h.2.2 : Rank.bylaw = Rank.law)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih0102CrossCheck
