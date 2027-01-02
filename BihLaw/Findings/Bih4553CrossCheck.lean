import BihLaw.Defeasible

/-!
# BIH-4553, cross-check (MH-3976)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Pravilnik o nostrifikaciji i ekvivalenciji inostranih
svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi (Službene novine Kantona Sarajevo 10/25, 29/26), read whole;
Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22), čl. 1–3, 14, 133–135, 158, 165, 169, 170;
Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14, 96/16), čl. 1–8.

## Readings

* *Rulebook čl. 7 st. 1 tač. d* is a requirement on the applicant: 'Podnosilac zahtjeva uz zahtjev … prilaže'. The form
  N/E 1 says 'potrebno je priložiti', the time limit runs only from an 'uredan zahtjev' (čl. 8 st. 1), and only tač. h
  leaves the choice to the applicant ('za koje podnosilac smatra da mogu biti od koristi'). If the list only said what
  the file must hold in the end, nothing would collide (`no_collision_if_file_list`).
* *An official record*: the registers of births are 'osnovne službene evidencije' (Zakon o matičnim knjigama čl. 2
  st. 1) kept by municipal administrations (čl. 7), extracts are 'javne isprave' (čl. 3 st. 1), and whoever decides on a
  citizen's request obtains the register data ex officio (čl. 6 st. 3). A birth entered only abroad is in no record of
  the bodies of ZUP čl. 1, and there the rulebook stands alone (`no_collision_abroad`).
* *Rulebook čl. 7 st. 4* ('primjenjuju se odredbe Zakona o upravnom postupku') names the law the bylaw is bound by
  anyway. It has no words by which the list gives way ('osim ako', 'ako … nije drugačije'), and st. 1 tač. d would then
  ask nothing of anyone born here. Read as such a reference, it would take the case out (`no_collision_if_reference`).
* *ZUP čl. 2, 3*: only a special federal law may depart from it; a cantonal rulebook is none.
-/

namespace BihLaw.Findings.Bih4553CrossCheck

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Pravilnik o nostrifikaciji i ekvivalenciji inostranih svjedodžbi/obrazovnih isprava u osnovnoj i srednjoj školi",
    gazette := "Službene novine Kantona Sarajevo 10/25, 29/26", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- A request before the Ministry for Upbringing and Education of Kanton Sarajevo. -/
structure Zahtjev where
  /-- It asks for nostrifikacija or ekvivalencija of a certificate issued outside the school system of BiH (čl. 1, 5). -/
  priznavanjeInostraneSvjedodzbe : Bool
  /-- The certificate was issued on the territory of the former SFRJ by 6 April 1992 (čl. 10: no procedure). -/
  bivsaSFRJdo1992 : Bool
  /-- The applicant's birth is entered in a register kept by an administrative body, or an institution with public
  authority, of ZUP čl. 1. -/
  rodjenjeUSluzbenojEvidenciji : Bool
  /-- A special federal law regulates the question otherwise (ZUP čl. 2, 3). -/
  posebniFederalniZakonDrukcije : Bool

/-- What the Ministry does about the extract from the register of births. -/
structure Postupanje where
  traziOdStranke : Bool
  pribavljaSamo : Bool

/-- Rulebook čl. 10: such a certificate 'ne podliježe postupku nostrifikacije odnosno ekvivalencije'. -/
def svjedodzbaSFRJ : Exception Zahtjev :=
  { source := pravilnik "čl. 10", holds := fun s => s.bivsaSFRJdo1992 = true }

/-- Rulebook čl. 7 st. 1 tač. d: "Podnosilac zahtjeva uz zahtjev za nostrifikaciju odnosno ekvivalenciju inostrane
svjedodžbe, prilaže: … d) izvod iz matične knjige rođenih;". -/
def prilaze : Norm Zahtjev Postupanje :=
  { source := pravilnik "čl. 7 st. 1 tač. d",
    enacted := 20250314,
    scope := fun s => s.priznavanjeInostraneSvjedodzbe = true,
    exceptions := [svjedodzbaSFRJ],
    deontic := .duty fun _ c => c.traziOdStranke = true }

/-- ZUP čl. 2: questions of procedure may be regulated otherwise only 'posebnim federalnim zakonom'. -/
def posebniZakon : Exception Zahtjev :=
  { source := zup "čl. 2", holds := fun s => s.posebniFederalniZakonDrukcije = true }

/-- ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju
uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona
vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."; čl. 14: "Organ je dužan po
službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija." The Ministry is a cantonal
administrative body deciding by rješenje (ZUP čl. 1 st. 1; rulebook čl. 8 st. 2). -/
def poSluzbenojDuznosti : Norm Zahtjev Postupanje :=
  { source := zup "čl. 158 st. 4; čl. 14",
    scope := fun s => s.priznavanjeInostraneSvjedodzbe = true ∧ s.bivsaSFRJdo1992 = false ∧
      s.rodjenjeUSluzbenojEvidenciji = true,
    exceptions := [posebniZakon],
    deontic := .duty fun _ c => c.traziOdStranke = false ∧ c.pribavljaSamo = true }

/-- A pupil born in Sarajevo, entered in the register of births there, finished a class abroad and asks for its
recognition. -/
def witness : Zahtjev :=
  { priznavanjeInostraneSvjedodzbe := true, bivsaSFRJdo1992 := false, rodjenjeUSluzbenojEvidenciji := true,
    posebniFederalniZakonDrukcije := false }

/-- In `witness` the rulebook has the applicant enclose the extract, so the Ministry asks for it; the birth is in an
official record, so the Ministry may not ask for it and obtains the data itself. A cantonal bylaw against a federal law,
neither yielding: no reconciling rule decides. -/
theorem conflict : GenuineConflict prilaze poSluzbenojDuznosti := by
  refine ⟨witness, ⟨⟨by simp [prilaze, witness], by simp [prilaze, svjedodzbaSFRJ, witness]⟩,
    ⟨by simp [poSluzbenojDuznosti, witness], by simp [poSluzbenojDuznosti, posebniZakon, witness]⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2, _⟩
    have h1' : c.traziOdStranke = true := h1
    rw [h1'] at h2
    cases h2
  · exact unsettled_of_order_ne (by simp [prilaze, poSluzbenojDuznosti, pravilnik, zup]) (fun h => h) (fun h => h)

/-- Control: a birth in no record of the bodies of ZUP čl. 1 (entered only abroad) is outside the ZUP rule. -/
theorem no_collision_abroad (s : Zahtjev) (h : s.rodjenjeUSluzbenojEvidenciji = false) :
    ¬ Collide prilaze poSluzbenojDuznosti s := by
  intro ⟨_, ⟨⟨_, _, he⟩, _⟩, _⟩
  rw [h] at he
  cases he

/-- The reading not taken: the list says only what the file must hold, whoever supplies it. -/
def spisSadrzi : Norm Zahtjev Postupanje :=
  { prilaze with deontic := .duty fun _ c => c.traziOdStranke = true ∨ c.pribavljaSamo = true }

/-- Control: on that reading the Ministry keeps both by obtaining the data itself. -/
theorem no_collision_if_file_list (s : Zahtjev) : ¬ Collide spisSadrzi poSluzbenojDuznosti s :=
  fun h => h.2.2 { traziOdStranke := false, pribavljaSamo := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- The other reading not taken: čl. 7 st. 4 takes out of the list what ZUP čl. 158 st. 4 covers. -/
def prilazeUzZup : Norm Zahtjev Postupanje :=
  { prilaze with exceptions := [svjedodzbaSFRJ,
      { source := pravilnik "čl. 7 st. 4", holds := fun s => s.rodjenjeUSluzbenojEvidenciji = true }] }

/-- Control: on that reading the list does not reach a birth on record here. -/
theorem no_collision_if_reference (s : Zahtjev) : ¬ Collide prilazeUzZup poSluzbenojDuznosti s := by
  intro ⟨⟨_, ha⟩, ⟨⟨_, _, he⟩, _⟩, _⟩
  exact ha { source := pravilnik "čl. 7 st. 4", holds := fun s => s.rodjenjeUSluzbenojEvidenciji = true }
    (by simp [prilazeUzZup]) he

end BihLaw.Findings.Bih4553CrossCheck
