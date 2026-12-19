import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpd372

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpd-37-2.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o porezu na dohodak čl. 37 st. 3–7: where income tax on self-employment, property, capital and winnings is paid, by the kind of income, residence in the Federation, a registered self-employment and income from several different sources.

* act: Zakon o porezu na dohodak, Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; jurisdiction `fbih`, rank `law`;
  version: the corpus text (the Tax Administration's unofficial consolidation compared with and corrected to the Government register's texts of 10/08 … 65/13, MH-291; not an official consolidated text).
* situation: The income tax on one taxpayer's income of one kind other than employment (čl. 4 tač. 2–5, property split into immovable and movable as čl. 37 st. 4 splits it) for one tax period, by three yes/no facts: the taxpayer has a residence (prebivalište) in the Federation (čl. 37 st. 6), has a registered self-employment (čl. 37 st. 4), and the tax stems from income from several different sources (čl. 37 st. 7). Restricted to these kinds for every rule alike; income from employment is in fbih-zpd-37-1.
* measures: .
* feature `vrsta` (`samostalna` (samostalne djelatnosti), `nepokretna` (nepokretna imovina), `pokretna` (pokretnu imovinu), `kapital` (ulaganja kapitala), `igre` (nagradnim igrama i igrama na sreću)): vrsta dohotka (čl. 4, čl. 37 st. 4) (čl. 4: "Porezom na dohodak oporezuju se dohoci koje porezni obveznik ostvari od:").
* feature `prebivaliste` (yes/no): fizičko lice ima prebivalište na teritoriji Federacije (čl. 37 st. 6: "fizičkom licu koje nema prebivalište na teritoriji Federacije").
* feature `registracija` (yes/no): porezni obveznik ima registriranu samostalnu djelatnost (čl. 37 st. 4: "mjestu registracije samostalne djelatnosti").
* feature `vise` (yes/no): porez potiče od prihoda ostvarenih iz više različitih izvora (čl. 37 st. 7: "prihoda ostvarenih iz više različitih izvora").
* the search runs once per feature assignment (40, `assignments`), each a threshold grid.
* no gap search: čl. 37 does not say it gives a place for every tax; each kind of income is given a place by its paragraph (movable property by both branches of st. 4, winnings by both clauses of st. 6), so a gap search over these kinds would list nothing the reading does not; read by hand in the record.
* exception read: čl. 37 st. 6 clause 1 does not apply where prebivaliste = false (čl. 37 st. 6 clause 2: "kada se radi o fizičkom licu koje nema prebivalište na teritoriji Federacije"): the second clause of st. 6, joined by ', a kada se radi o', takes the winner without a residence in the Federation out of the first clause's place of residence and gives the payer's seat; read as the exception to the first clause, as its words say
* reading: The outcomes are places of payment, read as exclusive (Outcomes.exact): one tax is paid at one place. The place names are kept apart as the text writes them, so two names that point to the same office in a given case (the place of residence and the employer's seat in one municipality) still count as different.
* reading: St. 4's second clause ('za pokretnu imovinu mjesto plaćanja je prema mjestu registracije samostalne djelatnosti, odnosno prebivališta poreznog obveznika') is read as two rules: the place where the taxpayer's self-employment is registered where there is one, otherwise the place of residence ('odnosno' as the fallback, since a taxpayer without a registered self-employment has no place of registration). The first is cited by the clause, the second by the paragraph (a schedule cites each provision once).
* reading: The kinds are one category (one tax on one kind of income); 'nepokretna' and 'pokretna' are the two branches of st. 4's income from property and property rights.
* reading: St. 7 ('Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora') is written as one rule on the feature 'vise' with no other condition; whether it governs the tax the other paragraphs name (the tax 'utvrđen u skladu sa članom 27.' or 'sa čl. 29., 30. i 31.', withheld or paid in advance during the period) or only the tax on the income of several sources assessed in the annual return (čl. 35, 36) is read by hand for each raw collision.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpd372

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- vrsta dohotka (čl. 4, čl. 37 st. 4) (čl. 4: "Porezom na dohodak oporezuju se dohoci koje porezni obveznik ostvari od:"). -/
inductive Vrsta where
  /-- samostalne djelatnosti (čl. 4) -/
  | samostalna
  /-- nepokretna imovina (čl. 37 st. 4) -/
  | nepokretna
  /-- pokretnu imovinu (čl. 37 st. 4) -/
  | pokretna
  /-- ulaganja kapitala (čl. 4) -/
  | kapital
  /-- nagradnim igrama i igrama na sreću (čl. 4) -/
  | igre
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta dohotka (čl. 4, čl. 37 st. 4) (čl. 4: "Porezom na dohodak oporezuju se dohoci koje porezni obveznik ostvari od:") -/
  vrsta : Vrsta
  /-- fizičko lice ima prebivalište na teritoriji Federacije (čl. 37 st. 6: "fizičkom licu koje nema prebivalište na teritoriji Federacije") -/
  prebivaliste : Bool
  /-- porezni obveznik ima registriranu samostalnu djelatnost (čl. 37 st. 4: "mjestu registracije samostalne djelatnosti") -/
  registracija : Bool
  /-- porez potiče od prihoda ostvarenih iz više različitih izvora (čl. 37 st. 7: "prihoda ostvarenih iz više različitih izvora") -/
  vise : Bool
  deriving DecidableEq, Repr

/-- vrsta = samostalna, prebivaliste = false, registracija = false, vise = false -/
def a0 : Features := ⟨.samostalna, false, false, false⟩
/-- vrsta = samostalna, prebivaliste = false, registracija = false, vise = true -/
def a1 : Features := ⟨.samostalna, false, false, true⟩
/-- vrsta = samostalna, prebivaliste = false, registracija = true, vise = false -/
def a2 : Features := ⟨.samostalna, false, true, false⟩
/-- vrsta = samostalna, prebivaliste = false, registracija = true, vise = true -/
def a3 : Features := ⟨.samostalna, false, true, true⟩
/-- vrsta = samostalna, prebivaliste = true, registracija = false, vise = false -/
def a4 : Features := ⟨.samostalna, true, false, false⟩
/-- vrsta = samostalna, prebivaliste = true, registracija = false, vise = true -/
def a5 : Features := ⟨.samostalna, true, false, true⟩
/-- vrsta = samostalna, prebivaliste = true, registracija = true, vise = false -/
def a6 : Features := ⟨.samostalna, true, true, false⟩
/-- vrsta = samostalna, prebivaliste = true, registracija = true, vise = true -/
def a7 : Features := ⟨.samostalna, true, true, true⟩
/-- vrsta = nepokretna, prebivaliste = false, registracija = false, vise = false -/
def a8 : Features := ⟨.nepokretna, false, false, false⟩
/-- vrsta = nepokretna, prebivaliste = false, registracija = false, vise = true -/
def a9 : Features := ⟨.nepokretna, false, false, true⟩
/-- vrsta = nepokretna, prebivaliste = false, registracija = true, vise = false -/
def a10 : Features := ⟨.nepokretna, false, true, false⟩
/-- vrsta = nepokretna, prebivaliste = false, registracija = true, vise = true -/
def a11 : Features := ⟨.nepokretna, false, true, true⟩
/-- vrsta = nepokretna, prebivaliste = true, registracija = false, vise = false -/
def a12 : Features := ⟨.nepokretna, true, false, false⟩
/-- vrsta = nepokretna, prebivaliste = true, registracija = false, vise = true -/
def a13 : Features := ⟨.nepokretna, true, false, true⟩
/-- vrsta = nepokretna, prebivaliste = true, registracija = true, vise = false -/
def a14 : Features := ⟨.nepokretna, true, true, false⟩
/-- vrsta = nepokretna, prebivaliste = true, registracija = true, vise = true -/
def a15 : Features := ⟨.nepokretna, true, true, true⟩
/-- vrsta = pokretna, prebivaliste = false, registracija = false, vise = false -/
def a16 : Features := ⟨.pokretna, false, false, false⟩
/-- vrsta = pokretna, prebivaliste = false, registracija = false, vise = true -/
def a17 : Features := ⟨.pokretna, false, false, true⟩
/-- vrsta = pokretna, prebivaliste = false, registracija = true, vise = false -/
def a18 : Features := ⟨.pokretna, false, true, false⟩
/-- vrsta = pokretna, prebivaliste = false, registracija = true, vise = true -/
def a19 : Features := ⟨.pokretna, false, true, true⟩
/-- vrsta = pokretna, prebivaliste = true, registracija = false, vise = false -/
def a20 : Features := ⟨.pokretna, true, false, false⟩
/-- vrsta = pokretna, prebivaliste = true, registracija = false, vise = true -/
def a21 : Features := ⟨.pokretna, true, false, true⟩
/-- vrsta = pokretna, prebivaliste = true, registracija = true, vise = false -/
def a22 : Features := ⟨.pokretna, true, true, false⟩
/-- vrsta = pokretna, prebivaliste = true, registracija = true, vise = true -/
def a23 : Features := ⟨.pokretna, true, true, true⟩
/-- vrsta = kapital, prebivaliste = false, registracija = false, vise = false -/
def a24 : Features := ⟨.kapital, false, false, false⟩
/-- vrsta = kapital, prebivaliste = false, registracija = false, vise = true -/
def a25 : Features := ⟨.kapital, false, false, true⟩
/-- vrsta = kapital, prebivaliste = false, registracija = true, vise = false -/
def a26 : Features := ⟨.kapital, false, true, false⟩
/-- vrsta = kapital, prebivaliste = false, registracija = true, vise = true -/
def a27 : Features := ⟨.kapital, false, true, true⟩
/-- vrsta = kapital, prebivaliste = true, registracija = false, vise = false -/
def a28 : Features := ⟨.kapital, true, false, false⟩
/-- vrsta = kapital, prebivaliste = true, registracija = false, vise = true -/
def a29 : Features := ⟨.kapital, true, false, true⟩
/-- vrsta = kapital, prebivaliste = true, registracija = true, vise = false -/
def a30 : Features := ⟨.kapital, true, true, false⟩
/-- vrsta = kapital, prebivaliste = true, registracija = true, vise = true -/
def a31 : Features := ⟨.kapital, true, true, true⟩
/-- vrsta = igre, prebivaliste = false, registracija = false, vise = false -/
def a32 : Features := ⟨.igre, false, false, false⟩
/-- vrsta = igre, prebivaliste = false, registracija = false, vise = true -/
def a33 : Features := ⟨.igre, false, false, true⟩
/-- vrsta = igre, prebivaliste = false, registracija = true, vise = false -/
def a34 : Features := ⟨.igre, false, true, false⟩
/-- vrsta = igre, prebivaliste = false, registracija = true, vise = true -/
def a35 : Features := ⟨.igre, false, true, true⟩
/-- vrsta = igre, prebivaliste = true, registracija = false, vise = false -/
def a36 : Features := ⟨.igre, true, false, false⟩
/-- vrsta = igre, prebivaliste = true, registracija = false, vise = true -/
def a37 : Features := ⟨.igre, true, false, true⟩
/-- vrsta = igre, prebivaliste = true, registracija = true, vise = false -/
def a38 : Features := ⟨.igre, true, true, false⟩
/-- vrsta = igre, prebivaliste = true, registracija = true, vise = true -/
def a39 : Features := ⟨.igre, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the place by which the income tax is paid (čl. 37). -/
inductive Outcome where
  /-- prema mjestu prebivališta -/
  | prebivaliste
  /-- prema mjestu registracije -/
  | registracija
  /-- prema mjestu gdje se nepokretna imovina nalazi -/
  | nekretnina
  /-- prema mjestu gdje je takav prihod ostvaren -/
  | ostvaren
  /-- prema sjedištu isplatioca -/
  | isplatilac
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 37 st. 3, its own conditions: "Porez na dohodak od samostalne djelatnosti, koji je utvrđen u skladu sa čl. 29., 30. i 31. ovog Zakona, plaća se prema mjestu registracije djelatnosti." -/
def c37_3 : FRule Features Outcome :=
  ⟨"čl. 37 st. 3", [⟨fun f => decide (f.vrsta = .samostalna), .always⟩], Outcome.registracija⟩
def g37_3 : FRule Features Outcome := c37_3
/-- čl. 37 st. 4 clause 1, its own conditions: "Porez na dohodak od imovine i imovinskih prava plaća se u skladu sa članom 32. ovog Zakona prema mjestu gdje se nepokretna imovina nalazi" -/
def c37_4_k1 : FRule Features Outcome :=
  ⟨"čl. 37 st. 4 clause 1", [⟨fun f => decide (f.vrsta = .nepokretna), .always⟩], Outcome.nekretnina⟩
def g37_4_k1 : FRule Features Outcome := c37_4_k1
/-- čl. 37 st. 4 clause 2, its own conditions: "za pokretnu imovinu mjesto plaćanja je prema mjestu registracije samostalne djelatnosti" -/
def c37_4_k2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 4 clause 2", [⟨fun f => decide (f.vrsta = .pokretna) && decide (f.registracija = true), .always⟩], Outcome.registracija⟩
def g37_4_k2 : FRule Features Outcome := c37_4_k2
/-- čl. 37 st. 4, its own conditions: "za pokretnu imovinu mjesto plaćanja je prema mjestu registracije samostalne djelatnosti, odnosno prebivališta poreznog obveznika" -/
def c37_4 : FRule Features Outcome :=
  ⟨"čl. 37 st. 4", [⟨fun f => decide (f.vrsta = .pokretna) && decide (f.registracija = false), .always⟩], Outcome.prebivaliste⟩
def g37_4 : FRule Features Outcome := c37_4
/-- čl. 37 st. 5, its own conditions: "Porez na dohodak od ulaganja kapitala plaća se prema mjestu gdje je takav prihod ostvaren." -/
def c37_5 : FRule Features Outcome :=
  ⟨"čl. 37 st. 5", [⟨fun f => decide (f.vrsta = .kapital), .always⟩], Outcome.ostvaren⟩
def g37_5 : FRule Features Outcome := c37_5
/-- čl. 37 st. 6 clause 1, its own conditions: "Porez na dohodak od nagradnih igara i igara na sreću plaća se prema prebivalištu fizičkog lica kojem je isplaćen dobitak ostvaren učešćem u nagradnoj igri i/ili igri na sreću" -/
def c37_6_k1 : FRule Features Outcome :=
  ⟨"čl. 37 st. 6 clause 1", [⟨fun f => decide (f.vrsta = .igre), .always⟩], Outcome.prebivaliste⟩
/-- čl. 37 st. 6 clause 1 as the grid takes it, minus its exceptions (čl. 37 st. 6 clause 2: "kada se radi o fizičkom licu koje nema prebivalište na teritoriji Federacije"). -/
def g37_6_k1 : FRule Features Outcome := c37_6_k1.minus [(fun f => decide (f.prebivaliste = false))]
/-- čl. 37 st. 6 clause 2, its own conditions: "kada se radi o fizičkom licu koje nema prebivalište na teritoriji Federacije obračunati i obustavljeni porez na ostvareni dobitak plaća se prema sjedištu isplatioca" -/
def c37_6_k2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 6 clause 2", [⟨fun f => decide (f.vrsta = .igre) && decide (f.prebivaliste = false), .always⟩], Outcome.isplatilac⟩
def g37_6_k2 : FRule Features Outcome := c37_6_k2
/-- čl. 37 st. 7, its own conditions: "Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora plaća se prema mjestu prebivališta poreznog obveznika." -/
def c37_7 : FRule Features Outcome :=
  ⟨"čl. 37 st. 7", [⟨fun f => decide (f.vise = true), .always⟩], Outcome.prebivaliste⟩
def g37_7 : FRule Features Outcome := c37_7

def rules : List (FRule Features Outcome) :=
  [g37_3, g37_4_k1, g37_4_k2, g37_4, g37_5, g37_6_k1, g37_6_k2, g37_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 37 st. 3, its own conditions: "Porez na dohodak od samostalne djelatnosti, koji je utvrđen u skladu sa čl. 29., 30. i 31. ovog Zakona, plaća se prema mjestu registracije djelatnosti." -/
def c37_3 : FRule Features Outcome :=
  ⟨"čl. 37 st. 3", [⟨fun f => decide (f.vrsta = .samostalna), .always⟩], Outcome.registracija⟩
def g37_3 : FRule Features Outcome := c37_3
/-- čl. 37 st. 4 clause 1, its own conditions: "Porez na dohodak od imovine i imovinskih prava plaća se u skladu sa članom 32. ovog Zakona prema mjestu gdje se nepokretna imovina nalazi" -/
def c37_4_k1 : FRule Features Outcome :=
  ⟨"čl. 37 st. 4 clause 1", [⟨fun f => decide (f.vrsta = .nepokretna), .always⟩], Outcome.nekretnina⟩
def g37_4_k1 : FRule Features Outcome := c37_4_k1
/-- čl. 37 st. 4 clause 2, its own conditions: "za pokretnu imovinu mjesto plaćanja je prema mjestu registracije samostalne djelatnosti" -/
def c37_4_k2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 4 clause 2", [⟨fun f => decide (f.vrsta = .pokretna) && decide (f.registracija = true), .always⟩], Outcome.registracija⟩
def g37_4_k2 : FRule Features Outcome := c37_4_k2
/-- čl. 37 st. 4, its own conditions: "za pokretnu imovinu mjesto plaćanja je prema mjestu registracije samostalne djelatnosti, odnosno prebivališta poreznog obveznika" -/
def c37_4 : FRule Features Outcome :=
  ⟨"čl. 37 st. 4", [⟨fun f => decide (f.vrsta = .pokretna) && decide (f.registracija = false), .always⟩], Outcome.prebivaliste⟩
def g37_4 : FRule Features Outcome := c37_4
/-- čl. 37 st. 5, its own conditions: "Porez na dohodak od ulaganja kapitala plaća se prema mjestu gdje je takav prihod ostvaren." -/
def c37_5 : FRule Features Outcome :=
  ⟨"čl. 37 st. 5", [⟨fun f => decide (f.vrsta = .kapital), .always⟩], Outcome.ostvaren⟩
def g37_5 : FRule Features Outcome := c37_5
/-- čl. 37 st. 6 clause 1, its own conditions: "Porez na dohodak od nagradnih igara i igara na sreću plaća se prema prebivalištu fizičkog lica kojem je isplaćen dobitak ostvaren učešćem u nagradnoj igri i/ili igri na sreću" -/
def c37_6_k1 : FRule Features Outcome :=
  ⟨"čl. 37 st. 6 clause 1", [⟨fun f => decide (f.vrsta = .igre), .always⟩], Outcome.prebivaliste⟩
def g37_6_k1 : FRule Features Outcome := c37_6_k1
/-- čl. 37 st. 6 clause 2, its own conditions: "kada se radi o fizičkom licu koje nema prebivalište na teritoriji Federacije obračunati i obustavljeni porez na ostvareni dobitak plaća se prema sjedištu isplatioca" -/
def c37_6_k2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 6 clause 2", [⟨fun f => decide (f.vrsta = .igre) && decide (f.prebivaliste = false), .always⟩], Outcome.isplatilac⟩
def g37_6_k2 : FRule Features Outcome := c37_6_k2
/-- čl. 37 st. 7, its own conditions: "Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora plaća se prema mjestu prebivališta poreznog obveznika." -/
def c37_7 : FRule Features Outcome :=
  ⟨"čl. 37 st. 7", [⟨fun f => decide (f.vise = true), .always⟩], Outcome.prebivaliste⟩
def g37_7 : FRule Features Outcome := c37_7

def rules : List (FRule Features Outcome) :=
  [g37_3, g37_4_k1, g37_4_k2, g37_4, g37_5, g37_6_k1, g37_6_k2, g37_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 37 st. 4 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 2")] := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 37 st. 4 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 2")] := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Text, a26: no two rules give different outcomes for any value. -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) = .none := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Text, a30: no two rules give different outcomes for any value. -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) = .none := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) =
    .found [([], "čl. 37 st. 6 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 6 clause 2")] := by decide

/-- Text, a34: no two rules give different outcomes for any value. -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) = .none := by decide

/-- Text, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) =
    .found [([], "čl. 37 st. 6 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 6 clause 2")] := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: no two rules give different outcomes for any value. -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) = .none := by decide

/-- Text, a38: no two rules give different outcomes for any value. -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) = .none := by decide

/-- Text, a39: no two rules give different outcomes for any value. -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) = .none := by decide

theorem text_reach_c37_3 : Text.g37_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_4_k1 : Text.g37_4_k1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_4_k1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_4_k2 : Text.g37_4_k2.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_4_k2.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_4 : Text.g37_4.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_4.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_5 : Text.g37_5.Holds a24 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_5.cond a24) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_6_k1 : Text.g37_6_k1.Holds a36 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_6_k1.cond a36) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_6_k2 : Text.g37_6_k2.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_6_k2.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_7 : Text.g37_7.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_7.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 37 st. 3", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 3")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Noexc, a10: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) = .none := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Noexc, a14: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) = .none := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 37 st. 4 clause 1", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 1")] := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) = .none := by decide

/-- Noexc, a18: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) = .none := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 37 st. 4 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 2")] := by decide

/-- Noexc, a20: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) = .none := by decide

/-- Noexc, a21: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) = .none := by decide

/-- Noexc, a22: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) = .none := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 37 st. 4 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 4 clause 2")] := by decide

/-- Noexc, a24: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) = .none := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Noexc, a26: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) = .none := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Noexc, a28: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) = .none := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Noexc, a30: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) = .none := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 37 st. 5", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 5")] := by decide

/-- Noexc, a32: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_32 : checkOverlaps (Noexc.schedule.at a32) =
    .found [([], "čl. 37 st. 6 clause 1", "čl. 37 st. 6 clause 2"),
      ([], "čl. 37 st. 6 clause 2", "čl. 37 st. 6 clause 1")] := by decide

/-- Noexc, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_33 : checkOverlaps (Noexc.schedule.at a33) =
    .found [([], "čl. 37 st. 6 clause 1", "čl. 37 st. 6 clause 2"),
      ([], "čl. 37 st. 6 clause 2", "čl. 37 st. 6 clause 1"),
      ([], "čl. 37 st. 6 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 6 clause 2")] := by decide

/-- Noexc, a34: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_34 : checkOverlaps (Noexc.schedule.at a34) =
    .found [([], "čl. 37 st. 6 clause 1", "čl. 37 st. 6 clause 2"),
      ([], "čl. 37 st. 6 clause 2", "čl. 37 st. 6 clause 1")] := by decide

/-- Noexc, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_35 : checkOverlaps (Noexc.schedule.at a35) =
    .found [([], "čl. 37 st. 6 clause 1", "čl. 37 st. 6 clause 2"),
      ([], "čl. 37 st. 6 clause 2", "čl. 37 st. 6 clause 1"),
      ([], "čl. 37 st. 6 clause 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 6 clause 2")] := by decide

/-- Noexc, a36: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_36 : checkOverlaps (Noexc.schedule.at a36) = .none := by decide

/-- Noexc, a37: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_37 : checkOverlaps (Noexc.schedule.at a37) = .none := by decide

/-- Noexc, a38: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_38 : checkOverlaps (Noexc.schedule.at a38) = .none := by decide

/-- Noexc, a39: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_39 : checkOverlaps (Noexc.schedule.at a39) = .none := by decide

theorem noexc_reach_c37_3 : Noexc.g37_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_4_k1 : Noexc.g37_4_k1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_4_k1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_4_k2 : Noexc.g37_4_k2.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_4_k2.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_4 : Noexc.g37_4.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_4.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_5 : Noexc.g37_5.Holds a24 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_5.cond a24) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_6_k1 : Noexc.g37_6_k1.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_6_k1.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_6_k2 : Noexc.g37_6_k2.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_6_k2.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_7 : Noexc.g37_7.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_7.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The income tax on one taxpayer's income of one kind other than employment (čl. 4 tač. 2–5, property split into immovable and movable as čl. 37 st. 4 splits it) for one tax period, by three yes/no facts: the taxpayer has a residence (prebivalište) in the Federation (čl. 37 st. 6), has a registered self-employment (čl. 37 st. 4), and the tax stems from income from several different sources (čl. 37 st. 7). Restricted to these kinds for every rule alike; income from employment is in fbih-zpd-37-1. -/
structure OtherTax where
  /-- vrsta dohotka (čl. 4, čl. 37 st. 4) -/
  vrsta : Vrsta
  /-- fizičko lice ima prebivalište na teritoriji Federacije -/
  prebivaliste : Bool
  /-- porezni obveznik ima registriranu samostalnu djelatnost -/
  registracija : Bool
  /-- porez potiče od prihoda ostvarenih iz više različitih izvora -/
  vise : Bool
  deriving DecidableEq, Repr

/-- The measures of a `OtherTax`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading OtherTax where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.samostalna, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `OtherTax`. -/
def feat (s : OtherTax) : Features := ⟨s.vrsta, s.prebivaliste, s.registracija, s.vise⟩

/-- čl. 37 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c37_3 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 3") Text.c37_3 []

/-- čl. 37 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c37_7 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 7") Text.c37_7 []

/-- čl. 37 st. 4 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c37_4_k1 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 4 clause 1") Text.c37_4_k1 []

/-- čl. 37 st. 4 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c37_4_k2 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 4 clause 2") Text.c37_4_k2 []

/-- čl. 37 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c37_5 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 5") Text.c37_5 []

/-- čl. 37 st. 6 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c37_6_k2 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 6 clause 2") Text.c37_6_k2 []

/-- čl. 37 st. 6 clause 1, a duty with its exceptions čl. 37 st. 6 clause 2. -/
abbrev n_c37_6_k1 : Norm OtherTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 6 clause 1") Text.c37_6_k1 [(src "čl. 37 st. 6 clause 2", fun f => decide (f.prebivaliste = false))]

theorem collide_c37_3_c37_7 : Collide n_c37_3 n_c37_7 ⟨.samostalna, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 3 only, one under čl. 37 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c37_3_c37_7 : GenuineConflictAt n_c37_3 n_c37_7 ⟨.samostalna, false, false, true⟩ :=
  ⟨collide_c37_3_c37_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.samostalna, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.nepokretna, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c37_4_k1_c37_7 : Collide n_c37_4_k1 n_c37_7 ⟨.nepokretna, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 4 clause 1 only, one under čl. 37 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c37_4_k1_c37_7 : GenuineConflictAt n_c37_4_k1 n_c37_7 ⟨.nepokretna, false, false, true⟩ :=
  ⟨collide_c37_4_k1_c37_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.nepokretna, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.samostalna, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c37_4_k2_c37_7 : Collide n_c37_4_k2 n_c37_7 ⟨.pokretna, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 4 clause 2 only, one under čl. 37 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c37_4_k2_c37_7 : GenuineConflictAt n_c37_4_k2 n_c37_7 ⟨.pokretna, false, true, true⟩ :=
  ⟨collide_c37_4_k2_c37_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.pokretna, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.samostalna, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c37_5_c37_7 : Collide n_c37_5 n_c37_7 ⟨.kapital, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 5 only, one under čl. 37 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c37_5_c37_7 : GenuineConflictAt n_c37_5 n_c37_7 ⟨.kapital, false, false, true⟩ :=
  ⟨collide_c37_5_c37_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.kapital, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.samostalna, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c37_6_k2_c37_7 : Collide n_c37_6_k2 n_c37_7 ⟨.igre, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 6 clause 2 only, one under čl. 37 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c37_6_k2_c37_7 : GenuineConflictAt n_c37_6_k2 n_c37_7 ⟨.igre, false, false, true⟩ :=
  ⟨collide_c37_6_k2_c37_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.igre, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.samostalna, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 37 st. 6 clause 1 and čl. 37 st. 6 clause 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c37_6_k1_c37_6_k2 : ∀ s, ¬ Collide n_c37_6_k1 n_c37_6_k2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZpd372
