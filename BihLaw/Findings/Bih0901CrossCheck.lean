import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0901, cross-check (MH-1165)

Second formalization, written without reading `BihLaw.Findings.Bih0901` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-10/zakon-o-prostornom-uredjenju/` (čl. 2, 61–69, 78–82, 115, 116) and
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1–3, 14, 134, 135, 158, 162, 164, 169, 170).

**The law.**

* Kanton 10 Zakon o prostornom uređenju čl. 65 st. 1: "Zahtjev za izdavanje lokacijske dozvole sadrži: … c) izvod iz
  katastarskog plana i situacijski snimak terena/grafički prikaz, s brojevima parcele/parcela i podacima o postojećoj
  građevini, …"; st. 2: "Mjerodavni organi uprave iz članka 66. ovog Zakona dužni su u roku od 15 dana od dana primitka
  zahtjeva pisanom obavijesti izvijestiti podnositelja zahtjeva o potrebi dopune istog."
* čl. 80 st. 2: "Uz zahtjev za izdavanje lokacijske informacije prilaže se: a) izvod iz katastarskog plana, …".
* FBiH Zakon o upravnom postupku čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka
  zahtijevati da pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana
  (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.";
  čl. 14: "Organ je dužan po službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija."

**Why both bind.** The permit is decided by the Ministry or the municipal service (čl. 66), the information by the
municipal service (čl. 80 st. 1); both are administrative acts (čl. 62 st. 1, 78 st. 2), and ZUP čl. 1 st. 1 binds 'organi
uprave kantona, kao i gradske i općinske službe za upravu'. The cantonal law itself sends both procedures to the ZUP
'i ovog Zakona' (čl. 69 st. 1, 82 st. 2): both are applied together and neither is said to give way. Only a 'poseban
federalni zakon' may depart from the ZUP (čl. 2); a canton only adds rules 'sukladna ovom zakonu' (čl. 1 st. 2).

**Readings.**

* The extract from the cadastral plan is a public document (ZUP čl. 169 st. 3) on facts in an official record (st. 4: one
  established by a law or regulation). That such a record is kept of the parcel is a condition here, not assumed.
* The 'situacijski snimak' of the same tač. c is no document from a record; the situation is one where only the
  extract is missing.
* 'izvijestiti … o potrebi dopune' tells the party that he must complete the request: that is to 'zahtijevati' the
  document of him. The article states no consequence of silence, so none is encoded.
* Čl. 80 st. 2 sets no duty to notify; it makes the extract an enclosure the applicant must bring. To apply it is to
  require the document of him. This second theorem rests on that step; `conflict` does not.
-/

namespace BihLaw.Findings.Bih0901CrossCheck

open BihLaw

inductive Zahtjev where
  | lokacijskaDozvola
  | lokacijskaInformacija
  deriving Repr, DecidableEq

/-- A request in an administrative matter before the Ministry or the municipal service. -/
structure Situation where
  zahtjev : Zahtjev
  /-- the extract from the cadastral plan is with the request; everything else prescribed is -/
  izvodPrilozen : Bool
  /-- an administrative body, or an institution with public powers, keeps an official record of the facts in the extract
  (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  sluzbenaEvidencija : Bool
  /-- a special federal law regulates this question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  deriving Repr, DecidableEq

/-- What the competent body does about the extract. -/
structure Postupanje where
  /-- it requires the applicant to supply the extract (for a permit: by the written notice of čl. 65 st. 2) -/
  traziOdStranke : Bool
  /-- it obtains the data of the cadastre itself -/
  pribavljaPoSluzbenojDuznosti : Bool
  deriving Repr, DecidableEq

def srcZpu (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegbosanske županije 12/14", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 65 st. 2 with st. 1 tač. c: a request for a location permit without the extract: the competent bodies 'dužni su …
pisanom obavijesti izvijestiti podnositelja zahtjeva o potrebi dopune'. -/
def zpu65 : Norm Situation Postupanje :=
  { source := srcZpu "čl. 65 st. 2",
    scope := fun s => s.zahtjev = .lokacijskaDozvola ∧ s.izvodPrilozen = false,
    deontic := .duty fun _ c => c.traziOdStranke = true }

/-- Čl. 80 st. 2 tač. a: 'Uz zahtjev za izdavanje lokacijske informacije prilaže se: a) izvod iz katastarskog plana'. -/
def zpu80 : Norm Situation Postupanje :=
  { source := srcZpu "čl. 80 st. 2 tač. a",
    scope := fun s => s.zahtjev = .lokacijskaInformacija ∧ s.izvodPrilozen = false,
    deontic := .duty fun _ c => c.traziOdStranke = true }

/-- ZUP čl. 158 st. 4 with čl. 14, in an administrative matter before a cantonal or municipal body (čl. 1 st. 1): a
public document on facts in an official record, which the party has not supplied, may not be required of him and the
data are obtained ex officio. Exception: a special federal law (čl. 2). -/
def zup158 : Norm Situation Postupanje :=
  { source := srcZup "čl. 158 st. 4",
    scope := fun s => s.izvodPrilozen = false ∧ s.sluzbenaEvidencija = true,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun _ c => c.traziOdStranke = false ∧ c.pribavljaPoSluzbenojDuznosti = true }

theorem zup158_applies {s : Situation} (h₁ : s.izvodPrilozen = false) (h₂ : s.sluzbenaEvidencija = true)
    (h₃ : s.posebanFederalniZakon = false) : zup158.applies s := by
  refine ⟨⟨h₁, h₂⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.mp he] at h
  have h' : s.posebanFederalniZakon = true := h
  rw [h₃] at h'
  cases h'

/-- To require the extract of the party and not to require it exclude each other. -/
theorem clash (c : Postupanje) :
    ¬ (c.traziOdStranke = true ∧ c.traziOdStranke = false ∧ c.pribavljaPoSluzbenojDuznosti = true) := by
  intro ⟨h₁, h₂, _⟩
  rw [h₁] at h₂
  cases h₂

/-- Witness: a request for a location permit, complete but for the extract from the cadastral plan; an administrative
body keeps the cadastre; no special federal law. Čl. 65 st. 2 makes the competent body tell the applicant to complete the
request; the ZUP forbids it to require the extract and makes it obtain the data itself. The laws belong to different
legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict zpu65 zup158 :=
  ⟨⟨.lokacijskaDozvola, false, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zup158_applies rfl rfl rfl, clash⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The same for a request for location information, whose enclosures include the extract (čl. 80 st. 2 tač. a). -/
theorem conflict_informacija : GenuineConflict zpu80 zup158 :=
  ⟨⟨.lokacijskaInformacija, false, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zup158_applies rfl rfl rfl, clash⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- For facts of which no official record is kept the ZUP norm does not apply. -/
theorem no_collision_bez_evidencije {s : Situation} (h : s.sluzbenaEvidencija = false) :
    ¬ Collide zpu65 zup158 s := by
  intro hc
  have h' : s.sluzbenaEvidencija = true := hc.2.1.1.2
  rw [h] at h'
  cases h'

/-- Were there a special federal law on this question, the ZUP would give way (čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide zpu65 zup158 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0901CrossCheck
