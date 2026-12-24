import BihLaw.Defeasible

/-!
# BIH-1247, cross-check (MH-1260)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava (Narodne novine
Hercegbosanske županije 11/06, 5/09), čl. 1–32; Zakon o upravnom postupku (2/98, 48/99, 61/22), čl. 1–4, 14, 134, 135,
158, 162, 164, 169, 170; Zakon o matičnim knjigama (37/12, 80/14), čl. 1–8, 68. The cross-check module of a similar
finding of another canton (BIH-1191) was read before writing.

**Claim.** The Ministry may ask an applicant for recognition for a birth certificate and a certificate of citizenship
(cantonal čl. 8 st. 2); a party may not be required to obtain public documents on facts in official records (ZUP čl. 158
st. 4, čl. 14).

## Readings

* *Cantonal čl. 8 st. 2* is a permission ('može, ukoliko ocijeni za potrebito, od podnositelja zahtjeva tražiti'). Its
  condition is that the Ministry *has judged* the document needed, a fact of the case; whether the judgement is right is
  not a condition. The bracket names 'rodni list, uvjerenje o državljanstvu' without regard to where the facts are
  recorded.
* *Could it be read down to facts recorded abroad?* There it is lawful (`no_collision_strana`). But the text does not
  limit it, and citizens of BiH are the first group with the right to recognition (čl. 6 st. 1). Čl. 19 applies the ZUP
  'ako ovim Zakonom nije drugačije određeno': where the two differ, the cantonal law claims to prevail. By that clause
  the cantonal norm does not yield.
* *The ZUP* does not yield either: a canton's rules of procedure must accord with it (čl. 1 st. 2), and only a special
  federal law may depart from it (čl. 2).
* *Records.* The registers of births and of citizens are 'osnovne službene evidencije' (Zakon o matičnim knjigama čl. 2
  st. 1), extracts and certificates from them 'javne isprave' (čl. 3 st. 1), kept by the municipal administration (čl. 7
  st. 1). Čl. 6 st. 3 repeats the duty to obtain them ex officio for every body deciding on citizens' rights.
* *ZUP čl. 158 st. 4 forbids asking a party 'da pribavljaju'* documents. An applicant who already has the certificate is
  asked only to hand it in, so the norm is limited to one who would have to get it.
* *ZUP čl. 164 st. 2* lets the officer ask for special proof where a recorded fact has probably changed since. Kept as an
  exception.
-/

namespace BihLaw.Findings.Bih1247CrossCheck

def zne (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava",
    gazette := "Narodne novine Hercegbosanske županije 11/06, 5/09", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The two documents čl. 8 st. 2 names. -/
inductive Isprava where
  | rodniList
  | uvjerenjeODrzavljanstvu
  deriving DecidableEq, Repr

/-- A request for recognition, and the document in question. -/
structure Zahtjev where
  /-- The request is for 'nostrifikacija' or 'ekvivalencija' of a school document that is subject to it (čl. 1–3), by a
  person with the right to it (čl. 6). -/
  podlijezePostupku : Bool
  /-- The Ministry of Kanton 10 conducts the procedure (čl. 7, 9, 10), and not the University (čl. 9 st. 4, 10 st. 3). -/
  vodiMinistarstvo : Bool
  isprava : Isprava
  /-- The Ministry has judged the document needed. -/
  ocijenjenoPotrebnim : Bool
  /-- The fact is in official records of the bodies and institutions of ZUP čl. 1, such as a municipality's registers. -/
  sluzbenaEvidencija : Bool
  /-- The applicant does not have the document and would have to obtain it. -/
  moraPribaviti : Bool
  /-- The recorded fact has probably changed since, or special rules want it proved specially (ZUP čl. 164 st. 2). -/
  posebnoDokazivanje : Bool
  /-- A special federal law regulates the matter otherwise (ZUP čl. 2). -/
  posebniFederalniZakon : Bool

/-- How the Ministry gets the proof. -/
inductive Postupanje where
  /-- It requires the applicant to supply the document. -/
  | traziOdStranke
  /-- It obtains the data itself, ex officio. -/
  | pribavljaSamo
  /-- It does without. -/
  | bezDokaza
  deriving DecidableEq, Repr

/-- Cantonal čl. 8 st. 2: "Ministarstvo u postupku nostrifikacije i ekvivalencije može, ukoliko ocijeni za potrebito, od
podnositelja zahtjeva tražiti obrazovnu ispravu o prethodno završenom razredu, odnosno obrazovanju, kao i druge relevantne
dokaze važne za vođenje i okončanje postupka (rodni list, uvjerenje o državljanstvu i slično)." -/
def mozeTraziti : Norm Zahtjev Postupanje :=
  { source := zne "čl. 8 st. 2",
    scope := fun s => s.podlijezePostupku = true ∧ s.vodiMinistarstvo = true ∧ s.ocijenjenoPotrebnim = true,
    deontic := .permission fun _ c => c = .traziOdStranke }

/-- ZUP čl. 2: only a special federal law may regulate a question of procedure otherwise. -/
def posebniZakon : Exception Zahtjev :=
  { source := zup "čl. 2", holds := fun s => s.posebniFederalniZakon = true }

/-- ZUP čl. 164 st. 2: "Kad je u pitanju sticanje ili gubljenje prava, a postoji vjerovatnoća da su se te činjenice i
okolnosti naknadno izmijenile, ili ih na osnovu posebnih propisa treba posebno dokazati, službena osoba će tražiti da
stranka podnese posebne dokaze o tim činjenicama i okolnostima, ili će ih organ sam pribaviti." -/
def posebniDokazi : Exception Zahtjev :=
  { source := zup "čl. 164 st. 2", holds := fun s => s.posebnoDokazivanje = true }

/-- ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju
uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode
službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."; čl. 14: "Organ je dužan po službenoj
dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija." Recognition is decided by a rješenje of
a cantonal administrative body (ZUP čl. 1 st. 1; cantonal čl. 18, 19). -/
def neSmijeTraziti : Norm Zahtjev Postupanje :=
  { source := zup "čl. 158 st. 4; čl. 14",
    scope := fun s => s.podlijezePostupku = true ∧ s.vodiMinistarstvo = true ∧ s.sluzbenaEvidencija = true ∧
      s.moraPribaviti = true,
    exceptions := [posebniZakon, posebniDokazi],
    deontic := .duty fun s c => c ≠ .traziOdStranke ∧ (s.ocijenjenoPotrebnim = true → c = .pribavljaSamo) }

/-- A citizen born in Livno finished secondary school abroad and asks for recognition. The Ministry judges the document `i`
needed. The birth and the citizenship are in the municipality's registers; the applicant has no certificate at hand. -/
def witness (i : Isprava) : Zahtjev :=
  { podlijezePostupku := true, vodiMinistarstvo := true, isprava := i, ocijenjenoPotrebnim := true,
    sluzbenaEvidencija := true, moraPribaviti := true, posebnoDokazivanje := false, posebniFederalniZakon := false }

/-- For each of the two documents: čl. 8 st. 2 lets the Ministry ask the applicant for it, and the ZUP forbids that, as the
fact is in official records. The norms are of different legal orders and neither yields. -/
theorem conflict_at (i : Isprava) : GenuineConflictAt mozeTraziti neSmijeTraziti (witness i) := by
  refine ⟨⟨⟨by simp [mozeTraziti, witness], by simp [mozeTraziti]⟩,
    ⟨by simp [neSmijeTraziti, witness], by simp [neSmijeTraziti, posebniZakon, posebniDokazi, witness]⟩,
    .traziOdStranke, rfl, fun h => h.1 rfl⟩,
    unsettled_of_order_ne (by simp [mozeTraziti, neSmijeTraziti, zne, zup]) (fun h => h) (fun h => h)⟩

/-- The applicant born in Livno asked for a birth certificate (`witness .rodniList`). -/
theorem conflict : GenuineConflict mozeTraziti neSmijeTraziti :=
  ⟨witness .rodniList, conflict_at .rodniList⟩

/-- A fact in no official records of the bodies the ZUP speaks of (a birth recorded only abroad): no collision. -/
theorem no_collision_strana (s : Zahtjev) (h : s.sluzbenaEvidencija = false) :
    ¬ Collide mozeTraziti neSmijeTraziti s := by
  intro ⟨_, hb, _⟩
  have he := hb.1.2.2.1
  rw [h] at he
  cases he

end BihLaw.Findings.Bih1247CrossCheck
