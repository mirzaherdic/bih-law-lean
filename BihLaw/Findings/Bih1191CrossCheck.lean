import BihLaw.Defeasible

/-!
# BIH-1191, cross-check (MH-1241)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o priznavanju inozemnih obrazovnih kvalifikacija (Narodne novine
Županije Zapadnohercegovačke 17/18), read whole; Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99,
61/22), čl. 1–5, 14, 135, 157–170; Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14), čl. 1–14,
23, 67, 68.

**Claim.** An applicant whose name changed must enclose a certified copy of the marriage certificate or another document
proving the change (cantonal čl. 7 st. 1 tač. g); a party may not be required to obtain public documents on facts in
official records (ZUP čl. 158 st. 4, čl. 14).

## Readings

* *Cantonal čl. 7 st. 1 tač. g* is a requirement: the documents 'se prilažu' with the request, and the Ministry checks
  whether 'sva potrebna i valjana dokumentacija' was delivered (čl. 8 st. 2). So the Ministry must ask the applicant for
  the document. The choice 'ili drugog dokumenta' is between documents, all of them the applicant's to bring.
* *'Uvjerenja i druge javne isprave'* (ZUP čl. 158 st. 4): extracts and certificates from the registers are public
  documents (Zakon o matičnim knjigama čl. 3 st. 1), and the registers are official records (čl. 2 st. 1), in which a
  marriage and the spouses' surnames are entered (čl. 23).
* *Where the ZUP rule does not reach.* The records must be those of the administrative bodies and institutions the ZUP
  speaks of. A change recorded only abroad is outside it, and there the cantonal rule stands (`no_collision_strana`).
* *ZUP čl. 164 st. 2* lets the officer ask the party for proof, or obtain it, where a certified fact has probably
  changed. For facts in official records čl. 158 st. 4 leaves only the second way.
* *Cantonal čl. 14* applies the ZUP 'ako ovim zakonom nije drugačije određeno'. It gives priority to the cantonal law,
  so the cantonal norm does not yield by it. A canton's supplementary rules must accord with the ZUP (ZUP čl. 1 st. 2)
  and only a special federal law may depart from it (čl. 2).
-/

namespace BihLaw.Findings.Bih1191CrossCheck

def zpk (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o priznavanju inozemnih obrazovnih kvalifikacija",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/18", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- A request before the Ministry of education of the Županija. -/
structure Zahtjev where
  /-- It asks for recognition of a foreign educational qualification (čl. 1, 2, 4, 6). -/
  priznavanje : Bool
  /-- The applicant's first name or surname has changed ('ako je do promjene došlo'). -/
  promjenaImena : Bool
  /-- The change is a fact of which an administrative body, or an institution with public authority, of ZUP čl. 1 keeps
  official records (e.g. the register of marriages of a municipality of the Federation). -/
  sluzbenaEvidencija : Bool
  /-- A special federal law regulates the matter otherwise (ZUP čl. 2). -/
  posebniFederalniZakonDrukcije : Bool

/-- What the Ministry does about the proof of the change of name. -/
structure Postupanje where
  /-- It requires the applicant to supply the document. -/
  traziOdStranke : Bool
  /-- It obtains the data itself from the official records. -/
  pribavljaSamo : Bool

/-- Cantonal čl. 7 st. 1 tač. g: "Zahtjev za priznavanje se podnosi Ministarstvu, a uz navedeni zahtjev se prilaže: …
g) ovjerena preslika vjenčanog lista ili drugog dokumenta kojim se dokazuje promjena imena i/ ili prezimena, ako je do
promjene došlo"; čl. 8 st. 2: "Administrativna provjera odnosi se na utvrđivanje je li uz podneseni zahtjev dostavljena
sva potrebna i valjana dokumentacija …" -/
def prilaze : Norm Zahtjev Postupanje :=
  { source := zpk "čl. 7 st. 1 tač. g",
    scope := fun s => s.priznavanje = true ∧ s.promjenaImena = true,
    deontic := .duty fun _ c => c.traziOdStranke = true }

/-- ZUP čl. 2: only a special federal law may regulate a question of procedure otherwise. -/
def posebniZakon : Exception Zahtjev :=
  { source := zup "čl. 2", holds := fun s => s.posebniFederalniZakonDrukcije = true }

/-- ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju
uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona
vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."; čl. 14: "Organ je dužan po
službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija." Recognition is decided by a
rješenje of a cantonal administrative body (čl. 1 st. 1; cantonal čl. 4, 9, 14). The change of name is a fact the
Ministry needs only if there was one. -/
def poSluzbenojDuznosti : Norm Zahtjev Postupanje :=
  { source := zup "čl. 158 st. 4; čl. 14",
    scope := fun s => s.priznavanje = true ∧ s.promjenaImena = true ∧ s.sluzbenaEvidencija = true,
    exceptions := [posebniZakon],
    deontic := .duty fun _ c => c.traziOdStranke = false ∧ c.pribavljaSamo = true }

/-- An applicant who married in the Županija and took the spouse's surname after obtaining a diploma abroad asks for its
recognition. The marriage and the surname are in the register of marriages of the municipality. -/
def witness : Zahtjev :=
  { priznavanje := true, promjenaImena := true, sluzbenaEvidencija := true, posebniFederalniZakonDrukcije := false }

/-- In `witness` the surname on the diploma is not the present one, so the applicant must enclose the document (čl. 7
st. 1 tač. g); the change is in official records, so the Ministry may not ask for it and obtains the data itself.
Specialis and posterior do not reach across the two legal orders, and neither norm yields. -/
theorem conflict : GenuineConflict prilaze poSluzbenojDuznosti := by
  refine ⟨witness, ⟨⟨by simp [prilaze, witness], by simp [prilaze]⟩,
    ⟨by simp [poSluzbenojDuznosti, witness], by simp [poSluzbenojDuznosti, posebniZakon, witness]⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2, _⟩
    have h1' : c.traziOdStranke = true := h1
    rw [h1'] at h2
    cases h2
  · exact unsettled_of_order_ne (by simp [prilaze, poSluzbenojDuznosti, zpk, zup]) (fun h => h) (fun h => h)

/-- A change of name in no official records of the bodies the ZUP speaks of (a marriage recorded only abroad): no
collision, the applicant brings the document. -/
theorem no_collision_strana (s : Zahtjev) (h : s.sluzbenaEvidencija = false) :
    ¬ Collide prilaze poSluzbenojDuznosti s := by
  intro ⟨_, ⟨⟨_, _, he⟩, _⟩, _⟩
  rw [h] at he
  cases he

end BihLaw.Findings.Bih1191CrossCheck
