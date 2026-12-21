import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsZpu48

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-zpu-48.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS Zakon o prostornom uređenju čl. 48 st. 1, 2 and 4 tač. a–b: to which body the request for an urban planning consent goes, by the area of the works (one municipality, several municipalities of the Grad, several municipalities outside the Grad, or a municipality and the Grad), whether they are transport, communal or energy infrastructure, of significance for the Canton or of interest for the Grad.

* act: Zakon o prostornom uređenju Kantona Sarajevo, Službene novine Kantona Sarajevo 24/17, 1/18; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 24/17 with the Zakon o izmjeni i dopunama 1/18 applied (not an official consolidated text; čl. 48 and čl. 141 st. 1 as printed in 24/17, which 1/18 left unchanged).
* situation: A request for an urban planning consent (urbanistička saglasnost) for the construction of a building or infrastructure in Kanton Sarajevo whose useful area does not exceed 10 000 m2 (st. 4 tač. c and čl. 141 st. 1 tač. c are left out) and that is not a reconstruction, extension, upgrade, repair, conservation or change of use of a building the Ministry permitted (st. 4 tač. d), by the area of the works, whether they are transport, communal or energy infrastructure (st. 1 tač. b), of significance for the Canton (st. 4 tač. a, as the Assembly's act of st. 5 lists them) and of interest for the Grad (st. 2 tač. b, as the mayor's regulation of st. 3 lists them).
* measures: .
* feature `podrucje` (`jedna` (na području općine), `viseGrad` (na području dvije ili više općina u sastavu Grada), `viseVan` (na područjima dvije ili više općina koje nisu u sastavu Grada), `opcinaGrad` (na području općine i Grada)): the area of the works: one municipality, two or more municipalities of the Grad, two or more municipalities outside the Grad, or a municipality and the Grad (čl. 48 st. 4 tač. b: "izgradnju građevina na područjima dvije ili više općina koje nisu u sastavu Grada ili na području općine i Grada").
* feature `infra` (yes/no): transport, communal or energy infrastructure (čl. 48 st. 1 tač. b: "izgradnju saobraćajne, komunalne i energetske infrastrukture").
* feature `kanton` (yes/no): buildings or infrastructure of significance for the Canton (listed by the Assembly's act of st. 5) (čl. 48 st. 4 tač. a: "izgradnju građevina i infrastrukture od značaja za Kanton").
* feature `grad` (yes/no): buildings or works of interest for the Grad (listed by the mayor's regulation of st. 3) (čl. 48 st. 2 tač. b: "izgradnju građevina i vršenje radova od interesa za Grad").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: čl. 48 st. 1 tač. a gives every construction on the area of a municipality to the municipal mayor (every building lies on some municipality's area), so a gap search over the features would list no case without a body.
* reading: Every situation is a request for an urban planning consent for new construction of a building whose useful area does not exceed 10 000 m2; the works of čl. 48 st. 4 tač. d (reconstruction and the like of buildings the Ministry permitted) and the buildings over 10 000 m2 (st. 4 tač. c, with the exception of čl. 141 st. 1 tač. c giving them to the municipal mayor) are left out and read by hand. Location information (st. 1 and 2 name it, st. 4 does not) is left out: the schedule compares the urban planning consent only, which all three paragraphs name.
* reading: čl. 48 st. 1 tač. a ('na području općine') is read as the residual rule for every construction, since every building lies on the area of some municipality; the more special items of st. 1, 2 and 4 are compared with it by their conditions (lex specialis).
* reading: čl. 48 st. 1 tač. b has two limbs, infrastructure on the area of one municipality and 'dio infrastrukture koji se odnosi na područje općine' (the part, in one municipality, of infrastructure that crosses municipal boundaries); together they reach every transport, communal or energy infrastructure, whatever its area, so the rule tests the infrastructure feature only. Its collisions with st. 2 tač. a and st. 4 tač. b (works on several municipalities) are reread: the second limb is written for exactly the infrastructure that crosses municipal boundaries and would have no case if those items took it.
* reading: 'od značaja za Kanton' (st. 4 tač. a) and 'od interesa za Grad' (st. 2 tač. b) are yes/no features fixed by the acts of st. 5 (the Assembly) and st. 3 (the mayor, after the Government's opinion), neither in corpus/; they are open terms, and every collision that rests on them holds only as those acts list the works.
* reading: The outcomes exclude each other for one request (Outcomes.exact): each item names the one body to which the request is submitted ('podnosi se') and which decides it (st. 6).
* not modelled (unsupported): čl. 48 st. 4 tač. d, "rekonstrukciju, dogradnju, nadziđivanje, sanaciju, konzervaciju, promjenu namjene za građevine za koje je postupak odobravanja građenja provelo Ministarstvo": works on existing buildings by who permitted them: another question than new construction, left out of the situation type.
* not modelled (unsupported): čl. 141 st. 1 tač. a, "donošenje lokacijske informacije, urbanističke saglasnosti, odobrenja za građenje i upotrebne dozvole za izgradnju građevina": the list of the cantonal tasks transferred to the municipal mayor, read with čl. 48 st. 1 (whose cases it transfers), not as a rule giving every construction to the mayor; not a separate rule of the grid.
* not modelled (unsupported): čl. 48 st. 4 tač. c, "izgradnju građevina čija je korisna površina preko 10.000 m2": buildings over 10 000 m2 go to the Ministry by st. 4 tač. c and to the municipal mayor, with the Ministry's consent, by čl. 141 st. 1 tač. c ('izuzetno d odredbi člana 48. stav (4)'); the probe with this feature and the exception (128 assignments, two variants) exceeded the Lean kernel's recursion limit, so the category was left out and read by hand (leads file: st. 2 tač. a against čl. 141 st. 1 tač. c).
* not modelled (unsupported): čl. 141 st. 1 tač. c, "izuzetno d odredbi člana 48. stav (4) ovog zakona i za izgradnju građevina čija je korisna površina preko 10 000 m2": with st. 4 tač. c (above), read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsZpu48

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju Kantona Sarajevo (Službene novine Kantona Sarajevo 24/17, 1/18). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

/-- the area of the works: one municipality, two or more municipalities of the Grad, two or more municipalities outside the Grad, or a municipality and the Grad (čl. 48 st. 4 tač. b: "izgradnju građevina na područjima dvije ili više općina koje nisu u sastavu Grada ili na području općine i Grada"). -/
inductive Area where
  /-- na području općine (čl. 48 st. 1 tač. b) -/
  | jedna
  /-- na području dvije ili više općina u sastavu Grada (čl. 48 st. 2 tač. a) -/
  | viseGrad
  /-- na područjima dvije ili više općina koje nisu u sastavu Grada (čl. 48 st. 4 tač. b) -/
  | viseVan
  /-- na području općine i Grada (čl. 48 st. 4 tač. b) -/
  | opcinaGrad
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the area of the works: one municipality, two or more municipalities of the Grad, two or more municipalities outside the Grad, or a municipality and the Grad (čl. 48 st. 4 tač. b: "izgradnju građevina na područjima dvije ili više općina koje nisu u sastavu Grada ili na području općine i Grada") -/
  podrucje : Area
  /-- transport, communal or energy infrastructure (čl. 48 st. 1 tač. b: "izgradnju saobraćajne, komunalne i energetske infrastrukture") -/
  infra : Bool
  /-- buildings or infrastructure of significance for the Canton (listed by the Assembly's act of st. 5) (čl. 48 st. 4 tač. a: "izgradnju građevina i infrastrukture od značaja za Kanton") -/
  kanton : Bool
  /-- buildings or works of interest for the Grad (listed by the mayor's regulation of st. 3) (čl. 48 st. 2 tač. b: "izgradnju građevina i vršenje radova od interesa za Grad") -/
  grad : Bool
  deriving DecidableEq, Repr

/-- podrucje = jedna, infra = false, kanton = false, grad = false -/
def a0 : Features := ⟨.jedna, false, false, false⟩
/-- podrucje = jedna, infra = false, kanton = false, grad = true -/
def a1 : Features := ⟨.jedna, false, false, true⟩
/-- podrucje = jedna, infra = false, kanton = true, grad = false -/
def a2 : Features := ⟨.jedna, false, true, false⟩
/-- podrucje = jedna, infra = false, kanton = true, grad = true -/
def a3 : Features := ⟨.jedna, false, true, true⟩
/-- podrucje = jedna, infra = true, kanton = false, grad = false -/
def a4 : Features := ⟨.jedna, true, false, false⟩
/-- podrucje = jedna, infra = true, kanton = false, grad = true -/
def a5 : Features := ⟨.jedna, true, false, true⟩
/-- podrucje = jedna, infra = true, kanton = true, grad = false -/
def a6 : Features := ⟨.jedna, true, true, false⟩
/-- podrucje = jedna, infra = true, kanton = true, grad = true -/
def a7 : Features := ⟨.jedna, true, true, true⟩
/-- podrucje = viseGrad, infra = false, kanton = false, grad = false -/
def a8 : Features := ⟨.viseGrad, false, false, false⟩
/-- podrucje = viseGrad, infra = false, kanton = false, grad = true -/
def a9 : Features := ⟨.viseGrad, false, false, true⟩
/-- podrucje = viseGrad, infra = false, kanton = true, grad = false -/
def a10 : Features := ⟨.viseGrad, false, true, false⟩
/-- podrucje = viseGrad, infra = false, kanton = true, grad = true -/
def a11 : Features := ⟨.viseGrad, false, true, true⟩
/-- podrucje = viseGrad, infra = true, kanton = false, grad = false -/
def a12 : Features := ⟨.viseGrad, true, false, false⟩
/-- podrucje = viseGrad, infra = true, kanton = false, grad = true -/
def a13 : Features := ⟨.viseGrad, true, false, true⟩
/-- podrucje = viseGrad, infra = true, kanton = true, grad = false -/
def a14 : Features := ⟨.viseGrad, true, true, false⟩
/-- podrucje = viseGrad, infra = true, kanton = true, grad = true -/
def a15 : Features := ⟨.viseGrad, true, true, true⟩
/-- podrucje = viseVan, infra = false, kanton = false, grad = false -/
def a16 : Features := ⟨.viseVan, false, false, false⟩
/-- podrucje = viseVan, infra = false, kanton = false, grad = true -/
def a17 : Features := ⟨.viseVan, false, false, true⟩
/-- podrucje = viseVan, infra = false, kanton = true, grad = false -/
def a18 : Features := ⟨.viseVan, false, true, false⟩
/-- podrucje = viseVan, infra = false, kanton = true, grad = true -/
def a19 : Features := ⟨.viseVan, false, true, true⟩
/-- podrucje = viseVan, infra = true, kanton = false, grad = false -/
def a20 : Features := ⟨.viseVan, true, false, false⟩
/-- podrucje = viseVan, infra = true, kanton = false, grad = true -/
def a21 : Features := ⟨.viseVan, true, false, true⟩
/-- podrucje = viseVan, infra = true, kanton = true, grad = false -/
def a22 : Features := ⟨.viseVan, true, true, false⟩
/-- podrucje = viseVan, infra = true, kanton = true, grad = true -/
def a23 : Features := ⟨.viseVan, true, true, true⟩
/-- podrucje = opcinaGrad, infra = false, kanton = false, grad = false -/
def a24 : Features := ⟨.opcinaGrad, false, false, false⟩
/-- podrucje = opcinaGrad, infra = false, kanton = false, grad = true -/
def a25 : Features := ⟨.opcinaGrad, false, false, true⟩
/-- podrucje = opcinaGrad, infra = false, kanton = true, grad = false -/
def a26 : Features := ⟨.opcinaGrad, false, true, false⟩
/-- podrucje = opcinaGrad, infra = false, kanton = true, grad = true -/
def a27 : Features := ⟨.opcinaGrad, false, true, true⟩
/-- podrucje = opcinaGrad, infra = true, kanton = false, grad = false -/
def a28 : Features := ⟨.opcinaGrad, true, false, false⟩
/-- podrucje = opcinaGrad, infra = true, kanton = false, grad = true -/
def a29 : Features := ⟨.opcinaGrad, true, false, true⟩
/-- podrucje = opcinaGrad, infra = true, kanton = true, grad = false -/
def a30 : Features := ⟨.opcinaGrad, true, true, false⟩
/-- podrucje = opcinaGrad, infra = true, kanton = true, grad = true -/
def a31 : Features := ⟨.opcinaGrad, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the body to which the request for the urban planning consent is submitted and which decides it (čl. 48 st. 6: the competent body in the sense of the act). -/
inductive Outcome where
  /-- općinskom načelniku -/
  | nacelnik
  /-- gradonačelniku -/
  | gradonacelnik
  /-- Ministarstvu -/
  | ministarstvo
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 48 st. 1 tač. a, its own conditions: "a) izgradnju građevina i vršenje drugih zahvata na području općine;" -/
def c48_1_a : FRule Features Outcome :=
  ⟨"čl. 48 st. 1 tač. a", [⟨fun _ => true, .always⟩], Outcome.nacelnik⟩
def g48_1_a : FRule Features Outcome := c48_1_a
/-- čl. 48 st. 1 tač. b, its own conditions: "b) izgradnju saobraćajne, komunalne i energetske infrastrukture na području općine ili za dio infrastrukture koji se odnosi na područje općine." -/
def c48_1_b : FRule Features Outcome :=
  ⟨"čl. 48 st. 1 tač. b", [⟨fun f => decide (f.infra = true), .always⟩], Outcome.nacelnik⟩
def g48_1_b : FRule Features Outcome := c48_1_b
/-- čl. 48 st. 2 tač. a, its own conditions: "a) izgradnju građevina na području dvije ili više općina u sastavu Grada;" -/
def c48_2_a : FRule Features Outcome :=
  ⟨"čl. 48 st. 2 tač. a", [⟨fun f => decide (f.podrucje = .viseGrad), .always⟩], Outcome.gradonacelnik⟩
def g48_2_a : FRule Features Outcome := c48_2_a
/-- čl. 48 st. 2 tač. b, its own conditions: "b) izgradnju građevina i vršenje radova od interesa za Grad." -/
def c48_2_b : FRule Features Outcome :=
  ⟨"čl. 48 st. 2 tač. b", [⟨fun f => decide (f.grad = true), .always⟩], Outcome.gradonacelnik⟩
def g48_2_b : FRule Features Outcome := c48_2_b
/-- čl. 48 st. 4 tač. a, its own conditions: "a) izgradnju građevina i infrastrukture od značaja za Kanton;" -/
def c48_4_a : FRule Features Outcome :=
  ⟨"čl. 48 st. 4 tač. a", [⟨fun f => decide (f.kanton = true), .always⟩], Outcome.ministarstvo⟩
def g48_4_a : FRule Features Outcome := c48_4_a
/-- čl. 48 st. 4 tač. b, its own conditions: "b) izgradnju građevina na područjima dvije ili više općina koje nisu u sastavu Grada ili na području općine i Grada;" | "b) izgradnju građevina na područjima dvije ili više općina koje nisu u sastavu Grada ili na području općine i Grada;" -/
def c48_4_b : FRule Features Outcome :=
  ⟨"čl. 48 st. 4 tač. b", [⟨fun f => decide (f.podrucje = .viseVan), .always⟩, ⟨fun f => decide (f.podrucje = .opcinaGrad), .always⟩], Outcome.ministarstvo⟩
def g48_4_b : FRule Features Outcome := c48_4_b

def rules : List (FRule Features Outcome) :=
  [g48_1_a, g48_1_b, g48_2_a, g48_2_b, g48_4_a, g48_4_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. a")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. a")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a16: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([], "čl. 48 st. 1 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. a", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. a"),
      ([], "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. a", "čl. 48 st. 2 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. a"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 1 tač. b"),
      ([], "čl. 48 st. 4 tač. b", "čl. 48 st. 2 tač. b")] := by decide

theorem text_reach_c48_1_a : Text.g48_1_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_1_b : Text.g48_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_2_a : Text.g48_2_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_2_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_2_b : Text.g48_2_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_2_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_4_a : Text.g48_4_a.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_4_a.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_4_b : Text.g48_4_b.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_4_b.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request for an urban planning consent (urbanistička saglasnost) for the construction of a building or infrastructure in Kanton Sarajevo whose useful area does not exceed 10 000 m2 (st. 4 tač. c and čl. 141 st. 1 tač. c are left out) and that is not a reconstruction, extension, upgrade, repair, conservation or change of use of a building the Ministry permitted (st. 4 tač. d), by the area of the works, whether they are transport, communal or energy infrastructure (st. 1 tač. b), of significance for the Canton (st. 4 tač. a, as the Assembly's act of st. 5 lists them) and of interest for the Grad (st. 2 tač. b, as the mayor's regulation of st. 3 lists them). -/
structure UrbanConsentRequest where
  /-- the area of the works: one municipality, two or more municipalities of the Grad, two or more municipalities outside the Grad, or a municipality and the Grad -/
  podrucje : Area
  /-- transport, communal or energy infrastructure -/
  infra : Bool
  /-- buildings or infrastructure of significance for the Canton (listed by the Assembly's act of st. 5) -/
  kanton : Bool
  /-- buildings or works of interest for the Grad (listed by the mayor's regulation of st. 3) -/
  grad : Bool
  deriving DecidableEq, Repr

/-- The measures of a `UrbanConsentRequest`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading UrbanConsentRequest where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.jedna, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `UrbanConsentRequest`. -/
def feat (s : UrbanConsentRequest) : Features := ⟨s.podrucje, s.infra, s.kanton, s.grad⟩

/-- čl. 48 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c48_1_a : Norm UrbanConsentRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 1 tač. a") Text.c48_1_a []

/-- čl. 48 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c48_2_b : Norm UrbanConsentRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 2 tač. b") Text.c48_2_b []

/-- čl. 48 st. 4 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c48_4_a : Norm UrbanConsentRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 4 tač. a") Text.c48_4_a []

/-- čl. 48 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c48_1_b : Norm UrbanConsentRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 1 tač. b") Text.c48_1_b []

/-- čl. 48 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c48_2_a : Norm UrbanConsentRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 2 tač. a") Text.c48_2_a []

/-- čl. 48 st. 4 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c48_4_b : Norm UrbanConsentRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 4 tač. b") Text.c48_4_b []

theorem collide_c48_1_a_c48_2_b : Collide n_c48_1_a n_c48_2_b ⟨.jedna, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 48 st. 2 tač. b is strictly narrower than čl. 48 st. 1 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c48_1_a_c48_2_b : Settled n_c48_2_b n_c48_1_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.jedna, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c48_1_a_c48_2_b : ¬ GenuineConflict n_c48_1_a n_c48_2_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c48_1_a_c48_2_b)

theorem collide_c48_1_a_c48_4_a : Collide n_c48_1_a n_c48_4_a ⟨.jedna, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 48 st. 4 tač. a is strictly narrower than čl. 48 st. 1 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c48_1_a_c48_4_a : Settled n_c48_4_a n_c48_1_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.jedna, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c48_1_a_c48_4_a : ¬ GenuineConflict n_c48_1_a n_c48_4_a :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c48_1_a_c48_4_a)

theorem collide_c48_2_b_c48_4_a : Collide n_c48_2_b n_c48_4_a ⟨.jedna, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 2 tač. b only, one under čl. 48 st. 4 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c48_2_b_c48_4_a : GenuineConflictAt n_c48_2_b n_c48_4_a ⟨.jedna, false, true, true⟩ :=
  ⟨collide_c48_2_b_c48_4_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.jedna, false, false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.jedna, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_b_c48_2_b : Collide n_c48_1_b n_c48_2_b ⟨.jedna, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 1 tač. b only, one under čl. 48 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c48_1_b_c48_2_b : GenuineConflictAt n_c48_1_b n_c48_2_b ⟨.jedna, true, false, true⟩ :=
  ⟨collide_c48_1_b_c48_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.jedna, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.jedna, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_b_c48_4_a : Collide n_c48_1_b n_c48_4_a ⟨.jedna, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 1 tač. b only, one under čl. 48 st. 4 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c48_1_b_c48_4_a : GenuineConflictAt n_c48_1_b n_c48_4_a ⟨.jedna, true, true, false⟩ :=
  ⟨collide_c48_1_b_c48_4_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.jedna, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.jedna, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_a_c48_2_a : Collide n_c48_1_a n_c48_2_a ⟨.viseGrad, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 48 st. 2 tač. a is strictly narrower than čl. 48 st. 1 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c48_1_a_c48_2_a : Settled n_c48_2_a n_c48_1_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.jedna, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c48_1_a_c48_2_a : ¬ GenuineConflict n_c48_1_a n_c48_2_a :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c48_1_a_c48_2_a)

theorem collide_c48_2_a_c48_4_a : Collide n_c48_2_a n_c48_4_a ⟨.viseGrad, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 2 tač. a only, one under čl. 48 st. 4 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c48_2_a_c48_4_a : GenuineConflictAt n_c48_2_a n_c48_4_a ⟨.viseGrad, false, true, false⟩ :=
  ⟨collide_c48_2_a_c48_4_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.viseGrad, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.jedna, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_b_c48_2_a : Collide n_c48_1_b n_c48_2_a ⟨.viseGrad, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 1 tač. b only, one under čl. 48 st. 2 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c48_1_b_c48_2_a : GenuineConflictAt n_c48_1_b n_c48_2_a ⟨.viseGrad, true, false, false⟩ :=
  ⟨collide_c48_1_b_c48_2_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.jedna, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.viseGrad, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_a_c48_4_b : Collide n_c48_1_a n_c48_4_b ⟨.viseVan, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 48 st. 4 tač. b is strictly narrower than čl. 48 st. 1 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c48_1_a_c48_4_b : Settled n_c48_4_b n_c48_1_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.jedna, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c48_1_a_c48_4_b : ¬ GenuineConflict n_c48_1_a n_c48_4_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c48_1_a_c48_4_b)

theorem collide_c48_2_b_c48_4_b : Collide n_c48_2_b n_c48_4_b ⟨.viseVan, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 2 tač. b only, one under čl. 48 st. 4 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c48_2_b_c48_4_b : GenuineConflictAt n_c48_2_b n_c48_4_b ⟨.viseVan, false, false, true⟩ :=
  ⟨collide_c48_2_b_c48_4_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.jedna, false, false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.viseVan, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_b_c48_4_b : Collide n_c48_1_b n_c48_4_b ⟨.viseVan, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 1 tač. b only, one under čl. 48 st. 4 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c48_1_b_c48_4_b : GenuineConflictAt n_c48_1_b n_c48_4_b ⟨.viseVan, true, false, false⟩ :=
  ⟨collide_c48_1_b_c48_4_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.jedna, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.viseVan, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.KsZpu48
