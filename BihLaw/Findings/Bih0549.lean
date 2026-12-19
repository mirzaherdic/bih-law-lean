import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0549 (rejected): the revision exemption (čl. 93 st. 2) and the revision report among the enclosures of a building-permit request (čl. 109 st. 2 tač. e)

Unsko-sanski kanton, Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni
tekst, 8/26):

* čl. 93 st. 2: "Reviziji projekta podliježu svi glavni, odnosno izvedbeni projekti stambenih i stambeno-poslovnih
  objekata, javnih objekata, poslovnih i privrednih objekata, kao i projekti za koje odobrenje za građenje izdaje
  Ministarstvo, osim stambenih i stambeno poslovnih objekata razvijene bruto površine do 300 m2 i jednostavnih
  poljoprivrednih objekata razvijene bruto površine do 400 m2, te privrednih objekata razvijene bruto površine do
  600 m2."
* čl. 109 st. 2: "Uz zahtjev u papirnoj i/ili elektronskoj formi za izdavanje odobrenja za građenje prilaže se: …
  e) pisani izvještaj o obavljenoj reviziji glavnog projekta,"
* čl. 106 st. 1: building may start "samo na osnovu pravosnažnog odobrenja za građenje …, osim u slučajevima iz
  člana 107."; čl. 110 st. 4–5: an incomplete request is completed on notice or refused.

**The collision.** A family house of 250 m² needs a building permit (čl. 107 st. 1 tač. a exempts only up to
200 m²). Its main design is exempt from revision by čl. 93 st. 2, so the investor may proceed on an unrevised design;
read literally, tač. e asks every permit request to enclose the report on a revision performed, which such a design
does not have (`collide`).

**The reading taken.** Tač. e speaks only of requests for a building permit, and the collision can arise only
there, so the situations are those requests (the restriction is in the situation type and applies to both norms
alike, `docs/method.md`). Among them the exemption of čl. 93 st. 2 is strictly narrower than the list of
enclosures: it governs the requests for the residential buildings up to 300 m², the simple agricultural buildings up
to 400 m² and the commercial ("privredni") buildings up to 600 m², and tač. e every request. Both are provisions of
one act, rank and legal order with no clause on priority, so *lex specialis* settles the pair for the exemption
(`settled`, `not_genuine`): tač. e asks for the report where čl. 93 st. 2 subjects the design to revision. The text
supports the reading: the report is one "o obavljenoj reviziji", which presupposes a revision the law requires, and
the same act limits its neighbours expressly ("u slučajevima kada je potrebna", tač. f; "kada je ona potrebna",
čl. 142 st. 3 tač. g, the same report for reconstruction). Read as a mere absence of a duty to revise (no norm
of conduct at all), the exemption could collide with nothing, so the rejection holds on that reading too.

Not modelled: the Ministry's projects of čl. 93 st. 2 (the exemption's "osim" is read, as written, by kind and
area only), the area limits of čl. 107 (they decide whether a permit is needed, not what its request encloses).
-/

namespace BihLaw.Findings.Bih0549

open BihLaw

/-- The kinds of building čl. 93 st. 2 distinguishes in its exemption. -/
inductive Kind where
  /-- "stambenih i stambeno poslovnih objekata" -/
  | residential
  /-- "jednostavnih poljoprivrednih objekata" -/
  | simpleAgricultural
  /-- "privrednih objekata" -/
  | commercial
  /-- any other building (public, business, …) -/
  | other
  deriving DecidableEq

/-- A request for a building permit (čl. 109 st. 1) and the building its main design is for. -/
structure Request where
  kind : Kind
  /-- "razvijene bruto površine", in m² -/
  grossArea : Nat

/-- The investor's course: whether the main design is revised, and whether the revision report is enclosed. -/
structure Course where
  revised : Bool
  reportEnclosed : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 93 st. 2, the exemption: "osim stambenih i stambeno poslovnih objekata razvijene bruto površine do 300 m2
i jednostavnih poljoprivrednih objekata razvijene bruto površine do 400 m2, te privrednih objekata razvijene bruto
površine do 600 m2".

Conditions encoded: the kind and the area ("do" read inclusively). Allows: proceeding on an unrevised design. -/
def exemption : Norm Request Course :=
  { source := src "čl. 93 st. 2",
    scope := fun r =>
      (r.kind = .residential ∧ r.grossArea ≤ 300) ∨ (r.kind = .simpleAgricultural ∧ r.grossArea ≤ 400) ∨
        (r.kind = .commercial ∧ r.grossArea ≤ 600),
    deontic := .permission fun _ c => c.revised = false }

/-- čl. 109 st. 2 tač. e, read literally: "Uz zahtjev … za izdavanje odobrenja za građenje prilaže se: … e) pisani
izvještaj o obavljenoj reviziji glavnog projekta".

Conditions encoded: a request for a building permit (the situation type). Compliant: the report on a revision
performed is enclosed, so the design was revised. -/
def enclosure : Norm Request Course :=
  { source := src "čl. 109 st. 2 tač. e",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.reportEnclosed = true ∧ c.revised = true }

/-- A family house of 250 m². -/
def house250 : Request := { kind := .residential, grossArea := 250 }

/-- A residential building of 400 m², whose design is revised. -/
def house400 : Request := { kind := .residential, grossArea := 400 }

/-- The raw collision: the exemption allows the unrevised design, tač. e read literally asks for its report. -/
theorem collide : Collide exemption enclosure house250 :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, by decide⟩), Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ revised := false, reportEnclosed := false }, rfl, fun ⟨h, _⟩ => Bool.noConfusion h⟩⟩

/-- Among building-permit requests the exemption is strictly narrower than the list of enclosures. -/
theorem exemption_moreSpecific : MoreSpecific exemption enclosure := by
  refine ⟨fun _ _ => trivial, house400, trivial, ?_⟩
  intro h
  rcases h with ⟨_, h⟩ | ⟨h, _⟩ | ⟨h, _⟩
  · exact absurd h (by decide)
  · exact Kind.noConfusion h
  · exact Kind.noConfusion h

/-- *Lex specialis* settles the pair for the exemption: one act, rank and legal order, no clause on priority. -/
theorem settled : Settled exemption enclosure :=
  settled_specialis_within_act rfl rfl rfl exemption_moreSpecific
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict exemption enclosure :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

end BihLaw.Findings.Bih0549
