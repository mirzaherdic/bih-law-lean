import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1749, cross-check (MH-1541)

Second formalization, written without reading `BihLaw.Findings.Bih1749` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The texts.**

* Uredba o uređenju gradilišta čl. 49 st. 2: "Uz zahtjev za izdavanje ovlaštenja prilaže se: … e) uvjerenje o prebivalištu
  ne starije od 30 dana, izdato od strane nadležnog ministarstva unutrašnjih poslova, odnosno, ukoliko je podnosilac
  zahtjeva strano fizičko lice dokument ekvivalentan uvjerenju o prebivalištu izdat od strane nadležnog organa."
* Zakon o upravnom postupku čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
  pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3)
  ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." Čl. 14 and
  čl. 134 st. 3: the body obtains such data ex officio, also from another body's records.

**Readings.**

* *The ZUP governs the request.* The authorisation is an "upravni akt" of a federal ministry (Uredba čl. 5 st. 1 tač. e),
  so ZUP čl. 1 st. 1 applies; čl. 56 st. 3 and 68 st. 4 of the decree say so for issuing authorisations.
* *Official records.* In the Federation residence is registered by the cantonal ministries of the interior (Zakon o
  prebivalištu i boravištu čl. 5), which keep the local records (čl. 11 st. 3): "organi uprave kantona" of ZUP čl. 1
  st. 1. The certificate is a public document on a fact in them (ZUP čl. 169 st. 1, 3).
* *Residence outside the Federation, foreigners.* The records of the RS and Brčko bodies, and of foreign ones, are not
  shown to be records of the bodies the ZUP means. The model makes the record a condition of the ZUP norm.
* *'Prilaže se'* is a requirement on the applicant, which the Ministry applies: the expert board checks the documentation
  of čl. 49 and the authorisation is proposed only when the conditions are met (čl. 55 st. 2, čl. 67 st. 3).
* *'Pribavljaju'*: the ZUP forbids making the party *obtain* the document. A party that happens to hold a certificate
  younger than 30 days is left out, the narrower reading.
* *Departures from the ZUP* are possible only "posebnim federalnim zakonom" (čl. 2). A decree is not one. Zakon o
  prostornom planiranju i korištenju zemljišta čl. 81 st. 2, on which the decree rests, lets the Government regulate who
  takes part in construction and says nothing of evidence.
-/

namespace BihLaw.Findings.Bih1749CrossCheck

open BihLaw

/-- A request before an administrative body, and what is known of the party's residence certificate. -/
structure Situation where
  /-- a natural person asks the Ministry for an authorisation (Uredba čl. 49 st. 1) -/
  zahtjevFizickogLica : Bool
  /-- the applicant is a foreigner, for whom tač. e names an equivalent document -/
  stranoLice : Bool
  /-- a body decides in an administrative matter (ZUP čl. 1 st. 1, 3) -/
  upravniPostupak : Bool
  /-- the residence is in official records of an administrative body or institution of ZUP čl. 1 -/
  sluzbenaEvidencija : Bool
  /-- the party already holds a certificate that is recent enough -/
  vecIma : Bool
  /-- a special federal law regulates the question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool

/-- How the body learns the residence. -/
structure Conduct where
  /-- the party is required to bring the certificate -/
  traziOdStranke : Bool
  /-- the body obtains the data itself -/
  pribavljaSam : Bool

def srcUredba (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju"
    gazette := "Službene novine Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25"
    article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
    article }

/-- Uredba čl. 49 st. 2 tač. e, first case. Conditions: a natural person's request for an authorisation; not a foreigner.
The residence certificate must be enclosed. -/
def prilaze : Norm Situation Conduct :=
  { source := srcUredba "čl. 49 st. 2 tač. e"
    scope := fun s => s.zahtjevFizickogLica = true ∧ s.stranoLice = false
    deontic := .duty fun _ c => c.traziOdStranke = true }

/-- ZUP čl. 158 st. 4 with čl. 14. Conditions: deciding in administrative procedure; a fact in official records; the party
would have to obtain the document. The party is not required to; the data are obtained ex officio. Exception: a special
federal law (čl. 2). -/
def zup158 : Norm Situation Conduct :=
  { source := srcZup "čl. 158 st. 4"
    scope := fun s => s.upravniPostupak = true ∧ s.sluzbenaEvidencija = true ∧ s.vecIma = false
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }]
    deontic := .duty fun _ c => c.traziOdStranke = false ∧ c.pribavljaSam = true }

theorem collide_of_applies {s : Situation} (h₁ : prilaze.applies s) (h₂ : zup158.applies s) :
    Collide prilaze zup158 s :=
  ⟨h₁, h₂, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2.1)⟩

/-- An engineer resident in the Federation asks for an authorisation and has no recent residence certificate. -/
def slucaj : Situation := ⟨true, false, true, true, false, false⟩

theorem zup158_slucaj : zup158.applies slucaj := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

theorem unsettled : ¬ Settled prilaze zup158 ∧ ¬ Settled zup158 prilaze :=
  unsettled_of_rank_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- Witness: an engineer, citizen of BiH resident in a canton of the Federation, asks the Ministry for an authorisation to
design. The decree has the engineer enclose a residence certificate of the cantonal ministry of the interior; the ZUP
forbids requiring it, since that ministry keeps the record, and has the Ministry obtain the data. A decree against a
law: the law is to be applied, and nothing reconciles them. -/
theorem conflict : GenuineConflict prilaze zup158 :=
  ⟨slucaj, collide_of_applies (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) zup158_slucaj, unsettled⟩

/-! ## Controls -/

/-- The law prevails where they collide. -/
theorem law_prevails : PrevailsBy .superior zup158 prilaze :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- No collision where no body the ZUP means keeps the record. -/
theorem no_collision_without_records {s : Situation} (h : s.sluzbenaEvidencija = false) : ¬ Collide prilaze zup158 s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

/-- A special federal law with such a requirement would remove the collision. -/
theorem no_collision_special_law {s : Situation} (h : s.posebanFederalniZakon = true) : ¬ Collide prilaze zup158 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih1749CrossCheck
