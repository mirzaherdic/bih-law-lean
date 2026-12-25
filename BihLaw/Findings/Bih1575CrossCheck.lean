import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1575, cross-check (MH-1436)

Second formalization, written without reading `BihLaw.Findings.Bih1575` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1436 and the texts in `corpus/`.

**The rulebook** (Pravilnik o načinu i uvjetima pružanja pravne pomoći, Narodne novine ŽZH 14/08 with 1/25 applied by
the project).

* čl. 7a st. 1: "Zahtjev za ostvarivanje prava na besplatnu pravnu pomoć, korisnici iz članka 1. točke a), b), c), d) i
  e) ovog Pravilnika, podnose Zavodu uz potrebnu dokumentaciju."
* st. 2: "a) Dokaz o prebivalištu na području Županije Zapadnohercegovačke za podnositelja zahtjeva, b) Dokaz o
  pripadnosti određenoj kategoriji braniteljske populacije, c) Dokaz o srodstvu, ukoliko se zahtjev odnosi na člana
  obitelji (Izvadak iz matične knjige rođenih, Izvadak iz matične knjige vjenčanih), d) Dokaz o zajedničkom kućanstvu
  … ukoliko se zahtjev odnosi na člana obitelji."; st. 3: "predaje se u originalu ili u ovjerenoj preslici"; st. 4: the
  Zavod grants the right "u slučaju da je zahtjev valjan i kompletan".
* čl. 5, for persons of poor means: "zahtijevat će se da ta osoba dostavi Zavodu dokaze o imovnom stanju, osim u
  slučajevima kada osumnjičenom odnosno optuženom branitelja postavlja sudac …"; čl. 6 st. 1: "Loše imovno stanje
  dokazuje se: - potvrdom centra za socijalni rad ili potvrdom nadležne gradske odnosno općinske službe socijalne skrbi,
  - uvjerenjem porezne uprave, - izjavom o obiteljskoj i materijalnoj situaciji."

**The ZUP** (Zakon o upravnom postupku, Službene novine Federacije BiH 2/98, 48/99, 61/22).

* čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."
* čl. 14: "Organ je dužan po službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija."
* Scope, čl. 1 st. 1: "organi uprave kantona … kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o
  pravima … građana".

**Why the ZUP governs the Zavod.** The cantonal Zakon o Županijskom zavodu za pravnu pomoć (5/08 … 26/24) čl. 2: "Zavod
je samostalna županijska upravna organizacija."; čl. 8a: its director decides on the request "posebnim rješenjem", with
an appeal to the ministry and an administrative dispute. A cantonal rule cannot depart from the ZUP: "dopunska pravila …
moraju biti sukladna ovom zakonu" (čl. 1 st. 2), and only a "posebnim federalnim zakonom" may regulate a question
otherwise (čl. 2).

**Why the facts are in official records.** Births and marriages: the registers are "osnovne službene evidencije o ličnim
stanjima građana" (FBiH Zakon o matičnim knjigama čl. 2 st. 1), kept by municipal and city administration bodies, and
their extracts "su javne isprave" (čl. 3 st. 1); čl. 6 st. 3 of that law repeats the duty to obtain such proof ex officio.
Residence: "Svaki nadležni organ … vodi i održava lokalnu evidenciju o prebivalištu" (state Zakon o prebivalištu i
boravištu čl. 11 st. 3), in the Federation the cantonal ministries of the interior (čl. 5 st. 1). Whether a fact
is in such a record is a condition of the situation here: a birth entered only in a foreign register is not.

**Readings.**

* The conduct is the Zavod's handling of a request: which documents it demands from the applicant, and which it
  obtains itself. The rulebook's duty is met only when every listed document is demanded from the applicant.
* Čl. 158 st. 4 forbids demanding that the party *obtain* ("pribavljaju") documents. An extract already in the
  applicant's hands is not obtained at the Zavod's demand, so the prohibition is written for documents not yet held; the
  duty to obtain the data ex officio has no such limit.
* The items of čl. 6 st. 1 are read as a cumulative list. The main theorem does not use it (its witness is on the route
  of čl. 7a); `conflict_poor_means` uses the tax certificate. The applicant's own statement is not a public document and
  is left out.
* The kinship proof is one document here (extracts from the registers of births and marriages).
-/

namespace BihLaw.Findings.Bih1575CrossCheck

open BihLaw

/-- The two routes to free legal aid (rulebook čl. 1). -/
inductive Route where
  /-- persons of čl. 1 a) to e): veterans, war invalids, decorated persons and their families; čl. 7a -/
  | veteranCategory
  /-- "osobama lošeg imovnog stanja", čl. 2, 5 and 6 -/
  | poorMeans
  deriving DecidableEq, Repr

/-- The documents of čl. 7a st. 2 and čl. 6 st. 1. -/
inductive Document where
  | residence            -- čl. 7a st. 2 a)
  | veteranStatus        -- čl. 7a st. 2 b)
  | registerExtract      -- čl. 7a st. 2 c)
  | sharedHousehold      -- čl. 7a st. 2 d)
  | socialServices       -- čl. 6 st. 1, first item
  | taxCertificate       -- čl. 6 st. 1, second item
  deriving DecidableEq, Repr

/-- A request for free legal aid. -/
structure Situation where
  route : Route
  /-- the request concerns a family member ("ukoliko se zahtjev odnosi na člana obitelji") -/
  familyMember : Bool
  /-- a judge appoints defence counsel for a suspect or accused (exception in čl. 5) -/
  appointedByCourt : Bool
  /-- the person is found, in the interview, possibly to be one the Zavod helps (čl. 5) -/
  interviewPositive : Bool
  /-- the body deciding is an administrative body of a canton deciding in an administrative matter (ZUP čl. 1 st. 1) -/
  cantonalAdministrativeMatter : Bool
  /-- an administrative body or an institution with public powers keeps an official record of the fact the
  document proves (ZUP čl. 158 st. 4, 169 st. 4) -/
  inOfficialRecord : Document → Bool
  /-- the applicant already holds the document -/
  alreadyHeld : Document → Bool

/-- How the Zavod handles the request. -/
structure Conduct where
  /-- the document is demanded from the applicant -/
  demanded : Document → Bool
  /-- the Zavod obtains the data the document proves ex officio -/
  obtainedExOfficio : Document → Bool

/-- The documents the rulebook makes the applicant submit. -/
def listed (s : Situation) : Document → Prop
  | .residence | .veteranStatus => s.route = .veteranCategory
  | .registerExtract | .sharedHousehold => s.route = .veteranCategory ∧ s.familyMember = true
  | .socialServices | .taxCertificate => s.route = .poorMeans

def rulebookSrc : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o načinu i uvjetima pružanja pravne pomoći"
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/08, 1/25"
    article := "čl. 7a st. 2, 3; čl. 5; čl. 6 st. 1" }

def zupSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
    article := "čl. 158 st. 4; čl. 14" }

/-- Rulebook čl. 7a st. 1 to 3 (persons of čl. 1 a) to e) submit the request "uz potrebnu dokumentaciju") and čl. 5 with
čl. 6 st. 1 (after the interview "zahtijevat će se da ta osoba dostavi Zavodu dokaze o imovnom stanju"). The
exception of čl. 5 for counsel appointed by a judge is kept as an `Exception`; it stands in the poor-means route only. -/
def applicantSubmits : Norm Situation Conduct :=
  { source := rulebookSrc
    scope := fun s => s.route = .veteranCategory ∨ (s.route = .poorMeans ∧ s.interviewPositive = true)
    exceptions := [{ source := { rulebookSrc with article := "čl. 5" }
                     holds := fun s => s.route = .poorMeans ∧ s.appointedByCourt = true }]
    deontic := .duty fun s c => ∀ d, listed s d → c.demanded d = true }

/-- ZUP čl. 158 st. 4 and čl. 14, in the scope of čl. 1 st. 1: for a fact in an official record, the party is not
made to obtain the document, and the body obtains the data itself. -/
def bodyObtains : Norm Situation Conduct :=
  { source := zupSrc
    scope := fun s => s.cantonalAdministrativeMatter = true
    deontic := .duty fun s c => ∀ d, s.inOfficialRecord d = true →
      (s.alreadyHeld d = false → c.demanded d = false) ∧ c.obtainedExOfficio d = true }

/-- The child of a fallen soldier applies; residence and birth are in official records; no document is held yet. -/
def witness : Situation :=
  { route := .veteranCategory, familyMember := true, appointedByCourt := false, interviewPositive := false
    cantonalAdministrativeMatter := true
    inOfficialRecord := fun d => d == .residence || d == .registerExtract
    alreadyHeld := fun _ => false }

/-- A person of poor means applies; the tax administration's record holds their income. -/
def witnessPoor : Situation :=
  { route := .poorMeans, familyMember := false, appointedByCourt := false, interviewPositive := true
    cantonalAdministrativeMatter := true
    inOfficialRecord := fun d => d == .taxCertificate
    alreadyHeld := fun _ => false }

/-- A bylaw of the canton and a law of the Federation, neither yielding: no reconciling rule. -/
theorem unsettled :
    ¬ Settled applicantSubmits bodyObtains ∧ ¬ Settled bodyObtains applicantSubmits :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Any listed document on a recorded fact that the applicant does not hold makes the two duties clash. -/
theorem clash_of {s : Situation} (d : Document) (hl : listed s d) (hr : s.inOfficialRecord d = true)
    (hh : s.alreadyHeld d = false) :
    Deontic.Clash applicantSubmits.deontic bodyObtains.deontic s := by
  intro c ⟨h1, h2⟩
  have a := h1 d hl
  have b := (h2 d hr).1 hh
  rw [a] at b
  cases b

/-- The child of a fallen soldier, resident in the canton and entered in the register of births of a municipality of the
Federation, asks the Zavod for free legal aid and holds no extract. Čl. 7a st. 2 c) of the rulebook makes the
applicant submit the extract; čl. 158 st. 4 of the ZUP forbids demanding it, and it with čl. 14 makes the Zavod obtain
the data. No handling of the request meets both. -/
theorem conflict : GenuineConflict applicantSubmits bodyObtains := by
  refine ⟨witness, ⟨⟨Or.inl rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  · intro e he
    cases he with
    | head => intro h; exact absurd h.1 (by decide)
    | tail _ h => cases h
  · exact clash_of .registerExtract ⟨rfl, rfl⟩ rfl rfl

/-- The same with the residence proof of čl. 7a st. 2 a). -/
theorem clash_residence : Deontic.Clash applicantSubmits.deontic bodyObtains.deontic witness :=
  clash_of .residence rfl rfl rfl

/-- The poor-means route: the tax administration's certificate of čl. 6 st. 1. -/
theorem conflict_poor_means : GenuineConflictAt applicantSubmits bodyObtains witnessPoor := by
  refine ⟨⟨⟨Or.inr ⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  · intro e he
    cases he with
    | head => intro h; exact absurd h.2 (by decide)
    | tail _ h => cases h
  · exact clash_of .taxCertificate rfl rfl rfl

/-- Control: where no listed fact is in an official record (a birth entered only abroad), the duties are compatible. -/
theorem compatible_without_record {s : Situation} (h : ∀ d, s.inOfficialRecord d = false) :
    ¬ Deontic.Clash applicantSubmits.deontic bodyObtains.deontic s := by
  intro hc
  exact hc ⟨fun _ => true, fun _ => true⟩ ⟨fun _ _ => rfl, fun d hd => by rw [h d] at hd; cases hd⟩

end BihLaw.Findings.Bih1575CrossCheck
