import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1749: a natural person's request for an authorisation encloses a residence certificate of the ministry of the interior (Uredba o uređenju gradilišta čl. 49 st. 2 tač. e) vs a party may not be required to obtain public documents on facts in official records (FBiH Zakon o upravnom postupku čl. 158 st. 4, 14)

FBiH Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju ("the decree"; Službene novine Federacije
BiH 25a/22, 42/22, 93/22, 33/24, 59/25; not an official consolidated text); Zakon o upravnom postupku ("ZUP", 2/98, 48/99, 61/22, in the
unofficial consolidation in `corpus/`). Formalized in MH-1274; the shape of BIH-0947 and BIH-1627, here a decree against the law.

* Decree čl. 49 st. (1): "Zahtjev za izdavanje ovlaštenja fizičko lice podnosi Ministarstvu." St. (2): "Uz zahtjev za izdavanje ovlaštenja
  prilaže se: … e) uvjerenje o prebivalištu ne starije od 30 dana, izdato od strane nadležnog ministarstva unutrašnjih poslova, odnosno,
  ukoliko je podnosilac zahtjeva strano fizičko lice dokument ekvivalentan uvjerenju o prebivalištu izdat od strane nadležnog organa."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim
  činjenicama pribavljaju se po službenoj dužnosti." (čl. 14 has the same duty to obtain.)

**Both govern.** The authorisation is an administrative act of the federal Ministry (decree čl. 5 st. 1 tač. e), a body bound by ZUP čl. 1 st. 1.

**The requirement.** The natural person files the request, and the certificate is one of its enclosures. A request without them is incomplete;
the expert committee assesses the documents of čl. 49 and proposes the authorisation only "ukoliko su ispunjeni svi propisani uslovi" (čl. 67
st. 3; čl. 55 st. 2 in like words). The decree has no clause by which the Ministry obtains the certificate. So the Ministry that applies čl. 49 requires it of the applicant.
On the reading **not** taken, that the list only says what the file must hold, both can be met (`apart_if_anyone_may_supply`).

**The official record.** Residence is registered in the Federation by the cantonal ministries of the interior (state Zakon o prebivalištu i
boravištu državljana Bosne i Hercegovine, Službeni glasnik BiH 32/01, 56/08, 58/15, čl. 5 st. 1), and "Svaki nadležni organ … vodi i održava
lokalnu evidenciju o prebivalištu i boravištu državljana" (čl. 11 st. 3). Certificates are issued on the facts in it (čl. 14a st. 1), and
public bodies may ask for the data (čl. 14b st. 1, 2). By ZUP čl. 169 st. 3 such certificates are public documents. A person whose residence
is on record only outside the Federation is left outside the federal norm (`apart_without_record`): whether a body of the other entity or of
the Brčko District counts under ZUP čl. 158 st. 4 is not decided here.

**Priority.** A bylaw against a law of the same legal order: the law prevails, and the bylaw is unlawful where it collides
(`law_is_higher`, `unsettled_of_rank_ne`). The ZUP gives way only to a special federal *law* (čl. 2, written as `yields`), and a decree is
none. Decree čl. 56 st. (3) says that the procedure "vodi se po odredbama Zakona o upravnom postupku". That confirms that the
ZUP governs; it does not say that the list of enclosures gives way, as in BIH-0947 (čl. 13 st. 3 there) and unlike BIH-1631, where the act both
bound the body to act in accordance with the ZUP and ordered the call only where it was needed. Read as a clause by which the enclosure
yields, it would settle the pair (`settled_if_reference_yields`).

**An applicant who holds the document** obtains nothing: outside the federal norm (`apart_if_held`). As the document may not be older
than 30 days, that is rare.
-/

namespace BihLaw.Findings.Bih1749

open BihLaw

/-- A request of a natural person for an authorisation (čl. 49). -/
structure Request where
  /-- the applicant is a foreign natural person, for whom tač. e names another document -/
  foreigner : Bool
  /-- the residence certificate is not enclosed -/
  missing : Bool
  /-- a cantonal ministry of the interior, bound by the ZUP, has the residence on record -/
  officialRecord : Bool
  /-- the applicant already holds a certificate not older than 30 days -/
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

/-- Decree čl. 49 st. 2 tač. e with st. 1 (quoted above). Conditions encoded: the applicant is not a foreigner; the certificate is missing.
Compliant: the Ministry requires it of the applicant. -/
def enclosure : Norm Request Handling :=
  { source := decreeSrc "čl. 49 st. 2 tač. e"
    enacted := 20250814
    scope := fun q => q.foreigner = false ∧ q.missing = true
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
theorem collide_of (q : Request) (hf : q.foreigner = false) (hm : q.missing = true) (hr : q.officialRecord = true)
    (hh : q.held = false) :
    Collide enclosure exOfficio q :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hf, hm⟩, Norm.applies_of_no_exceptions rfl ⟨hr, hm, hh⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩

/-- An architect registered in Sarajevo asks for an authorisation to design, encloses no residence certificate and has none. -/
def witness : Request :=
  { foreigner := false, missing := true, officialRecord := true, held := false }

/-- For the witness decree čl. 49 has the Ministry take the certificate from the applicant; ZUP čl. 158 st. 4 forbids it to require the certificate and
has it obtain the data from the cantonal ministry. A decree against a law, and neither gives way. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide_of witness rfl rfl rfl rfl,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => Rank.noConfusion h.2.1)⟩

/-- The law is the higher act: it names the norm to apply, which does not cure the decree. -/
theorem law_is_higher : PrevailsBy .superior exOfficio enclosure :=
  ⟨Or.inl ⟨rfl, by show (0 : Nat) < 1; decide⟩, fun h => Rank.noConfusion h.2.1⟩

/-- Control: a foreigner encloses another document, which tač. e regulates apart. -/
theorem apart_if_foreigner (q : Request) (h : q.foreigner = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (ha.1.1.symm.trans h)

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

end BihLaw.Findings.Bih1749
