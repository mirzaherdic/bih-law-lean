import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkOrg5

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-org-5.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK law on the organisation of the cantonal administration čl. 5, 6, 12, 16, 17: which body carries out an inspection that stays outside the inspection administration.

* act: Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona, Službene novine Srednjobosanskog kantona 15/12, 11/19; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: 15/12 with 11/19 applied; the correction 17/12 is missing.
* situation: One inspection within the competence of Srednjobosanski kanton that čl. 5, 6, 12, 16 or 17 names, by its field.
* measures: .
* feature `inspectionField` (`fire` (zaštiti od požara), `administrative` (upravne inspekcije), `education` (inspekcijski i stručno-pedagoški nadzor), `geodetic` (inspekcijskoga nadzora geodetskih poslova i u geodetskim obrtima)): oblast inspekcijskog nadzora (čl. 5: "inspekcijski nadzor u zaštiti od požara i eksplozija").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the act nowhere lists all inspections of the canton: čl. 14 st. 2 and 25 list those of the inspection administration, the other articles name single ones among tasks "utvrđene zakonom", so a domain would assume what is in question.
* reading: Each inspection is read as given to the one body named, so two bodies exclude each other (Outcomes.exact). That is a reading: the act does not say 'only', and FBiH 35/05 čl. 35 st. 1 tač. 1 b) is what asks for one body.
* reading: 'zaštiti od požara i eksplozija' (čl. 5) and 'zaštite od požara te vatrogastva' (čl. 16) share the fire protection; explosions (čl. 5 only) and the fire service (čl. 16 only) are left out of the field 'fire'; so is the inspection of protection and rescue, which only čl. 16 names.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkOrg5

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 15/12, 11/19). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19", article }

/-- oblast inspekcijskog nadzora (čl. 5: "inspekcijski nadzor u zaštiti od požara i eksplozija"). -/
inductive InspectionField where
  /-- zaštiti od požara (čl. 5) -/
  | fire
  /-- upravne inspekcije (čl. 6) -/
  | administrative
  /-- inspekcijski i stručno-pedagoški nadzor (čl. 12) -/
  | education
  /-- inspekcijskoga nadzora geodetskih poslova i u geodetskim obrtima (čl. 17) -/
  | geodetic
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- oblast inspekcijskog nadzora (čl. 5: "inspekcijski nadzor u zaštiti od požara i eksplozija") -/
  inspectionField : InspectionField
  deriving DecidableEq, Repr

/-- inspectionField = fire -/
def a0 : Features := ⟨.fire⟩
/-- inspectionField = administrative -/
def a1 : Features := ⟨.administrative⟩
/-- inspectionField = education -/
def a2 : Features := ⟨.education⟩
/-- inspectionField = geodetic -/
def a3 : Features := ⟨.geodetic⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body whose tasks the inspection is. -/
inductive Outcome where
  /-- Ministarstvo unutrašnjih poslova -/
  | mup
  /-- Kantonalna uprava za civilnu zaštitu -/
  | civilProtection
  /-- Ministarstvo pravosuđa i uprave -/
  | justice
  /-- Ministarstvo obrazovanja, nauke, mladih, kulture i sporta -/
  | education
  /-- Kantonalna uprava za geodetske i imovinskopravne poslove -/
  | geodetic
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5, its own conditions: "Ministarstvo unutrašnjih poslova obavlja upravne, stručne i druge poslove utvrđene zakonom koji se odnose na ostvarivanje nadležnosti Kantona u oblasti unutrašnjih poslova, i to: zaštitu ustavnoga poretka i sprečavanje ugrožavanja toga poretka te sigurnosti Federacije Bosne i Hercegovine i Kantona; zaštitu života i imovine te drugih prava i sloboda građana; sprečavanje i otkrivanje krivičnih djela organizovanoga kriminala i terorizma; stavljanje u promet opojnih droga i druga krivična djela; pronalaženje i hvatanje počinilaca krivičnih djela i njihovo privođenje nadležnim organima; kriminalističko-tehničko vještačenje; osiguranje određenih lica i zgrada Kantona; poslove u oblasti proizvodnje, prometa i skladištenja eksplozivnih, zapaljivih i ostalih opasnih materija; sigurnost, kontrolu i regulisanje saobraćaja na putevima; nabavljanje, držanje i nošenje oružja i municije; održavanje javnoga reda i mira; održavanje javnih skupova; poslove u vezi s agencijama za zaštitu ljudi i imovine te unutrašnje službe zaštite; poslove kontrole kretanja naoružanja i vojne opreme u Kantonu; promjenu ličnog imena te naknadne upise i ispravke podataka u matičnim knjigama; nadzor nad vođenjem matičnih knjiga; prebivalište i boravište građana; lične karte i JMB; registrovanje motornih vozila; vozačke dozvole; putne isprave; poslove u vezi s državljanstvom; organizovanje, naoružavanje, opremanje, osposobljavanje i usavršavanje policije; poslove sistema veze i kriptozaštite Ministarstva unutrašnjih poslova; školovanje, stručno osposobljavanje i usavršavanje kadrova za potrebe organa unutrašnjih poslova; pružanje pomoći radi otklanjanja posljedica u slučaju opće opasnosti prouzrokovane elementarnim nepogodama i epidemijama; inspekcijski nadzor u zaštiti od požara i eksplozija" -/
def c5 : FRule Features Outcome :=
  ⟨"čl. 5", [⟨fun f => decide (f.inspectionField = .fire), .always⟩], Outcome.mup⟩
def g5 : FRule Features Outcome := c5
/-- čl. 16, its own conditions: "Kantonalna uprava za civilnu zaštitu obavlja određene upravne i stručne poslove utvrđene zakonom koji se odnose na ostvarivanje nadležnosti Kantona u oblasti zaštite i spašavanja te inspekcije civilne zaštite, i to: organizovanje, pripremu i praćenje funkcionisanja zaštite i spašavanja na području Kantona; izradu procjene ugroženosti za područje Kantona; pripremanje programa razvoja zaštite i spašavanja od prirodnih i drugih nesreća u Kantonu; predlaganje plana zaštite od prirodnih i drugih nesreća u Kantonu; praćenje stanja priprema zaštite i spašavanja te predlaganja mjera za unapređenje organizovanja i osposobljavanja civilne zaštite Kantona i općina; organizovanje i praćenje realizovanja obuke nosilaca civilne zaštite; organizovanje i koordiniranje provođenja mjera zaštite i spašavanja te organizovanje i provođenje poslova zaštite od požara i vatrogastva; organizovanje Kantonalnog operativnog centra civilne zaštite te osiguravanje njegova rada; predlaganje programa zajedničkih i samostalnih vježbi i izradu elaborata za izvođenje vježbi pripadnika civilne zaštite, organa uprave, privrednih društava i drugih pravnih lica iz oblasti zaštite i spašavanja; predlaganje i preduzimanje mjera za popunu ljudstvom Kantonalnog štaba civilne zaštite, jedinica civilne zaštite i službi za zaštitu i spašavanje, te njihovo opremanje materijalno-tehničkim sredstvima; pripremanje propisa u oblasti zaštite i spašavanja iz nadležnosti Kantona; organizovanje i provođenje obuke stanovništva te pružanje pomoći općinskim službama za civilnu zaštitu u obavljanju poslova iz njihove nadležnosti; obavljanje inspekcijskoga nadzora iz oblasti zaštite i spašavanja, zaštite od požara te vatrogastva" -/
def c16 : FRule Features Outcome :=
  ⟨"čl. 16", [⟨fun f => decide (f.inspectionField = .fire), .always⟩], Outcome.civilProtection⟩
def g16 : FRule Features Outcome := c16
/-- čl. 6, its own conditions: "Ministarstvo pravosuđa i uprave obavlja upravne, stručne i druge poslove utvrđene zakonom koji se odnose na ostvarivanje nadležnosti Kantona u oblasti: pravosuđa, pravobranilaštva, uprave i lokalne samouprave; notarske službe; upravne inspekcije" -/
def c6 : FRule Features Outcome :=
  ⟨"čl. 6", [⟨fun f => decide (f.inspectionField = .administrative), .always⟩], Outcome.justice⟩
def g6 : FRule Features Outcome := c6
/-- čl. 12, its own conditions: "Ministarstvo obrazovanja, nauke, mladih, kulture i sporta obavlja upravne, stručne i druge poslove utvrđene zakonom koji se odnose na ostvarivanje nadležnosti Kantona u oblasti obrazovanja, nauke, pitanja mladih, kulture i sporta, i to: sistem predškolskog odgoja, osnovnoškolskog i srednjoškolskog odgoja i obrazovanja te visokog obrazovanja; naučnoistraživačke djelatnosti i naučnotehničke informacije i komunikacije; razvoj i unapređenje sporta i tjelesne kulture te bavljenje sportom i tjelesnom kulturom; pitanja mladih u vezi s poboljšanjem statusa mladih te objedinjavanje mjera i aktivnosti na poboljšanju statusa mladih u saradnji s drugim ministarstvima i organima uprave, kao i praćenje provođenja mjera iz strategije za mlade Kantona; razvoj i unapređenje kulture, kulturnog i umjetničkog stvaralaštva, kulturnoga života i kulturnih djelatnosti te javnog informisanja; provođenje i organizovanje polaganja vozačkog ispita; kontrolu nad provođenjem propisa o osposobljavanju kandidata za vozača motornih vozila; inspekcijski i stručno-pedagoški nadzor" -/
def c12 : FRule Features Outcome :=
  ⟨"čl. 12", [⟨fun f => decide (f.inspectionField = .education), .always⟩], Outcome.education⟩
def g12 : FRule Features Outcome := c12
/-- čl. 17, its own conditions: "Kantonalna uprava za geodetske i imovinskopravne poslove obavlja određene upravne i stručne poslove utvrđene zakonom koji se odnose na ostvarivanje nadležnosti Kantona u oblasti: premjera te uspostave i obnove katastra nekretnina; premjera te uspostave i obnove katastra komunalnih uređaja; registra prostornih jedinica; kartografisanja područja Kantona; baze podataka katastra nekretnina; komasacije zemljišta; inspekcijskoga nadzora geodetskih poslova i u geodetskim obrtima" -/
def c17 : FRule Features Outcome :=
  ⟨"čl. 17", [⟨fun f => decide (f.inspectionField = .geodetic), .always⟩], Outcome.geodetic⟩
def g17 : FRule Features Outcome := c17

def rules : List (FRule Features Outcome) :=
  [g5, g16, g6, g12, g17]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 5", "čl. 16"),
      ([], "čl. 16", "čl. 5")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

theorem text_reach_c5 : Text.g5.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c16 : Text.g16.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6 : Text.g6.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12 : Text.g12.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17 : Text.g17.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One inspection within the competence of Srednjobosanski kanton that čl. 5, 6, 12, 16 or 17 names, by its field. -/
structure CantonalInspection where
  /-- oblast inspekcijskog nadzora -/
  inspectionField : InspectionField
  deriving DecidableEq, Repr

/-- The measures of a `CantonalInspection`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CantonalInspection where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.fire⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `CantonalInspection`. -/
def feat (s : CantonalInspection) : Features := ⟨s.inspectionField⟩

/-- čl. 5, a duty with no exception written elsewhere. -/
abbrev n_c5 : Norm CantonalInspection Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5") Text.c5 []

/-- čl. 16, a duty with no exception written elsewhere. -/
abbrev n_c16 : Norm CantonalInspection Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16") Text.c16 []

theorem collide_c5_c16 : Collide n_c5 n_c16 ⟨.fire⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

end BihLaw.Discovery.SbkOrg5
