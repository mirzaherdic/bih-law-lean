import BihLaw.Defeasible

/-!
# BIH-2587: data of the disability benefit records 'dostupni su javnosti' (FBiH law 13/25 čl. 46 st. 5) vs the ban on processing health data and the duty to make statistics without identification (state Zakon o zaštiti ličnih podataka čl. 11 st. 1, čl. 56 st. 3)

Formalized in MH-2665. Rejected: read as a rule on statistics, čl. 46 st. 5 is met by figures, and nothing collides (`compatible`).

**The federal law** ("ZJN"): Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u FBiH, 13/25, 36/26.
* čl. 46 st. 3: the Ministry 'u elektronskoj bazi podataka, prikuplja, obrađuje i vodi evidencije o ličnim podacima podnosioca zahtjeva i korisnika prava …,
  uključujući i njihov jedinstveni matični broj'.
* čl. 46 st. 5 (36/26 čl. 11): 'Podaci u evidencijama iz stava (3) ovog člana razvrstavaju se po spolu i kao dio statističke evidencije dostupni su javnosti.'

**The state law** ("ZZLP"): Zakon o zaštiti ličnih podataka, 12/25.
* čl. 11 st. 1: 'Obrada … podataka o zdravlju … je zabranjena', with the exceptions of st. 2. čl. 4 tač. c: processing is also 'stavljanje na raspolaganje'; tač. s:
  health data are personal data that tell of a person's state of health, as a benefit for 90 or 100 % damage to the organism (ZJN čl. 7 tač. a) does.
* čl. 56 st. 3: 'Ako se svrhe iz stava (1) ovog člana mogu postići daljnjom obradom koja ne omogućava ili više ne omogućava identifikaciju nosioca podataka, te
  svrhe se ostvaruju na taj način.' St. 1 names 'statističke svrhe'.

**Why st. 5 is a rule on statistics.** An inference from these words, no clause:
1. It opens the data to the public only 'kao dio statističke evidencije', after they are sorted by sex. Sorting by sex is a way to show figures; a list of names needs none.
2. Its model is the state Zakon o ravnopravnosti spolova (32/10) čl. 22: st. 1 has 'svi statistički podaci i informacije' shown by sex, st. 2: 'Statistički podaci i
  informacije … moraju biti sastavni dio statističke evidencije i dostupni javnosti.' There the subject is the statistical data.
3. The same amending law (36/26 čl. 12) added the fine of čl. 49 st. 1 e: who 'ne razvrstava po spolu statističke podatke i informacije … i ne učini ih dostupnim
  javnosti'. It names what must be public: statistical data. (The fine is for the centre for social work, st. 5 speaks to the Ministry; the wording is evidence.)
4. St. 4 speaks of 'Lični podaci iz stava (3)' and lets them into the documents that decide on rights; st. 5 says 'Podaci u evidencijama'.
Figures by sex for the whole Federation identify nobody, so they are no personal data (čl. 4 tač. a).

**The reading not taken.** Grammatically the subject of st. 5 is the data in the records of st. 3. If those had to be public themselves, both state norms would collide
with it (`literal_conflict_statistics`, `literal_conflict_health`); the second needs that no exception of čl. 11 st. 2 is met (`healthException`).

**Dates.** ZZLP applies from 5. 10. 2025 (čl. 120). Čl. 116 st. 2 gives controllers until 8. 3. 2027 for processing already begun: an exception (`alignment`). St. 5 is in
force since 23. 5. 2026. Making the data public is taken as processing begun then. The rejection does not depend on this.
-/

namespace BihLaw.Findings.Bih2587

/-- The Ministry and the data in its records of čl. 46 st. 3 on a given day. -/
structure Records where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- the records are the Ministry's electronic ones of čl. 46 st. 3 (so processed by automated means, ZZLP čl. 5 st. 1) -/
  ofPar3 : Bool
  /-- they tell of the health of the persons in them (ZZLP čl. 4 tač. s) -/
  health : Bool
  /-- the statistical purpose can be reached without identifying anyone (ZZLP čl. 56 st. 3) -/
  reachableWithoutIdentity : Bool
  /-- this processing had begun before the ZZLP applied (ZZLP čl. 116 st. 2) -/
  begunBefore : Bool
  deriving Repr

/-- What the Ministry makes available to the public. -/
structure Publication where
  /-- figures sorted by sex, from which nobody can be identified -/
  figuresBySex : Bool
  /-- the entries themselves, on persons who can be identified -/
  entries : Bool
  deriving Repr, DecidableEq

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- ZJN čl. 46 st. 5 as a rule on statistics (the reading taken). Conditions: the records of st. 3, since 23. 5. 2026. Compliant: the statistical data, sorted by sex,
are available to the public. -/
def publicStatistics : Norm Records Publication :=
  { source := federalLaw "čl. 46 st. 5"
    enacted := 20260523
    scope := fun r => r.ofPar3 = true ∧ 20260523 ≤ r.day
    deontic := .duty fun _ p => p.figuresBySex = true }

/-- The reading not taken: the entries of the records are themselves available to the public. -/
def publicEntries : Norm Records Publication :=
  { publicStatistics with deontic := .duty fun _ p => p.entries = true }

/-- ZZLP čl. 116 st. 2: 'Kontrolori podataka i obrađivači koji su započeli obrade ličnih podataka dužni su te obrade uskladiti s ovim zakonom u roku od dvije godine od
njegovog stupanja na snagu.' -/
def alignment : Exception Records :=
  { source := dataLaw "čl. 116 st. 2", holds := fun r => r.begunBefore = true ∧ r.day ≤ 20270308 }

/-- ZZLP čl. 11 st. 2 tač. g and j: a special law may allow the processing for an important public interest or for statistics. -/
def healthException : OpenTerm Records :=
  { term := "na osnovu posebnog zakona, koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu podataka i osiguravaju primjerene i posebne mjere za zaštitu osnovnih prava i interesa nosioca podataka"
    source := dataLaw "čl. 11 st. 2 tač. j"
    decidedBy := "the Agency for the protection of personal data and the courts"
    why := "whether the law is proportionate and its safeguards are suitable is a judgment; ZJN čl. 46 names none" }

/-- ZZLP čl. 11 st. 1 (quoted above). Conditions: health data processed by automated means, since 5. 10. 2025. Compliant: they are not made available. -/
def healthBan : Norm Records Publication :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun r => r.ofPar3 = true ∧ r.health = true ∧ 20251005 ≤ r.day
    exceptions := [alignment, { source := dataLaw "čl. 11 st. 2", holds := healthException.Holds }]
    deontic := .duty fun _ p => p.entries = false }

/-- ZZLP čl. 56 st. 3 (quoted above). Conditions: the statistical purpose can be reached without identification, since 5. 10. 2025. Compliant: no entries on persons who
can be identified are made available for it. -/
def withoutIdentity : Norm Records Publication :=
  { source := dataLaw "čl. 56 st. 3"
    enacted := 20250308
    scope := fun r => r.ofPar3 = true ∧ r.reachableWithoutIdentity = true ∧ 20251005 ≤ r.day
    exceptions := [alignment]
    deontic := .duty fun _ p => p.entries = false }

/-- Figures by sex and no entries: this honours all three provisions. -/
def figuresOnly : Publication := ⟨true, false⟩

/-- **The rejection.** The Ministry that makes figures by sex public, and no entries, honours čl. 46 st. 5 and both state norms in every situation. -/
theorem compatible : ¬ GenuineConflict publicStatistics healthBan ∧ ¬ GenuineConflict publicStatistics withoutIdentity :=
  ⟨fun ⟨_, ⟨_, _, h⟩, _⟩ => h figuresOnly ⟨rfl, rfl⟩, fun ⟨_, ⟨_, _, h⟩, _⟩ => h figuresOnly ⟨rfl, rfl⟩⟩

/-- The records in June 2026; making them public began with 36/26. -/
def witness : Records := ⟨20260601, true, true, true, false⟩

theorem not_aligning : ¬ alignment.holds witness := fun h => Bool.false_ne_true h.1

/-- Control, the reading not taken: were the entries themselves to be public, čl. 56 st. 3 would forbid what čl. 46 st. 5 orders. -/
theorem literal_conflict_statistics : GenuineConflict publicEntries withoutIdentity :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      ⟨⟨rfl, rfl, by decide⟩, fun e he => by
        cases he with
        | head => exact not_aligning
        | tail _ h => cases h⟩,
      fun _ ⟨h1, h2⟩ => Bool.false_ne_true (h2.symm.trans h1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the same against the ban of čl. 11 st. 1, if no exception of st. 2 is met. -/
theorem literal_conflict_health (h : ¬ healthException.Holds witness) : GenuineConflict publicEntries healthBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      ⟨⟨rfl, rfl, by decide⟩, fun e he => by
        cases he with
        | head => exact not_aligning
        | tail _ he =>
          cases he with
          | head => exact h
          | tail _ h => cases h⟩,
      fun _ ⟨h1, h2⟩ => Bool.false_ne_true (h2.symm.trans h1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2587
