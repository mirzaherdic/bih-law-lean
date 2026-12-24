import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0852, cross-check (MH-1156)

Second formalization, written without reading `BihLaw.Findings.Bih0852` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-sarajevo/zakon-o-prostornom-uredjenju-kantona-sarajevo/` (čl. 41, 126–134, 176, 178) and
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1–3, 14, 135, 158, 162, 169, 170).

**The law.**

* Zakon o prostornom uređenju Kantona Sarajevo čl. 127 st. 3: "Uz zahtjev za uklanjanje građevine vlasnik prilaže:
  a) kopiju katastarskog plana sa podacima o korisnicima predmetne i susjednih parcela; …"; čl. 128 st. 4: "Kada općinska
  služba … utvrdi da nisu dostavljeni propisani dokumenti uz zahtjev za donošenje odobrenja za uklanjanje, dužna je o tome
  pismeno izvijestiti podnosioca zahtjeva …, te ga pozvati da zahtjev dopuni."; st. 5: "Ukoliko podnosilac zahtjeva u
  ostavljenom roku, a najkasnije u roku od 15 dana od dana prijema obavijesti ne ispuni sve uvjete ili pismeno ne
  obavijesti općinsku službu … o nemogućnosti ispunjavanja potrebnih uvjeta u zadanom roku, nadležna općinska služba će
  zaključkom odbaciti zahtjev."
* Zakon o upravnom postupku (FBiH) čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka
  zahtijevati da pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana
  (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.";
  čl. 14: "Organ je dužan po službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija."

**Why both bind.** The removal permit is an 'upravni akt' of the municipal service (čl. 128 st. 2), and ZUP čl. 1 st. 1
binds 'gradske i općinske službe za upravu'. Only a 'poseban federalni zakon' may depart from the ZUP (čl. 2); a canton
may add only rules 'sukladna ovom zakonu' (čl. 1 st. 2). Čl. 176 of the cantonal law ('ukoliko ovim zakonom nije drugačije
utvrđeno') claims priority for it and is no clause by which it yields.

**Readings.**

* The copy of the cadastral plan with the users of the parcels is a public document on facts in an official record. An
  official record is one 'ustanovljene zakonom ili drugim propisom' (ZUP čl. 169 st. 4) and documents issued from it
  'imaju značaj javne isprave' (st. 3). The cantonal law itself counts the cadastre among the 'javnih evidencija o
  nekretninama (katastar nekretnina, zemljišne knjige)' (čl. 41 st. 3), and has the body obtain the same copy ex officio
  for the permit for use (čl. 134 st. 5). That an administrative body keeps the record of the parcel is a condition of
  the ZUP norm here, not assumed.
* The Centre does not remove the collision: for the removal permit it obtains ex officio the consents of čl. 127 st. 3
  tač. d (čl. 134 st. 6), not the copy of tač. a, and the duties of čl. 128 st. 4–5 cover all 'propisani dokumenti'.
* To invite the party to supply the document on pain of dismissal, and to dismiss the request because he did not, are both
  ways to 'zahtijevati' that he obtain it.
* Čl. 128 st. 5 does not apply to an applicant who informed the service in writing that he cannot meet the conditions
  in time; st. 4 still does.
* The case is one where only that copy is missing. If another document is missing too, dismissal has another ground.
-/

namespace BihLaw.Findings.Bih0852CrossCheck

open BihLaw

structure Situation where
  /-- the owner's request for a removal permit, before the municipal service, made under this law (čl. 127 st. 2, čl. 178) -/
  zahtjevVlasnika : Bool
  /-- the copy of the cadastral plan was attached (čl. 127 st. 3 tač. a); every other document was -/
  kopijaPrilozena : Bool
  /-- he supplied it in the period left, at most 15 days from the notice (čl. 128 st. 5) -/
  dopunioURoku : Bool
  /-- he informed the service in writing that he cannot meet the conditions in time (čl. 128 st. 5) -/
  obavijestioONemogucnosti : Bool
  /-- an administrative body or an institution with public powers keeps the official record of the facts in the copy
  (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  sluzbenaEvidencija : Bool
  /-- a special federal law regulates this question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  deriving Repr, DecidableEq

/-- What the municipal service does about the missing copy. -/
structure Postupanje where
  /-- it informs the applicant and invites him to supply the copy -/
  pozivaDaDopuni : Bool
  /-- it dismisses the request because the copy was not supplied -/
  odbacujeZahtjev : Bool
  /-- it obtains the data of the cadastre itself -/
  pribavljaPoSluzbenojDuznosti : Bool
  deriving Repr, DecidableEq

def srcZpu (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 128 st. 4 with čl. 127 st. 3 tač. a: a prescribed document is missing: the service is 'dužna' to inform the
applicant and 'pozvati da zahtjev dopuni'. -/
def zpu128st4 : Norm Situation Postupanje :=
  { source := srcZpu "čl. 128 st. 4",
    scope := fun s => s.zahtjevVlasnika = true ∧ s.kopijaPrilozena = false,
    deontic := .duty fun _ c => c.pozivaDaDopuni = true }

/-- Čl. 128 st. 5: the applicant neither supplied the document in the period nor wrote that he cannot: the service 'će
zaključkom odbaciti zahtjev'. -/
def zpu128st5 : Norm Situation Postupanje :=
  { source := srcZpu "čl. 128 st. 5",
    scope := fun s => s.zahtjevVlasnika = true ∧ s.kopijaPrilozena = false ∧ s.dopunioURoku = false ∧
      s.obavijestioONemogucnosti = false,
    deontic := .duty fun _ c => c.odbacujeZahtjev = true }

/-- ZUP čl. 158 st. 4 with čl. 14, for a municipal service deciding on a request (čl. 1 st. 1): facts in the official
record of an administrative body, whose document the party did not supply: it may not be required of him ('ne smije se …
zahtijevati'), by invitation or by dismissal, and the data are obtained ex officio. Exception: a special federal law
(čl. 2). -/
def zup158 : Norm Situation Postupanje :=
  { source := srcZup "čl. 158 st. 4",
    scope := fun s => s.zahtjevVlasnika = true ∧ s.kopijaPrilozena = false ∧ s.sluzbenaEvidencija = true,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun _ c => c.pozivaDaDopuni = false ∧ c.odbacujeZahtjev = false ∧
      c.pribavljaPoSluzbenojDuznosti = true }

/-- An owner's request with all documents but the copy of the cadastral plan; he neither supplies it nor writes that he
cannot; the cadastre is kept by an administrative body; no special federal law. -/
def svjedok : Situation := ⟨true, false, false, false, true, false⟩

theorem zup158_svjedok : zup158.applies svjedok := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

/-- For `svjedok` the cantonal law makes the service dismiss the request for want of the copy; the ZUP forbids it to
require the copy of the party and makes it obtain the data itself. The laws belong to different legal orders and neither
yields to the other. -/
theorem conflict : GenuineConflict zpu128st5 zup158 := by
  refine ⟨svjedok, ⟨?_, zup158_svjedok, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩
  · intro c h
    have h₁ : c.odbacujeZahtjev = true := h.1
    have h₂ : c.odbacujeZahtjev = false := h.2.2.1
    rw [h₁] at h₂
    cases h₂
  · exact unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The duty of st. 4 collides already, before any dismissal: the service must invite the party to supply the copy. -/
theorem conflict_poziv : GenuineConflict zpu128st4 zup158 := by
  refine ⟨svjedok, ⟨?_, zup158_svjedok, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro c h
    have h₁ : c.pozivaDaDopuni = true := h.1
    have h₂ : c.pozivaDaDopuni = false := h.2.1
    rw [h₁] at h₂
    cases h₂
  · exact unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- For a document on facts of which no official record is kept the ZUP norm does not apply. -/
theorem no_collision_bez_evidencije {s : Situation} (h : s.sluzbenaEvidencija = false) :
    ¬ Collide zpu128st5 zup158 s := by
  intro hc
  have h' : s.sluzbenaEvidencija = true := hc.2.1.1.2.2
  rw [h] at h'
  cases h'

/-- Were there a special federal law on this question, the ZUP would give way (čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide zpu128st5 zup158 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0852CrossCheck
