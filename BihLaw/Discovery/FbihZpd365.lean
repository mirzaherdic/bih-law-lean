import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpd365

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpd-36-5.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o porezu na dohodak čl. 36 st. 3 and st. 5: whether a taxpayer must file the annual income tax return, by its income from several kinds or several employers, direct foreign income, income with a prescribed return, the Tax Administration's request for more tax on salary, and the release of a taxpayer whose every income was taxed finally by withholding.

* act: Zakon o porezu na dohodak, Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; jurisdiction `fbih`, rank `law`;
  version: the corpus text (the Tax Administration's unofficial consolidation compared with and corrected to the Government register's texts of 10/08 … 65/13, MH-291; not an official consolidated text).
* situation: One income taxpayer (čl. 2) for one tax period, by six yes/no facts: income of several kinds of čl. 4, salary from two or more sources at once, income directly from abroad without a resident employer, income for which the act prescribes an annual return, the Tax Administration's request to pay more tax on salary (all čl. 36 st. 3), and only income on which the tax was withheld and is final by the act (st. 5). Independent here; which combinations occur is read by hand.
* measures: .
* feature `vise` (yes/no): ostvario oporezive dohotke iz više izvora iz čl. 4 (više vrsta dohotka) (čl. 36 st. 3: "ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona").
* feature `dva` (yes/no): dohodak od nesamostalne djelatnosti istovremeno iz dva ili više izvora (čl. 36 st. 3: "ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora").
* feature `inozemstvo` (yes/no): dohodak ostvaren direktno iz inozemstva, bez posredovanja rezidentnog poslodavca (čl. 36 st. 3: "dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca)").
* feature `propisana` (yes/no): ostvario dohodak za koji je ovim zakonom propisana obaveza podnošenja godišnje porezne prijave (čl. 36 st. 3: "ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave").
* feature `naknadno` (yes/no): Porezna uprava je zatražila da naknadno plati porez na osnovu nesamostalne djelatnosti (čl. 36 st. 3: "kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti").
* feature `konacni` (yes/no): ostvario samo dohotke na koje je porez po odbitku konačna porezna obaveza (čl. 36 st. 5: "ostvarili samo one dohotke za koje je obračunat, obustavljen i uplaćen porez po odbitku, a za koji je ovim Zakonom utvrđeno da se taj porez smatra konačnom poreznom obavezom").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: as in fbih-zpd-36-4: no paragraph of the act says it gives every taxpayer's filing an outcome; a taxpayer neither st. 3 nor st. 5 reaches is read by hand in the record.
* exception read: čl. 36 st. 5 does not apply where naknadno = true (čl. 36 st. 3: "kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti"): the last branch of čl. 36 st. 3 ('ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti') is read as an exception to the releases of st. 4 and st. 5: it is triggered only by the Tax Administration's request for more tax on salary, it would have effect almost only for taxpayers whom st. 4 or st. 5 otherwise release (every other taxpayer it reaches files under the other branches anyway), and a request for more tax on salary means the tax withheld was not the whole tax that st. 4's condition ('obračunao, obustavio i uplatio porez po odbitku, odnosno postupio u skladu sa čl. 27. i 28. stav (3)') and st. 5's ('konačnom poreznom obavezom') take as settled
* reading: The two outcomes exclude each other (Outcomes.exact): st. 3 is a duty to file ('dužan je podnijeti'); st. 4 ('nije dužan podnijeti') and st. 5 ('nisu dužni podnijeti') release from it, so a release meeting the duty is a permission conflict where both govern; two releases never clash, so st. 4 and st. 5, which give the same outcome, are not searched against each other.
* reading: The branches of st. 3, joined by 'odnosno', 'te onaj koji', 'kao i onaj koji' and 'ili kada', are alternatives, each sufficient (written as `or`); 'iz više izvora utvrđenih u članu 4.' is read as income of several of the five kinds of čl. 4, and 'iz dva ili više izvora' of salary as two or more employers or payers at once (the Pravilnik čl. 74 st. 3 tač. a: 'iz više radnih odnosa … kod više poslodavaca').
* reading: St. 5's list names 'član 27. stav (6)' (since 7/13 the short-work rule), as MH-664 read it (corpus/notes/fbih.md, 'Zakon o porezu na dohodak: čl. 27 st. 7 after 7/13'): which short-work tax is final is the scope of st. 5 read one way or the other, and is not a feature here; the feature 'konacni' says only that every income of the period is one the law makes final.
* reading: St. 5 is not written as an exception to st. 3: its pairs with the branches of st. 3 are searched raw and each collision is reread against the finality articles (čl. 27 st. 7, 30 st. 1, 32 st. 2–4, 33 st. 3, 34 st. 2: the finally taxed income 'ne unosi se u godišnju poreznu prijavu').
* reading: The features are independent in the search; which combinations occur is read by hand for each raw collision (direct foreign income from an employer that does not withhold in the Federation, income with a prescribed return that is never taxed finally by withholding).
* not modelled (unsupported): čl. 36 st. 4, "Zaposlenik koji je u poreznom periodu ostvario dohodak od nesamostalne djelatnosti samo kod jednog poslodavca i koji u istom poreznom periodu nije ostvario dohotke iz drugih izvora, nije dužan podnijeti godišnju poreznu prijavu, ako je poslodavac na sve plaće i oporezive naknade koje mu je isplatio u tom poreznom periodu obračunao, obustavio i uplatio porez po odbitku, odnosno postupio u skladu sa čl. 27. i 28. stav (3) ovog Zakona.": searched against st. 3 in fbih-zpd-36-4; st. 4 and st. 5 give the same outcome and never clash.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpd365

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ostvario oporezive dohotke iz više izvora iz čl. 4 (više vrsta dohotka) (čl. 36 st. 3: "ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona") -/
  vise : Bool
  /-- dohodak od nesamostalne djelatnosti istovremeno iz dva ili više izvora (čl. 36 st. 3: "ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora") -/
  dva : Bool
  /-- dohodak ostvaren direktno iz inozemstva, bez posredovanja rezidentnog poslodavca (čl. 36 st. 3: "dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca)") -/
  inozemstvo : Bool
  /-- ostvario dohodak za koji je ovim zakonom propisana obaveza podnošenja godišnje porezne prijave (čl. 36 st. 3: "ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave") -/
  propisana : Bool
  /-- Porezna uprava je zatražila da naknadno plati porez na osnovu nesamostalne djelatnosti (čl. 36 st. 3: "kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti") -/
  naknadno : Bool
  /-- ostvario samo dohotke na koje je porez po odbitku konačna porezna obaveza (čl. 36 st. 5: "ostvarili samo one dohotke za koje je obračunat, obustavljen i uplaćen porez po odbitku, a za koji je ovim Zakonom utvrđeno da se taj porez smatra konačnom poreznom obavezom") -/
  konacni : Bool
  deriving DecidableEq, Repr

/-- vise = false, dva = false, inozemstvo = false, propisana = false, naknadno = false, konacni = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = false, naknadno = false, konacni = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = false, naknadno = true, konacni = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = false, naknadno = true, konacni = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = true, naknadno = false, konacni = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = true, naknadno = false, konacni = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = true, naknadno = true, konacni = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- vise = false, dva = false, inozemstvo = false, propisana = true, naknadno = true, konacni = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = false, naknadno = false, konacni = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = false, naknadno = false, konacni = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = false, naknadno = true, konacni = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = false, naknadno = true, konacni = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = true, naknadno = false, konacni = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = true, naknadno = false, konacni = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = true, naknadno = true, konacni = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- vise = false, dva = false, inozemstvo = true, propisana = true, naknadno = true, konacni = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = false, naknadno = false, konacni = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = false, naknadno = false, konacni = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = false, naknadno = true, konacni = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = false, naknadno = true, konacni = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = true, naknadno = false, konacni = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = true, naknadno = false, konacni = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = true, naknadno = true, konacni = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- vise = false, dva = true, inozemstvo = false, propisana = true, naknadno = true, konacni = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = false, naknadno = false, konacni = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = false, naknadno = false, konacni = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = false, naknadno = true, konacni = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = false, naknadno = true, konacni = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = true, naknadno = false, konacni = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = true, naknadno = false, konacni = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = true, naknadno = true, konacni = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- vise = false, dva = true, inozemstvo = true, propisana = true, naknadno = true, konacni = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = false, naknadno = false, konacni = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = false, naknadno = false, konacni = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = false, naknadno = true, konacni = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = false, naknadno = true, konacni = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = true, naknadno = false, konacni = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = true, naknadno = false, konacni = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = true, naknadno = true, konacni = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- vise = true, dva = false, inozemstvo = false, propisana = true, naknadno = true, konacni = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = false, naknadno = false, konacni = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = false, naknadno = false, konacni = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = false, naknadno = true, konacni = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = false, naknadno = true, konacni = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = true, naknadno = false, konacni = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = true, naknadno = false, konacni = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = true, naknadno = true, konacni = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- vise = true, dva = false, inozemstvo = true, propisana = true, naknadno = true, konacni = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = false, naknadno = false, konacni = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = false, naknadno = false, konacni = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = false, naknadno = true, konacni = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = false, naknadno = true, konacni = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = true, naknadno = false, konacni = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = true, naknadno = false, konacni = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = true, naknadno = true, konacni = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- vise = true, dva = true, inozemstvo = false, propisana = true, naknadno = true, konacni = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = false, naknadno = false, konacni = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = false, naknadno = false, konacni = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = false, naknadno = true, konacni = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = false, naknadno = true, konacni = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = true, naknadno = false, konacni = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = true, naknadno = false, konacni = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = true, naknadno = true, konacni = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- vise = true, dva = true, inozemstvo = true, propisana = true, naknadno = true, konacni = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

/-- whether the taxpayer must file the annual income tax return (godišnja porezna prijava) for the tax period. -/
inductive Outcome where
  /-- dužan je -/
  | duzan
  /-- nije dužan -/
  | nije
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 36 st. 3, its own conditions: "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." -/
def c36_3 : FRule Features Outcome :=
  ⟨"čl. 36 st. 3", [⟨fun f => decide (f.vise = true), .always⟩, ⟨fun f => decide (f.dva = true), .always⟩, ⟨fun f => decide (f.inozemstvo = true), .always⟩, ⟨fun f => decide (f.propisana = true), .always⟩, ⟨fun f => decide (f.naknadno = true), .always⟩], Outcome.duzan⟩
def g36_3 : FRule Features Outcome := c36_3
/-- čl. 36 st. 5, its own conditions: "Godišnju poreznu prijavu nisu dužni podnijeti porezni obveznici koji su u poreznom periodu ostvarili samo one dohotke za koje je obračunat, obustavljen i uplaćen porez po odbitku, a za koji je ovim Zakonom utvrđeno da se taj porez smatra konačnom poreznom obavezom" -/
def c36_5 : FRule Features Outcome :=
  ⟨"čl. 36 st. 5", [⟨fun f => decide (f.konacni = true), .always⟩], Outcome.nije⟩
/-- čl. 36 st. 5 as the grid takes it, minus its exceptions (čl. 36 st. 3: "kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti"). -/
def g36_5 : FRule Features Outcome := c36_5.minus [(fun f => decide (f.naknadno = true))]

def rules : List (FRule Features Outcome) :=
  [g36_3, g36_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 36 st. 3, its own conditions: "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." | "Godišnju poreznu prijavu porezni obveznik dužan je podnijeti Poreznoj upravi ako je u poreznom periodu ostvario oporezive dohotke iz više izvora utvrđenih u članu 4. ovog Zakona, odnosno koji je ostvario dohodak na osnovu nesamostalne djelatnosti istovremeno iz dva ili više izvora, te onaj koji je dohodak ostvario direktno iz inozemstva (bez posredovanja rezidentnog poslodavca), kao i onaj koji je ostvario dohodak za koji je, prema ovom Zakonu, propisana obaveza podnošenja godišnje porezne prijave ili kada Porezna uprava zatraži od poreznog obveznika da naknadno plati porez na osnovu nesamostalne djelatnosti." -/
def c36_3 : FRule Features Outcome :=
  ⟨"čl. 36 st. 3", [⟨fun f => decide (f.vise = true), .always⟩, ⟨fun f => decide (f.dva = true), .always⟩, ⟨fun f => decide (f.inozemstvo = true), .always⟩, ⟨fun f => decide (f.propisana = true), .always⟩, ⟨fun f => decide (f.naknadno = true), .always⟩], Outcome.duzan⟩
def g36_3 : FRule Features Outcome := c36_3
/-- čl. 36 st. 5, its own conditions: "Godišnju poreznu prijavu nisu dužni podnijeti porezni obveznici koji su u poreznom periodu ostvarili samo one dohotke za koje je obračunat, obustavljen i uplaćen porez po odbitku, a za koji je ovim Zakonom utvrđeno da se taj porez smatra konačnom poreznom obavezom" -/
def c36_5 : FRule Features Outcome :=
  ⟨"čl. 36 st. 5", [⟨fun f => decide (f.konacni = true), .always⟩], Outcome.nije⟩
def g36_5 : FRule Features Outcome := c36_5

def rules : List (FRule Features Outcome) :=
  [g36_3, g36_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a26: no two rules give different outcomes for any value. -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) = .none := by decide

/-- Text, a27: no two rules give different outcomes for any value. -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) = .none := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a30: no two rules give different outcomes for any value. -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) = .none := by decide

/-- Text, a31: no two rules give different outcomes for any value. -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) = .none := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a34: no two rules give different outcomes for any value. -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) = .none := by decide

/-- Text, a35: no two rules give different outcomes for any value. -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) = .none := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a38: no two rules give different outcomes for any value. -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) = .none := by decide

/-- Text, a39: no two rules give different outcomes for any value. -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) = .none := by decide

/-- Text, a40: no two rules give different outcomes for any value. -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) = .none := by decide

/-- Text, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a42: no two rules give different outcomes for any value. -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) = .none := by decide

/-- Text, a43: no two rules give different outcomes for any value. -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) = .none := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a46: no two rules give different outcomes for any value. -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) = .none := by decide

/-- Text, a47: no two rules give different outcomes for any value. -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) = .none := by decide

/-- Text, a48: no two rules give different outcomes for any value. -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) = .none := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a50: no two rules give different outcomes for any value. -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) = .none := by decide

/-- Text, a51: no two rules give different outcomes for any value. -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) = .none := by decide

/-- Text, a52: no two rules give different outcomes for any value. -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) = .none := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a54: no two rules give different outcomes for any value. -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) = .none := by decide

/-- Text, a55: no two rules give different outcomes for any value. -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) = .none := by decide

/-- Text, a56: no two rules give different outcomes for any value. -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) = .none := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a58: no two rules give different outcomes for any value. -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) = .none := by decide

/-- Text, a59: no two rules give different outcomes for any value. -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) = .none := by decide

/-- Text, a60: no two rules give different outcomes for any value. -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) = .none := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Text, a62: no two rules give different outcomes for any value. -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) = .none := by decide

/-- Text, a63: no two rules give different outcomes for any value. -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) = .none := by decide

theorem text_reach_c36_3 : Text.g36_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_5 : Text.g36_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a10: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) = .none := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a14: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) = .none := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a18: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) = .none := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a20: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) = .none := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a22: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) = .none := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a24: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) = .none := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a26: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) = .none := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a28: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) = .none := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a30: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) = .none := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a32: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_32 : checkOverlaps (Noexc.schedule.at a32) = .none := by decide

/-- Noexc, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_33 : checkOverlaps (Noexc.schedule.at a33) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a34: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_34 : checkOverlaps (Noexc.schedule.at a34) = .none := by decide

/-- Noexc, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_35 : checkOverlaps (Noexc.schedule.at a35) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a36: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_36 : checkOverlaps (Noexc.schedule.at a36) = .none := by decide

/-- Noexc, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_37 : checkOverlaps (Noexc.schedule.at a37) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a38: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_38 : checkOverlaps (Noexc.schedule.at a38) = .none := by decide

/-- Noexc, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_39 : checkOverlaps (Noexc.schedule.at a39) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a40: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_40 : checkOverlaps (Noexc.schedule.at a40) = .none := by decide

/-- Noexc, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_41 : checkOverlaps (Noexc.schedule.at a41) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a42: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_42 : checkOverlaps (Noexc.schedule.at a42) = .none := by decide

/-- Noexc, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_43 : checkOverlaps (Noexc.schedule.at a43) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a44: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_44 : checkOverlaps (Noexc.schedule.at a44) = .none := by decide

/-- Noexc, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_45 : checkOverlaps (Noexc.schedule.at a45) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a46: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_46 : checkOverlaps (Noexc.schedule.at a46) = .none := by decide

/-- Noexc, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_47 : checkOverlaps (Noexc.schedule.at a47) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a48: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_48 : checkOverlaps (Noexc.schedule.at a48) = .none := by decide

/-- Noexc, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_49 : checkOverlaps (Noexc.schedule.at a49) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a50: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_50 : checkOverlaps (Noexc.schedule.at a50) = .none := by decide

/-- Noexc, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_51 : checkOverlaps (Noexc.schedule.at a51) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a52: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_52 : checkOverlaps (Noexc.schedule.at a52) = .none := by decide

/-- Noexc, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_53 : checkOverlaps (Noexc.schedule.at a53) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a54: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_54 : checkOverlaps (Noexc.schedule.at a54) = .none := by decide

/-- Noexc, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_55 : checkOverlaps (Noexc.schedule.at a55) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a56: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_56 : checkOverlaps (Noexc.schedule.at a56) = .none := by decide

/-- Noexc, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_57 : checkOverlaps (Noexc.schedule.at a57) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a58: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_58 : checkOverlaps (Noexc.schedule.at a58) = .none := by decide

/-- Noexc, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_59 : checkOverlaps (Noexc.schedule.at a59) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a60: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_60 : checkOverlaps (Noexc.schedule.at a60) = .none := by decide

/-- Noexc, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_61 : checkOverlaps (Noexc.schedule.at a61) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

/-- Noexc, a62: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_62 : checkOverlaps (Noexc.schedule.at a62) = .none := by decide

/-- Noexc, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_63 : checkOverlaps (Noexc.schedule.at a63) =
    .found [([], "čl. 36 st. 3", "čl. 36 st. 5"),
      ([], "čl. 36 st. 5", "čl. 36 st. 3")] := by decide

theorem noexc_reach_c36_3 : Noexc.g36_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c36_5 : Noexc.g36_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One income taxpayer (čl. 2) for one tax period, by six yes/no facts: income of several kinds of čl. 4, salary from two or more sources at once, income directly from abroad without a resident employer, income for which the act prescribes an annual return, the Tax Administration's request to pay more tax on salary (all čl. 36 st. 3), and only income on which the tax was withheld and is final by the act (st. 5). Independent here; which combinations occur is read by hand. -/
structure Taxpayer where
  /-- ostvario oporezive dohotke iz više izvora iz čl. 4 (više vrsta dohotka) -/
  vise : Bool
  /-- dohodak od nesamostalne djelatnosti istovremeno iz dva ili više izvora -/
  dva : Bool
  /-- dohodak ostvaren direktno iz inozemstva, bez posredovanja rezidentnog poslodavca -/
  inozemstvo : Bool
  /-- ostvario dohodak za koji je ovim zakonom propisana obaveza podnošenja godišnje porezne prijave -/
  propisana : Bool
  /-- Porezna uprava je zatražila da naknadno plati porez na osnovu nesamostalne djelatnosti -/
  naknadno : Bool
  /-- ostvario samo dohotke na koje je porez po odbitku konačna porezna obaveza -/
  konacni : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Taxpayer`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Taxpayer where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Taxpayer`. -/
def feat (s : Taxpayer) : Features := ⟨s.vise, s.dva, s.inozemstvo, s.propisana, s.naknadno, s.konacni⟩

/-- čl. 36 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c36_3 : Norm Taxpayer Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 36 st. 3") Text.c36_3 []

/-- čl. 36 st. 5, a duty with its exceptions čl. 36 st. 3. -/
abbrev n_c36_5 : Norm Taxpayer Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 36 st. 5") Text.c36_5 [(src "čl. 36 st. 3", fun f => decide (f.naknadno = true))]

theorem collide_c36_3_c36_5 : Collide n_c36_3 n_c36_5 ⟨false, false, false, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 36 st. 3 only, one under čl. 36 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c36_3_c36_5 : GenuineConflictAt n_c36_3 n_c36_5 ⟨false, false, false, true, false, true⟩ :=
  ⟨collide_c36_3_c36_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZpd365
