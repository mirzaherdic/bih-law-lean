import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1750: a legal person's request for an authorisation encloses a certified list of its insured persons (Uredba o uređenju gradilišta čl. 51 st. 2 tač. b, 65 st. 1 tač. e) vs a party may not be required to obtain public documents on facts in official records (FBiH Zakon o upravnom postupku čl. 158 st. 4, 14)

FBiH Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju ("the decree"; Službene novine Federacije
BiH 25a/22, 42/22, 93/22, 33/24, 59/25; not an official consolidated text); Zakon o upravnom postupku ("ZUP", 2/98, 48/99, 61/22, in the
unofficial consolidation in `corpus/`). Formalized in MH-1274; the shape of BIH-0947 and BIH-1627, here a decree against the law.

* Decree čl. 65 st. (1): "Zahtjev za izdavanje ovlaštenja izvođač podnosi Ministarstvu i prilaže sljedeću dokumentaciju: … e) ovjerena kopija
  liste osiguranih lica za obveznika izdata od strane nadležnog tijela ne starija od 30 dana".
* Decree čl. 51 st. (1): "Zahtjev za izdavanje rješenja o ovlaštenju pravno lice podnosi Ministarstvu." St. (2): "Uz zahtjev za izdavanje
  ovlaštenja prilaže se: … b) ovjerena kopija liste osiguranih lica za obveznika izdana od strane nadležnog tijela ne starija od 30 dana".
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim
  činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The authorisation is an administrative act of the federal Ministry (decree čl. 5 st. 1 tač. e), a body bound by ZUP čl. 1 st. 1.

**The requirement.** Čl. 65 st. (1) names the person who encloses the list: "izvođač podnosi … i prilaže". For a designer the legal person files
the request and the list is one of its enclosures (čl. 51). The expert committee proposes the authorisation only "ukoliko su ispunjeni svi
propisani uslovi" (čl. 67 st. 3; for designers čl. 55 st. 2 in like words), and no clause has the Ministry obtain the list. On the reading **not** taken, that the
list only has to be in the file, both can be met (`apart_if_anyone_may_supply`).

**The official record: who keeps it.** The decree says only "nadležno tijelo". The record is the Tax Administration's:

* insured persons are registered in the "Jedinstveni sistem registracije, kontrole i naplate doprinosa Porezne uprave Federacije Bosne i
  Hercegovine" (Zakon o penzijskom i invalidskom osiguranju, 13/18, 90/21, 19/22, 47/24, 19/25, 6/26, čl. 11 st. 1 tač. d), and "Status
  osiguranika u obaveznom osiguranju stiče se podnošenjem prijave u Jedinstveni sistem koju je podnio obaveznik uplate doprinosa" (čl. 16);
* the health insurance institute takes its data from the database of that system (Zakon o zdravstvenom osiguranju čl. 18 st. 3);
* the certificate "o broju osiguranih lica" is the Tax Administration's (Zakon o reprezentativnosti sindikata i udruženja poslodavaca čl. 11 st.
  1 tač. g);
* the Tax Administration is a federal administration within the Ministry of Finance (Zakon o Poreznoj upravi čl. 4 st. 1), so an
  administrative body.

The law that sets the system up (Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 42/09,
109/12, 86/15, 30/16, 96/21) came into `corpus/` after MH-1274 and confirms it (MH-1541): the database is the "jedinstvena evidencija o svim
obveznicima uplate doprinosa i osiguranim licima" (čl. 3 tač. 3), kept in the Tax Administration (čl. 6 st. 1). The record stays a condition of the federal norm (`officialRecord`; `apart_without_record`), as in the twins. A list issued from it is a public document,
whatever its name (ZUP čl. 169 st. 1 and 3: "uvjerenja, odnosno druge isprave"). A legal person of the other entity, whose insured persons are on
record there, is left outside the federal norm.

**Priority.** A bylaw against a law of the same legal order: the law prevails, and the bylaw is unlawful where it collides
(`law_is_higher`, `unsettled_of_rank_ne`). The ZUP gives way only to a special federal *law* (čl. 2, written as `yields`), and a decree is
none. Decree čl. 56 st. (3) and čl. 68 st. (4) says that the procedure "vodi se po odredbama Zakona o upravnom postupku". That confirms that the
ZUP governs; it does not say that the list of enclosures gives way, as in BIH-0947 (čl. 13 st. 3 there) and unlike BIH-1631, where the act both
bound the body to act in accordance with the ZUP and ordered the call only where it was needed. Read as a clause by which the enclosure
yields, it would settle the pair (`settled_if_reference_yields`).

**An applicant who holds the document** obtains nothing: outside the federal norm (`apart_if_held`). As the document may not be older
than 30 days, that is rare.
-/

namespace BihLaw.Findings.Bih1750

open BihLaw

/-- Which authorisation the legal person asks for. -/
inductive Kind where
  /-- čl. 51 -/
  | designer
  /-- čl. 65 -/
  | contractor
  deriving Repr, DecidableEq

/-- A request of a legal person for an authorisation. -/
structure Request where
  kind : Kind
  /-- the list of insured persons is not enclosed -/
  missing : Bool
  /-- the Tax Administration, or another body bound by the ZUP, has the insured persons on record -/
  officialRecord : Bool
  /-- the applicant already holds a list not older than 30 days -/
  held : Bool
  deriving Repr

/-- What the Ministry does about the missing document. -/
structure Handling where
  /-- requires it of the applicant -/
  requiresOfApplicant : Bool
  /-- obtains it, or the data it shows, itself -/
  obtainsItself : Bool
  deriving Repr

def decreeSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju",
    gazette := "Službene novine Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25", article }

/-- Decree čl. 65 st. 1 tač. e and čl. 51 st. 2 tač. b (quoted above; the same words for contractors and designers). Condition encoded: the list
is missing. Compliant: the Ministry requires it of the applicant. -/
def enclosure : Norm Request Handling :=
  { source := decreeSrc "čl. 65 st. 1 tač. e, čl. 51 st. 2 tač. b"
    enacted := 20250814
    scope := fun q => q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: an administrative body or an institution with public powers keeps an official record of
the facts, the document is not before the Ministry, and the applicant would have to obtain it. Gives way to a special federal law (čl. 2).
Compliant: the Ministry does not require the document of the applicant and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }
    scope := fun q => q.officialRecord = true ∧ q.missing = true ∧ q.held = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

/-- The norms collide on every such request without the document. -/
theorem collide_of (q : Request) (hm : q.missing = true) (hr : q.officialRecord = true) (hh : q.held = false) :
    Collide enclosure exOfficio q :=
  ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ⟨hr, hm, hh⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩

/-- A construction company from Zenica, whose workers are registered with the Tax Administration, asks for an authorisation, encloses no list of
insured persons and has none. -/
def witness : Request :=
  { kind := .contractor, missing := true, officialRecord := true, held := false }

/-- For the witness decree čl. 65 has the Ministry take the list from the company; ZUP čl. 158 st. 4 forbids it to require the list and has it obtain
the data from the Tax Administration. A decree against a law, and neither gives way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => Rank.noConfusion h.2.1)⟩

/-- The law is the higher act: it names the norm to apply, which does not cure the decree. -/
theorem law_is_higher : PrevailsBy .superior exOfficio enclosure :=
  ⟨Or.inl ⟨rfl, by show (0 : Nat) < 1; decide⟩, fun h => Rank.noConfusion h.2.1⟩

/-- The same for a designer (čl. 51). -/
theorem collide_designer : Collide enclosure exOfficio { witness with kind := .designer } :=
  collide_of _ rfl rfl rfl

/-- The enclosure under a reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Request Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading a Ministry that obtains the document itself honours both. -/
theorem apart_if_anyone_may_supply (q : Request) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- The enclosure under another reading **not** taken: the decree's reference to the ZUP makes it give way. -/
def enclosureYielding : Norm Request Handling :=
  { enclosure with yields := fun src => src.act = "Zakon o upravnom postupku" }

/-- Under that reading the ZUP prevails by an express clause and there is no defect. -/
theorem settled_if_reference_yields : Settled exOfficio enclosureYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact Rank.noConfusion h.2.1
    | inr h => exact h.1

/-- Control: facts no administrative body or institution bound by the ZUP has on record. -/
theorem apart_without_record (q : Request) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: an applicant who already holds the document. -/
theorem apart_if_held (q : Request) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

end BihLaw.Findings.Bih1750
