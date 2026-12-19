import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZod8

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zod-8.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o doprinosima čl. 8 st. 2 tač. a–g: the coefficient of the entrepreneur's contribution base, by the kind of self-employed activity, how its income is determined for income tax, and whether it is a low-accumulation traditional craft or taxi service.

* act: Zakon o doprinosima, Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25; jurisdiction `fbih`, rank `law`;
  version: the corpus text (the Tax Administration's unofficial consolidation corrected to the official texts of 35/98 … 33/25, MH-665; not an official consolidated text).
* situation: An entrepreneur (poduzetnik) whose contribution base is set by čl. 8 st. 2, by the kind of activity it carries on (free profession, craft, agriculture and forestry, sole trader), how it determines the income from that activity for income tax (business books, a lump sum, no income tax) and whether the activity is a low-accumulation traditional craft or taxi service of tač. d.
* measures: .
* feature `activity` (`slobodno` (samostalne djelatnosti slobodnog zanimanja), `obrt` (samostalne djelatnosti obrta), `poljo` (djelatnosti poljoprivrede i šumarstva), `trgovac` (djelatnosti trgovca pojedinca)): vrsta samostalne djelatnosti poduzetnika (čl. 8 st. 2: "Osnovica za obračun doprinosa poduzetnika je:").
* feature `method` (`knjige` (na osnovu poslovnih knjiga), `pausal` (prema paušalno utvrđenom dohotku), `bezPoreza` (ne plaća porez na dohodak)): način utvrđivanja dohotka za porez na dohodak (čl. 8 st. 2 tač. b: "dohodak utvrđuje na osnovu poslovnih knjiga").
* feature `trad` (yes/no): nisko akumulacijska djelatnost tradicionalnog esnafskog zanata ili taksi djelatnost (čl. 8 st. 2 tač. d: "za nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata utvrđene posebnim propisom i taksi djelatnosti").
* the search runs once per feature assignment (24, `assignments`), each a threshold grid.
* gap domain: every entrepreneur: st. 2 gives the contribution base of the entrepreneur ('Osnovica za obračun doprinosa poduzetnika je:'), and čl. 5 st. 3 al. 2–5 make the self-employed, farmers and sole traders payers of the contributions on that base (čl. 8 st. 2: "Osnovica za obračun doprinosa poduzetnika je:").
* exception read: čl. 8 st. 2 tač. c does not apply where trad = true (čl. 8 st. 2 tač. d: "izuzetno, množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 za poduzetnike koji samostalno obavljaju privrednu, profesionalnu ili drugu djelatnost kao osnovno zanimanje, za nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata utvrđene posebnim propisom i taksi djelatnosti"): tač. d opens 'izuzetno' and gives the craftsman who pays income tax on a lump sum (the case of tač. c) the coefficient 0,25 where the craft is a low-accumulation traditional craft or a taxi service: an exception to tač. c written in the next point, so tač. c is read for the other crafts only. The feature 'trad' says nothing of a free profession; a free profession with 'trad' true is not a situation the act describes (readings).
* reading: The seven points give one value, the coefficient of one entrepreneur's base; two different coefficients for one entrepreneur clash (Outcomes.exact). Tač. d and e both give 0,25, tač. f and g both 0,29: the same value, no clash.
* reading: The kind of activity and the way income is determined are read from each point's words: tač. a 'samostalne djelatnosti slobodnog zanimanja … na osnovu poslovnih knjiga'; tač. b 'samostalne djelatnosti obrta … na osnovu poslovnih knjiga'; tač. c 'samostalne djelatnosti obrta ili samostalne djelatnosti slobodnog zanimanja … prema paušalno utvrđenom dohotku' (two alternatives, `or`); tač. d a craft on a lump sum that is a low-accumulation traditional craft or a taxi service; tač. e agriculture and forestry with no income tax ('ne plaća porez na dohodak') or on a lump sum ('ili … paušalno', `or`); tač. f agriculture and forestry on books; tač. g a sole trader registered and on books.
* reading: Tač. d names 'nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata … i taksi djelatnosti' and requires 'samostalne djelatnosti obrta': it is read as a craft (activity obrt) with the feature 'trad'. The feature is independent of the activity in the grid; combinations the act does not describe (a free profession, a farm or a sole trader with 'trad' true) are read by hand in the record mh-675.
* reading: The enum of methods is the three the points name. Which combinations the income tax rules admit (a craft or a free profession always pays income tax, Zakon o porezu na dohodak čl. 12 and 31; a farmer only when a VAT payer, čl. 12 st. 5; a lump sum for sole traders retailing outside a shop, Pravilnik o primjeni čl. 52 st. 1 tač. d) is read by hand, not encoded: the grid lists every combination, and each gap is reread in the record.
* not modelled (unsupported): čl. 8 st. 1, "Osnovicu doprinosa iz člana 4. stav 2. tačka 2. ovog zakona čini plaća i druga lična primanja radnika": the base of the employer's contributions for employees: another situation (employees, not the entrepreneur's own base).
* not modelled (unsupported): čl. 8 st. 3, "Osnovica doprinosa za obveznike iz člana 5. stav 3. alineja 6. su primanja": the base of payers of other self-employment receipts: the receipts themselves (a computed value), another situation.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZod8

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o doprinosima (Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o doprinosima",
    gazette := "Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25", article }

/-- vrsta samostalne djelatnosti poduzetnika (čl. 8 st. 2: "Osnovica za obračun doprinosa poduzetnika je:"). -/
inductive Activity where
  /-- samostalne djelatnosti slobodnog zanimanja (čl. 8 st. 2 tač. a) -/
  | slobodno
  /-- samostalne djelatnosti obrta (čl. 8 st. 2 tač. b) -/
  | obrt
  /-- djelatnosti poljoprivrede i šumarstva (čl. 8 st. 2 tač. e) -/
  | poljo
  /-- djelatnosti trgovca pojedinca (čl. 8 st. 2 tač. g) -/
  | trgovac
  deriving DecidableEq, Repr

/-- način utvrđivanja dohotka za porez na dohodak (čl. 8 st. 2 tač. b: "dohodak utvrđuje na osnovu poslovnih knjiga"). -/
inductive Method where
  /-- na osnovu poslovnih knjiga (čl. 8 st. 2 tač. b) -/
  | knjige
  /-- prema paušalno utvrđenom dohotku (čl. 8 st. 2 tač. c) -/
  | pausal
  /-- ne plaća porez na dohodak (čl. 8 st. 2 tač. e) -/
  | bezPoreza
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta samostalne djelatnosti poduzetnika (čl. 8 st. 2: "Osnovica za obračun doprinosa poduzetnika je:") -/
  activity : Activity
  /-- način utvrđivanja dohotka za porez na dohodak (čl. 8 st. 2 tač. b: "dohodak utvrđuje na osnovu poslovnih knjiga") -/
  method : Method
  /-- nisko akumulacijska djelatnost tradicionalnog esnafskog zanata ili taksi djelatnost (čl. 8 st. 2 tač. d: "za nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata utvrđene posebnim propisom i taksi djelatnosti") -/
  trad : Bool
  deriving DecidableEq, Repr

/-- activity = slobodno, method = knjige, trad = false -/
def a0 : Features := ⟨.slobodno, .knjige, false⟩
/-- activity = slobodno, method = knjige, trad = true -/
def a1 : Features := ⟨.slobodno, .knjige, true⟩
/-- activity = slobodno, method = pausal, trad = false -/
def a2 : Features := ⟨.slobodno, .pausal, false⟩
/-- activity = slobodno, method = pausal, trad = true -/
def a3 : Features := ⟨.slobodno, .pausal, true⟩
/-- activity = slobodno, method = bezPoreza, trad = false -/
def a4 : Features := ⟨.slobodno, .bezPoreza, false⟩
/-- activity = slobodno, method = bezPoreza, trad = true -/
def a5 : Features := ⟨.slobodno, .bezPoreza, true⟩
/-- activity = obrt, method = knjige, trad = false -/
def a6 : Features := ⟨.obrt, .knjige, false⟩
/-- activity = obrt, method = knjige, trad = true -/
def a7 : Features := ⟨.obrt, .knjige, true⟩
/-- activity = obrt, method = pausal, trad = false -/
def a8 : Features := ⟨.obrt, .pausal, false⟩
/-- activity = obrt, method = pausal, trad = true -/
def a9 : Features := ⟨.obrt, .pausal, true⟩
/-- activity = obrt, method = bezPoreza, trad = false -/
def a10 : Features := ⟨.obrt, .bezPoreza, false⟩
/-- activity = obrt, method = bezPoreza, trad = true -/
def a11 : Features := ⟨.obrt, .bezPoreza, true⟩
/-- activity = poljo, method = knjige, trad = false -/
def a12 : Features := ⟨.poljo, .knjige, false⟩
/-- activity = poljo, method = knjige, trad = true -/
def a13 : Features := ⟨.poljo, .knjige, true⟩
/-- activity = poljo, method = pausal, trad = false -/
def a14 : Features := ⟨.poljo, .pausal, false⟩
/-- activity = poljo, method = pausal, trad = true -/
def a15 : Features := ⟨.poljo, .pausal, true⟩
/-- activity = poljo, method = bezPoreza, trad = false -/
def a16 : Features := ⟨.poljo, .bezPoreza, false⟩
/-- activity = poljo, method = bezPoreza, trad = true -/
def a17 : Features := ⟨.poljo, .bezPoreza, true⟩
/-- activity = trgovac, method = knjige, trad = false -/
def a18 : Features := ⟨.trgovac, .knjige, false⟩
/-- activity = trgovac, method = knjige, trad = true -/
def a19 : Features := ⟨.trgovac, .knjige, true⟩
/-- activity = trgovac, method = pausal, trad = false -/
def a20 : Features := ⟨.trgovac, .pausal, false⟩
/-- activity = trgovac, method = pausal, trad = true -/
def a21 : Features := ⟨.trgovac, .pausal, true⟩
/-- activity = trgovac, method = bezPoreza, trad = false -/
def a22 : Features := ⟨.trgovac, .bezPoreza, false⟩
/-- activity = trgovac, method = bezPoreza, trad = true -/
def a23 : Features := ⟨.trgovac, .bezPoreza, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the coefficient by which the average salary of čl. 6a st. 2 is multiplied to give the entrepreneur's monthly contribution base. -/
inductive Outcome where
  /-- koeficijenta 1,1 -/
  | k110
  /-- koeficijenta 0,65 -/
  | k065
  /-- koeficijenta 0,55 -/
  | k055
  /-- koeficijenta 0,25 -/
  | k025
  /-- koeficijenta 0,29 -/
  | k029
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8 st. 2 tač. a, its own conditions: "a) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 1,1 ukoliko poduzetnik na osnovu obavljanja samostalne djelatnosti slobodnog zanimanja, prema propisima o porezu na dohodak, dohodak sa tog osnova utvrđuje na osnovu poslovnih knjiga, u skladu sa propisima o porezu na dohodak;" -/
def c8_2_a : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. a", [⟨fun f => decide (f.activity = .slobodno) && decide (f.method = .knjige), .always⟩], Outcome.k110⟩
def g8_2_a : FRule Features Outcome := c8_2_a
/-- čl. 8 st. 2 tač. b, its own conditions: "b) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,65 ukoliko poduzetnik na osnovu obavljanja samostalne djelatnosti obrta, u skladu sa propisima o porezu na dohodak, dohodak utvrđuje na osnovu poslovnih knjiga;" -/
def c8_2_b : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. b", [⟨fun f => decide (f.activity = .obrt) && decide (f.method = .knjige), .always⟩], Outcome.k065⟩
def g8_2_b : FRule Features Outcome := c8_2_b
/-- čl. 8 st. 2 tač. c, its own conditions: "c) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,55 ukoliko osiguranik na osnovu obavljanja samostalne djelatnosti obrta ili samostalne djelatnosti slobodnog zanimanja, u skladu sa propisima o porezu na dohodak, dohodak sa tog osnova plaća prema paušalno utvrđenom dohotku;" | "c) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,55 ukoliko osiguranik na osnovu obavljanja samostalne djelatnosti obrta ili samostalne djelatnosti slobodnog zanimanja, u skladu sa propisima o porezu na dohodak, dohodak sa tog osnova plaća prema paušalno utvrđenom dohotku;" -/
def c8_2_c : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. c", [⟨fun f => decide (f.activity = .obrt) && decide (f.method = .pausal), .always⟩, ⟨fun f => decide (f.activity = .slobodno) && decide (f.method = .pausal), .always⟩], Outcome.k055⟩
/-- čl. 8 st. 2 tač. c as the grid takes it, minus its exceptions (čl. 8 st. 2 tač. d: "izuzetno, množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 za poduzetnike koji samostalno obavljaju privrednu, profesionalnu ili drugu djelatnost kao osnovno zanimanje, za nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata utvrđene posebnim propisom i taksi djelatnosti"). -/
def g8_2_c : FRule Features Outcome := c8_2_c.minus [(fun f => decide (f.trad = true))]
/-- čl. 8 st. 2 tač. d, its own conditions: "d) izuzetno, množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 za poduzetnike koji samostalno obavljaju privrednu, profesionalnu ili drugu djelatnost kao osnovno zanimanje, za nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata utvrđene posebnim propisom i taksi djelatnosti, ukoliko osiguranik na osnovu obavljanja samostalne djelatnosti obrta, u skladu sa propisima o porezu na dohodak, dohodak sa tog osnova plaća prema paušalno utvrđenom dohotku;" -/
def c8_2_d : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. d", [⟨fun f => decide (f.activity = .obrt) && decide (f.method = .pausal) && decide (f.trad = true), .always⟩], Outcome.k025⟩
def g8_2_d : FRule Features Outcome := c8_2_d
/-- čl. 8 st. 2 tač. e, its own conditions: "e) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 ukoliko poduzetnik na osnovu obavljanja djelatnosti poljoprivrede i šumarstva ne plaća porez na dohodak ili ukoliko porez na dohodak plaća prema paušalno utvrđenom dohotku;" | "e) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 ukoliko poduzetnik na osnovu obavljanja djelatnosti poljoprivrede i šumarstva ne plaća porez na dohodak ili ukoliko porez na dohodak plaća prema paušalno utvrđenom dohotku;" -/
def c8_2_e : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. e", [⟨fun f => decide (f.activity = .poljo) && decide (f.method = .bezPoreza), .always⟩, ⟨fun f => decide (f.activity = .poljo) && decide (f.method = .pausal), .always⟩], Outcome.k025⟩
def g8_2_e : FRule Features Outcome := c8_2_e
/-- čl. 8 st. 2 tač. f, its own conditions: "f) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,29 ukoliko poduzetnik na osnovu obavljanja djelatnosti poljoprivrede i šumarstva porez na dohodak, dohodak sa tog osnova utvrđuje na osnovu poslovnih knjiga, u skladu sa propisima o porezu na dohodak." -/
def c8_2_f : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. f", [⟨fun f => decide (f.activity = .poljo) && decide (f.method = .knjige), .always⟩], Outcome.k029⟩
def g8_2_f : FRule Features Outcome := c8_2_f
/-- čl. 8 st. 2 tač. g, its own conditions: "g) množenik prosječne plaće iz člana 6a. stav 2. i koeficijenta 0,29, ukoliko poduzetnik na osnovu obavljanja djelatnosti trgovca pojedinca koji je upisan u odgovarajući registar i dohodak sa tog osnova utvrđuje na osnovu poslovnih knjiga, u skladu sa propisima o porezu na dohodak." -/
def c8_2_g : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. g", [⟨fun f => decide (f.activity = .trgovac) && decide (f.method = .knjige), .always⟩], Outcome.k029⟩
def g8_2_g : FRule Features Outcome := c8_2_g

def rules : List (FRule Features Outcome) :=
  [g8_2_a, g8_2_b, g8_2_c, g8_2_d, g8_2_e, g8_2_f, g8_2_g]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every entrepreneur: st. 2 gives the contribution base of the entrepreneur ('Osnovica za obračun doprinosa poduzetnika je:'), and čl. 5 st. 3 al. 2–5 make the self-employed, farmers and sole traders payers of the contributions on that base. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 8 st. 2 tač. a, its own conditions: "a) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 1,1 ukoliko poduzetnik na osnovu obavljanja samostalne djelatnosti slobodnog zanimanja, prema propisima o porezu na dohodak, dohodak sa tog osnova utvrđuje na osnovu poslovnih knjiga, u skladu sa propisima o porezu na dohodak;" -/
def c8_2_a : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. a", [⟨fun f => decide (f.activity = .slobodno) && decide (f.method = .knjige), .always⟩], Outcome.k110⟩
def g8_2_a : FRule Features Outcome := c8_2_a
/-- čl. 8 st. 2 tač. b, its own conditions: "b) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,65 ukoliko poduzetnik na osnovu obavljanja samostalne djelatnosti obrta, u skladu sa propisima o porezu na dohodak, dohodak utvrđuje na osnovu poslovnih knjiga;" -/
def c8_2_b : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. b", [⟨fun f => decide (f.activity = .obrt) && decide (f.method = .knjige), .always⟩], Outcome.k065⟩
def g8_2_b : FRule Features Outcome := c8_2_b
/-- čl. 8 st. 2 tač. c, its own conditions: "c) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,55 ukoliko osiguranik na osnovu obavljanja samostalne djelatnosti obrta ili samostalne djelatnosti slobodnog zanimanja, u skladu sa propisima o porezu na dohodak, dohodak sa tog osnova plaća prema paušalno utvrđenom dohotku;" | "c) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,55 ukoliko osiguranik na osnovu obavljanja samostalne djelatnosti obrta ili samostalne djelatnosti slobodnog zanimanja, u skladu sa propisima o porezu na dohodak, dohodak sa tog osnova plaća prema paušalno utvrđenom dohotku;" -/
def c8_2_c : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. c", [⟨fun f => decide (f.activity = .obrt) && decide (f.method = .pausal), .always⟩, ⟨fun f => decide (f.activity = .slobodno) && decide (f.method = .pausal), .always⟩], Outcome.k055⟩
def g8_2_c : FRule Features Outcome := c8_2_c
/-- čl. 8 st. 2 tač. d, its own conditions: "d) izuzetno, množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 za poduzetnike koji samostalno obavljaju privrednu, profesionalnu ili drugu djelatnost kao osnovno zanimanje, za nisko akumulacijske djelatnosti tradicionalnih esnafskih zanata utvrđene posebnim propisom i taksi djelatnosti, ukoliko osiguranik na osnovu obavljanja samostalne djelatnosti obrta, u skladu sa propisima o porezu na dohodak, dohodak sa tog osnova plaća prema paušalno utvrđenom dohotku;" -/
def c8_2_d : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. d", [⟨fun f => decide (f.activity = .obrt) && decide (f.method = .pausal) && decide (f.trad = true), .always⟩], Outcome.k025⟩
def g8_2_d : FRule Features Outcome := c8_2_d
/-- čl. 8 st. 2 tač. e, its own conditions: "e) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 ukoliko poduzetnik na osnovu obavljanja djelatnosti poljoprivrede i šumarstva ne plaća porez na dohodak ili ukoliko porez na dohodak plaća prema paušalno utvrđenom dohotku;" | "e) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,25 ukoliko poduzetnik na osnovu obavljanja djelatnosti poljoprivrede i šumarstva ne plaća porez na dohodak ili ukoliko porez na dohodak plaća prema paušalno utvrđenom dohotku;" -/
def c8_2_e : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. e", [⟨fun f => decide (f.activity = .poljo) && decide (f.method = .bezPoreza), .always⟩, ⟨fun f => decide (f.activity = .poljo) && decide (f.method = .pausal), .always⟩], Outcome.k025⟩
def g8_2_e : FRule Features Outcome := c8_2_e
/-- čl. 8 st. 2 tač. f, its own conditions: "f) množenik prosječne plaće iz člana 6.a stav 2. i koeficijenta 0,29 ukoliko poduzetnik na osnovu obavljanja djelatnosti poljoprivrede i šumarstva porez na dohodak, dohodak sa tog osnova utvrđuje na osnovu poslovnih knjiga, u skladu sa propisima o porezu na dohodak." -/
def c8_2_f : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. f", [⟨fun f => decide (f.activity = .poljo) && decide (f.method = .knjige), .always⟩], Outcome.k029⟩
def g8_2_f : FRule Features Outcome := c8_2_f
/-- čl. 8 st. 2 tač. g, its own conditions: "g) množenik prosječne plaće iz člana 6a. stav 2. i koeficijenta 0,29, ukoliko poduzetnik na osnovu obavljanja djelatnosti trgovca pojedinca koji je upisan u odgovarajući registar i dohodak sa tog osnova utvrđuje na osnovu poslovnih knjiga, u skladu sa propisima o porezu na dohodak." -/
def c8_2_g : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. g", [⟨fun f => decide (f.activity = .trgovac) && decide (f.method = .knjige), .always⟩], Outcome.k029⟩
def g8_2_g : FRule Features Outcome := c8_2_g

def rules : List (FRule Features Outcome) :=
  [g8_2_a, g8_2_b, g8_2_c, g8_2_d, g8_2_e, g8_2_f, g8_2_g]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every entrepreneur: st. 2 gives the contribution base of the entrepreneur ('Osnovica za obračun doprinosa poduzetnika je:'), and čl. 5 st. 3 al. 2–5 make the self-employed, farmers and sole traders payers of the contributions on that base. -/
def domain : Condition := .always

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

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: values of the domain with no outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .found [[]] := by decide

/-- Text, a4: values of the domain with no outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .found [[]] := by decide

/-- Text, a5: values of the domain with no outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .found [[]] := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: values of the domain with no outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .found [[]] := by decide

/-- Text, a11: values of the domain with no outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .found [[]] := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text, a16: every value of the domain has an outcome. -/
theorem text_gaps_16 : checkGaps (Text.schedule.at a16) Text.domain = .none := by decide

/-- Text, a17: every value of the domain has an outcome. -/
theorem text_gaps_17 : checkGaps (Text.schedule.at a17) Text.domain = .none := by decide

/-- Text, a18: every value of the domain has an outcome. -/
theorem text_gaps_18 : checkGaps (Text.schedule.at a18) Text.domain = .none := by decide

/-- Text, a19: every value of the domain has an outcome. -/
theorem text_gaps_19 : checkGaps (Text.schedule.at a19) Text.domain = .none := by decide

/-- Text, a20: values of the domain with no outcome. -/
theorem text_gaps_20 : checkGaps (Text.schedule.at a20) Text.domain = .found [[]] := by decide

/-- Text, a21: values of the domain with no outcome. -/
theorem text_gaps_21 : checkGaps (Text.schedule.at a21) Text.domain = .found [[]] := by decide

/-- Text, a22: values of the domain with no outcome. -/
theorem text_gaps_22 : checkGaps (Text.schedule.at a22) Text.domain = .found [[]] := by decide

/-- Text, a23: values of the domain with no outcome. -/
theorem text_gaps_23 : checkGaps (Text.schedule.at a23) Text.domain = .found [[]] := by decide

theorem text_reach_c8_2_a : Text.g8_2_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2_b : Text.g8_2_b.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_b.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2_c : Text.g8_2_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2_d : Text.g8_2_d.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_d.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2_e : Text.g8_2_e.Holds a14 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_e.cond a14) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2_f : Text.g8_2_f.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_f.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2_g : Text.g8_2_g.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_g.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) = .none := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) = .none := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 8 st. 2 tač. c", "čl. 8 st. 2 tač. d"),
      ([], "čl. 8 st. 2 tač. d", "čl. 8 st. 2 tač. c")] := by decide

/-- Noexc, a10: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) = .none := by decide

/-- Noexc, a11: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) = .none := by decide

/-- Noexc, a12: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) = .none := by decide

/-- Noexc, a13: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) = .none := by decide

/-- Noexc, a14: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) = .none := by decide

/-- Noexc, a15: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) = .none := by decide

/-- Noexc, a16: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) = .none := by decide

/-- Noexc, a17: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) = .none := by decide

/-- Noexc, a18: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) = .none := by decide

/-- Noexc, a19: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) = .none := by decide

/-- Noexc, a20: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) = .none := by decide

/-- Noexc, a21: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) = .none := by decide

/-- Noexc, a22: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) = .none := by decide

/-- Noexc, a23: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) = .none := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: values of the domain with no outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .found [[]] := by decide

/-- Noexc, a5: values of the domain with no outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .found [[]] := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc, a8: every value of the domain has an outcome. -/
theorem noexc_gaps_8 : checkGaps (Noexc.schedule.at a8) Noexc.domain = .none := by decide

/-- Noexc, a9: every value of the domain has an outcome. -/
theorem noexc_gaps_9 : checkGaps (Noexc.schedule.at a9) Noexc.domain = .none := by decide

/-- Noexc, a10: values of the domain with no outcome. -/
theorem noexc_gaps_10 : checkGaps (Noexc.schedule.at a10) Noexc.domain = .found [[]] := by decide

/-- Noexc, a11: values of the domain with no outcome. -/
theorem noexc_gaps_11 : checkGaps (Noexc.schedule.at a11) Noexc.domain = .found [[]] := by decide

/-- Noexc, a12: every value of the domain has an outcome. -/
theorem noexc_gaps_12 : checkGaps (Noexc.schedule.at a12) Noexc.domain = .none := by decide

/-- Noexc, a13: every value of the domain has an outcome. -/
theorem noexc_gaps_13 : checkGaps (Noexc.schedule.at a13) Noexc.domain = .none := by decide

/-- Noexc, a14: every value of the domain has an outcome. -/
theorem noexc_gaps_14 : checkGaps (Noexc.schedule.at a14) Noexc.domain = .none := by decide

/-- Noexc, a15: every value of the domain has an outcome. -/
theorem noexc_gaps_15 : checkGaps (Noexc.schedule.at a15) Noexc.domain = .none := by decide

/-- Noexc, a16: every value of the domain has an outcome. -/
theorem noexc_gaps_16 : checkGaps (Noexc.schedule.at a16) Noexc.domain = .none := by decide

/-- Noexc, a17: every value of the domain has an outcome. -/
theorem noexc_gaps_17 : checkGaps (Noexc.schedule.at a17) Noexc.domain = .none := by decide

/-- Noexc, a18: every value of the domain has an outcome. -/
theorem noexc_gaps_18 : checkGaps (Noexc.schedule.at a18) Noexc.domain = .none := by decide

/-- Noexc, a19: every value of the domain has an outcome. -/
theorem noexc_gaps_19 : checkGaps (Noexc.schedule.at a19) Noexc.domain = .none := by decide

/-- Noexc, a20: values of the domain with no outcome. -/
theorem noexc_gaps_20 : checkGaps (Noexc.schedule.at a20) Noexc.domain = .found [[]] := by decide

/-- Noexc, a21: values of the domain with no outcome. -/
theorem noexc_gaps_21 : checkGaps (Noexc.schedule.at a21) Noexc.domain = .found [[]] := by decide

/-- Noexc, a22: values of the domain with no outcome. -/
theorem noexc_gaps_22 : checkGaps (Noexc.schedule.at a22) Noexc.domain = .found [[]] := by decide

/-- Noexc, a23: values of the domain with no outcome. -/
theorem noexc_gaps_23 : checkGaps (Noexc.schedule.at a23) Noexc.domain = .found [[]] := by decide

theorem noexc_reach_c8_2_a : Noexc.g8_2_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c8_2_b : Noexc.g8_2_b.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_b.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c8_2_c : Noexc.g8_2_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c8_2_d : Noexc.g8_2_d.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_d.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c8_2_e : Noexc.g8_2_e.Holds a14 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_e.cond a14) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c8_2_f : Noexc.g8_2_f.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_f.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c8_2_g : Noexc.g8_2_g.Holds a18 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g8_2_g.cond a18) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An entrepreneur (poduzetnik) whose contribution base is set by čl. 8 st. 2, by the kind of activity it carries on (free profession, craft, agriculture and forestry, sole trader), how it determines the income from that activity for income tax (business books, a lump sum, no income tax) and whether the activity is a low-accumulation traditional craft or taxi service of tač. d. -/
structure Entrepreneur where
  /-- vrsta samostalne djelatnosti poduzetnika -/
  activity : Activity
  /-- način utvrđivanja dohotka za porez na dohodak -/
  method : Method
  /-- nisko akumulacijska djelatnost tradicionalnog esnafskog zanata ili taksi djelatnost -/
  trad : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Entrepreneur`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Entrepreneur where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.slobodno, .knjige, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Entrepreneur`. -/
def feat (s : Entrepreneur) : Features := ⟨s.activity, s.method, s.trad⟩

/-- čl. 8 st. 2 tač. c, a duty with its exceptions čl. 8 st. 2 tač. d. -/
abbrev n_c8_2_c : Norm Entrepreneur Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 2 tač. c") Text.c8_2_c [(src "čl. 8 st. 2 tač. d", fun f => decide (f.trad = true))]

/-- čl. 8 st. 2 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c8_2_d : Norm Entrepreneur Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 2 tač. d") Text.c8_2_d []

/-- Without the exceptions čl. 8 st. 2 tač. c and čl. 8 st. 2 tač. d collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c8_2_c_c8_2_d : ∀ s, ¬ Collide n_c8_2_c n_c8_2_d s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZod8
