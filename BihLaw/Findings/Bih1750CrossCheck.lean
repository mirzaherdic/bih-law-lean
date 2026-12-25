import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1750, cross-check (MH-1541)

Second formalization, written without reading `BihLaw.Findings.Bih1750` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/fbih/`.

**The texts.**

* Uredba o uređenju gradilišta čl. 51 st. 2 tač. b (designers): "Uz zahtjev za izdavanje ovlaštenja prilaže se: …
  ovjerena kopija liste osiguranih lica za obveznika izdana od strane nadležnog tijela ne starija od 30 dana"; čl. 65 st. 1
  tač. e (contractors): "… i prilaže sljedeću dokumentaciju: … ovjerena kopija liste osiguranih lica za obveznika izdata od
  strane nadležnog tijela ne starija od 30 dana".
* Zakon o upravnom postupku čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
  pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3)
  ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." Čl. 14 and
  čl. 134 st. 3: the body obtains such data ex officio, also from another body's records.

**Readings.**

* *The ZUP governs the request*: the authorisation is an "upravni akt" of a federal ministry (Uredba čl. 5 st. 1 tač. e; ZUP
  čl. 1 st. 1); čl. 56 st. 3 and 68 st. 4 of the decree say so.
* *Official records.* An employee is insured by the application the contributor files in the Jedinstveni sistem (Zakon o
  penzijskom i invalidskom osiguranju čl. 16), kept by the Porezna uprava Federacije (čl. 11 st. 1 tač. d). Its database is
  "jedinstvena evidencija o svim obveznicima uplate doprinosa i osiguranim licima" (Zakon o jedinstvenom sistemu
  registracije, kontrole i naplate doprinosa čl. 3 tač. 3, čl. 6 st. 1).
* *Public document.* What the Porezna uprava issues from it on request is a "javna isprava" (the same law, čl. 3 tač. 17;
  ZUP čl. 162 st. 1, čl. 169 st. 3). That a certified *copy* is enclosed changes nothing: the party must first obtain the list.
* *Contributors outside the Federation.* Their insured persons are in the records of other legal orders, not shown to be
  records the ZUP means. The model makes the record a condition of the ZUP norm.
* *Foreign legal persons.* The two points apply to them too; čl. 51 st. 3 and 65 st. 2 add the list for the branch. They are
  not excepted from the decree's norm.
* *'Pribavljaju'*: a party that already holds a list younger than 30 days is left out, the narrower reading.
* *Departures from the ZUP* only by a special federal law (čl. 2), which a decree is not. The enabling clause, Zakon o
  prostornom planiranju i korištenju zemljišta čl. 81 st. 2, says nothing of evidence.
-/

namespace BihLaw.Findings.Bih1750CrossCheck

open BihLaw

/-- What is asked of the body. -/
inductive Zahtjev where
  /-- a legal person asks for the designer's authorisation (Uredba čl. 51 st. 1) -/
  | projektant
  /-- a contractor asks for its authorisation (čl. 65 st. 1) -/
  | izvodjac
  /-- anything else -/
  | drugi

/-- A request, and what is known of the list of the party's insured persons. -/
structure Situation where
  zahtjev : Zahtjev
  /-- a body decides in an administrative matter (ZUP čl. 1 st. 1, 3) -/
  upravniPostupak : Bool
  /-- the party's insured persons are in official records of a body or institution of ZUP čl. 1 -/
  sluzbenaEvidencija : Bool
  /-- the party already holds a list that is recent enough -/
  vecIma : Bool
  /-- a special federal law regulates the question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool

/-- How the body learns who is insured. -/
structure Conduct where
  /-- the party is required to bring the list -/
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

/-- Uredba čl. 51 st. 2 tač. b and čl. 65 st. 1 tač. e. Condition: a request for the authorisation of a designer (legal
person) or of a contractor. The certified list of insured persons must be enclosed. -/
def prilaze : Norm Situation Conduct :=
  { source := srcUredba "čl. 51 st. 2 tač. b, čl. 65 st. 1 tač. e"
    scope := fun s => s.zahtjev = .projektant ∨ s.zahtjev = .izvodjac
    deontic := .duty fun _ c => c.traziOdStranke = true }

/-- ZUP čl. 158 st. 4 with čl. 14. Conditions: deciding in administrative procedure; facts in official records; the party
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

/-- A company of the Federation, without a recent list, files the given request. -/
def slucaj (z : Zahtjev) : Situation := ⟨z, true, true, false, false⟩

theorem zup158_slucaj (z : Zahtjev) : zup158.applies (slucaj z) := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

theorem unsettled : ¬ Settled prilaze zup158 ∧ ¬ Settled zup158 prilaze :=
  unsettled_of_rank_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- Witness: a building company of the Federation, whose workers are registered in the Jedinstveni sistem of the Porezna
uprava, asks the Ministry for a contractor's authorisation. The decree has it enclose a certified list of its insured
persons; the ZUP forbids requiring it and has the Ministry obtain the data from the Porezna uprava. A decree against a
law: the law is to be applied, and nothing reconciles them. -/
theorem conflict : GenuineConflict prilaze zup158 :=
  ⟨slucaj .izvodjac, collide_of_applies (Norm.applies_of_no_exceptions rfl (Or.inr rfl)) (zup158_slucaj _), unsettled⟩

/-- The same for a designer (čl. 51 st. 2 tač. b). -/
theorem conflict_projektant : GenuineConflictAt prilaze zup158 (slucaj .projektant) :=
  ⟨collide_of_applies (Norm.applies_of_no_exceptions rfl (Or.inl rfl)) (zup158_slucaj _), unsettled⟩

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

end BihLaw.Findings.Bih1750CrossCheck
