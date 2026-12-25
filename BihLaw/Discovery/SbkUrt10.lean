import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkUrt10

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-urt-10.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK decree on working bodies čl. 10 st. 1–6: how the fee of a member is paid (monthly, quarterly, once or per case), by the kind of body.

* act: Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe, Službene novine Srednjobosanskog kantona 4/26; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: 4/26 as published (corpus/, MH-2073).
* situation: A member of a working body, by the kind of body, whether a permanent body of the Government was set up under a special regulation, and whether it is a coordination body of the canton in a project implementation team.
* measures: .
* feature `tijelo` (`stalnoVlade` (stalnog radnog tijela Vlade), `povremenoVlade` (povremenog radnog tijela Vlade), `stalnoOrgana` (stalnog radnog tijela kantonalnog tijela ili službe), `povremenoOrgana` (povremenog radnog tijela kantonalnog organa ili službe)): vrsta radnog tijela (čl. 10 st. 1: "Član stalnog radnog tijela Vlade").
* feature `poseban` (yes/no): radno tijelo je osnovano u skladu sa posebnim propisom (čl. 10 st. 2: "osnovano u skladu sa posebnim propisom").
* feature `koordinacija` (yes/no): koordinaciono tijelo na nivou kantona u implementacionom timu projekta (čl. 10 st. 3: "koordinacionog tijela na nivou Srednjobosanskog kantona, kao član implementacionog tima projekta").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every member of a working body: čl. 10 gives the fee for the four kinds of body of čl. 3 (čl. 9 st. 1: "članovima radnih tijela pripada naknada").
* exception read: čl. 10 st. 1 does not apply where poseban = true (čl. 10 st. 2: "Izuzetno, za stalno radno tijelo Vlade osnovano u skladu sa posebnim propisom"): st. 2 opens with 'Izuzetno' and takes the bodies set up under a special regulation out of the monthly fee
* reading: A member is paid for the work in one body on one basis; two bases for the same body clash (Outcomes.exact).
* reading: St. 3 is read as about a permanent body of the Government: čl. 3 item 1 lists 'koordinacije' among those bodies, and st. 3 asks for an appointment by the Government.
* reading: The ceiling is 320 KM in every paragraph that has one (st. 1, 3, 4, 5, 6), so only the basis can differ.
* not modelled (unsupported): čl. 10 st. 7, "pripada pravo na naknadu u visini od 50 % od visine naknade za člana radnog tijela": a share of another person's fee, not a basis; compared by hand (BIH-2991).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkUrt10

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe (Službene novine Srednjobosanskog kantona 4/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe",
    gazette := "Službene novine Srednjobosanskog kantona 4/26", article }

/-- vrsta radnog tijela (čl. 10 st. 1: "Član stalnog radnog tijela Vlade"). -/
inductive Body where
  /-- stalnog radnog tijela Vlade (čl. 10 st. 1) -/
  | stalnoVlade
  /-- povremenog radnog tijela Vlade (čl. 10 st. 4) -/
  | povremenoVlade
  /-- stalnog radnog tijela kantonalnog tijela ili službe (čl. 10 st. 5) -/
  | stalnoOrgana
  /-- povremenog radnog tijela kantonalnog organa ili službe (čl. 10 st. 6) -/
  | povremenoOrgana
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta radnog tijela (čl. 10 st. 1: "Član stalnog radnog tijela Vlade") -/
  tijelo : Body
  /-- radno tijelo je osnovano u skladu sa posebnim propisom (čl. 10 st. 2: "osnovano u skladu sa posebnim propisom") -/
  poseban : Bool
  /-- koordinaciono tijelo na nivou kantona u implementacionom timu projekta (čl. 10 st. 3: "koordinacionog tijela na nivou Srednjobosanskog kantona, kao član implementacionog tima projekta") -/
  koordinacija : Bool
  deriving DecidableEq, Repr

/-- tijelo = stalnoVlade, poseban = false, koordinacija = false -/
def a0 : Features := ⟨.stalnoVlade, false, false⟩
/-- tijelo = stalnoVlade, poseban = false, koordinacija = true -/
def a1 : Features := ⟨.stalnoVlade, false, true⟩
/-- tijelo = stalnoVlade, poseban = true, koordinacija = false -/
def a2 : Features := ⟨.stalnoVlade, true, false⟩
/-- tijelo = stalnoVlade, poseban = true, koordinacija = true -/
def a3 : Features := ⟨.stalnoVlade, true, true⟩
/-- tijelo = povremenoVlade, poseban = false, koordinacija = false -/
def a4 : Features := ⟨.povremenoVlade, false, false⟩
/-- tijelo = povremenoVlade, poseban = false, koordinacija = true -/
def a5 : Features := ⟨.povremenoVlade, false, true⟩
/-- tijelo = povremenoVlade, poseban = true, koordinacija = false -/
def a6 : Features := ⟨.povremenoVlade, true, false⟩
/-- tijelo = povremenoVlade, poseban = true, koordinacija = true -/
def a7 : Features := ⟨.povremenoVlade, true, true⟩
/-- tijelo = stalnoOrgana, poseban = false, koordinacija = false -/
def a8 : Features := ⟨.stalnoOrgana, false, false⟩
/-- tijelo = stalnoOrgana, poseban = false, koordinacija = true -/
def a9 : Features := ⟨.stalnoOrgana, false, true⟩
/-- tijelo = stalnoOrgana, poseban = true, koordinacija = false -/
def a10 : Features := ⟨.stalnoOrgana, true, false⟩
/-- tijelo = stalnoOrgana, poseban = true, koordinacija = true -/
def a11 : Features := ⟨.stalnoOrgana, true, true⟩
/-- tijelo = povremenoOrgana, poseban = false, koordinacija = false -/
def a12 : Features := ⟨.povremenoOrgana, false, false⟩
/-- tijelo = povremenoOrgana, poseban = false, koordinacija = true -/
def a13 : Features := ⟨.povremenoOrgana, false, true⟩
/-- tijelo = povremenoOrgana, poseban = true, koordinacija = false -/
def a14 : Features := ⟨.povremenoOrgana, true, false⟩
/-- tijelo = povremenoOrgana, poseban = true, koordinacija = true -/
def a15 : Features := ⟨.povremenoOrgana, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- what the fee is paid for: a month, a quarter, the finished task or a completed case. -/
inductive Outcome where
  /-- mjesečnu naknadu -/
  | mjesecno
  /-- po završenom predmetu -/
  | poPredmetu
  /-- tromjesečno -/
  | tromjesecno
  /-- jednokratnom iznosu -/
  | jednokratno
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 10 st. 1, its own conditions: "Član stalnog radnog tijela Vlade ostvaruje pravo na mjesečnu naknadu za rad u visini do 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), pod uslovima da je u toku mjeseca održana najmanje jedna sjednica radnog tijela i da je toj sjednici prisustvovao." -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.tijelo = .stalnoVlade), .always⟩], Outcome.mjesecno⟩
/-- čl. 10 st. 1 as the grid takes it, minus its exceptions (čl. 10 st. 2: "Izuzetno, za stalno radno tijelo Vlade osnovano u skladu sa posebnim propisom"). -/
def g10_1 : FRule Features Outcome := c10_1.minus [(fun f => decide (f.poseban = true))]
/-- čl. 10 st. 2, its own conditions: "Izuzetno, za stalno radno tijelo Vlade osnovano u skladu sa posebnim propisom naknada za rad ostvaruje se po završenom predmetu." -/
def c10_2 : FRule Features Outcome :=
  ⟨"čl. 10 st. 2", [⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.poseban = true), .always⟩], Outcome.poPredmetu⟩
def g10_2 : FRule Features Outcome := c10_2
/-- čl. 10 st. 3, its own conditions: "Član/zamjenik člana koordinacionog tijela na nivou Srednjobosanskog kantona, kao član implementacionog tima projekta koji se provode na nivou Srednjobosanskog kantona, koji je na tu poziciju imenovan aktom Vlade Srednjobosanskog kantona, ostvaruje pravo na naknadu u visini do 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka) tromjesečno, pod uslovom da je u tom periodu održana najmanje jedna sjednica tijela u koje je imenovan i da je toj sjednici prisustvovao, kao i da je rukovodiocu tijela ili Vladi podnio izvještaj (tromjesečni/polugodišnji/godišnji) o stanju u oblasti iz djelokruga tijela u koje su imenovani." -/
def c10_3 : FRule Features Outcome :=
  ⟨"čl. 10 st. 3", [⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.koordinacija = true), .always⟩], Outcome.tromjesecno⟩
def g10_3 : FRule Features Outcome := c10_3
/-- čl. 10 st. 4, its own conditions: "Član povremenog radnog tijela Vlade ostvaruje pravo na naknadu, nakon usvajanja izvještaja iz člana 7. ove Uredbe, u jednokratnom iznosu, koji ne može biti veći od 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), što utvrđuje Vlada, na prijedlog predsjednika radnog tijela, zavisno od složenosti oblasti za koju je obrazovano radno tijelo, potrebe rada na terenu, opseg različitih oblasti, opsega poslova i broja održanih sjednica." -/
def c10_4 : FRule Features Outcome :=
  ⟨"čl. 10 st. 4", [⟨fun f => decide (f.tijelo = .povremenoVlade), .always⟩], Outcome.jednokratno⟩
def g10_4 : FRule Features Outcome := c10_4
/-- čl. 10 st. 5, its own conditions: "Član stalnog radnog tijela kantonalnog tijela ili službe ostvaruje pravo na mjesečnu naknadu za rad u visini do 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), pod uslovima da je tokom mjeseca održana najmanje jedna sjednica radnog tijela i da je toj sjednici prisustvovao." -/
def c10_5 : FRule Features Outcome :=
  ⟨"čl. 10 st. 5", [⟨fun f => decide (f.tijelo = .stalnoOrgana), .always⟩], Outcome.mjesecno⟩
def g10_5 : FRule Features Outcome := c10_5
/-- čl. 10 st. 6, its own conditions: "Član povremenog radnog tijela kantonalnog organa ili službe ostvaruje pravo na naknadu, nakon usvajanja izvještaja iz člana 7. ove Uredbe, u jednokratnom iznosu koji ne može biti veći od 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), što utvrđuje rukovodilac, na prijedlog predsjednika radnog tijela, zavisno od složenosti oblasti za koju je obrazovano radno tijelo, opsega poslova, broja održanih sjednica, vremena provedenog na pripremi materijala iz nadležnosti komisije u prekovremenom radu ili u dane kada se ne radi." -/
def c10_6 : FRule Features Outcome :=
  ⟨"čl. 10 st. 6", [⟨fun f => decide (f.tijelo = .povremenoOrgana), .always⟩], Outcome.jednokratno⟩
def g10_6 : FRule Features Outcome := c10_6

def rules : List (FRule Features Outcome) :=
  [g10_1, g10_2, g10_3, g10_4, g10_5, g10_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every member of a working body: čl. 10 gives the fee for the four kinds of body of čl. 3. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 10 st. 1, its own conditions: "Član stalnog radnog tijela Vlade ostvaruje pravo na mjesečnu naknadu za rad u visini do 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), pod uslovima da je u toku mjeseca održana najmanje jedna sjednica radnog tijela i da je toj sjednici prisustvovao." -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.tijelo = .stalnoVlade), .always⟩], Outcome.mjesecno⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 10 st. 2, its own conditions: "Izuzetno, za stalno radno tijelo Vlade osnovano u skladu sa posebnim propisom naknada za rad ostvaruje se po završenom predmetu." -/
def c10_2 : FRule Features Outcome :=
  ⟨"čl. 10 st. 2", [⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.poseban = true), .always⟩], Outcome.poPredmetu⟩
def g10_2 : FRule Features Outcome := c10_2
/-- čl. 10 st. 3, its own conditions: "Član/zamjenik člana koordinacionog tijela na nivou Srednjobosanskog kantona, kao član implementacionog tima projekta koji se provode na nivou Srednjobosanskog kantona, koji je na tu poziciju imenovan aktom Vlade Srednjobosanskog kantona, ostvaruje pravo na naknadu u visini do 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka) tromjesečno, pod uslovom da je u tom periodu održana najmanje jedna sjednica tijela u koje je imenovan i da je toj sjednici prisustvovao, kao i da je rukovodiocu tijela ili Vladi podnio izvještaj (tromjesečni/polugodišnji/godišnji) o stanju u oblasti iz djelokruga tijela u koje su imenovani." -/
def c10_3 : FRule Features Outcome :=
  ⟨"čl. 10 st. 3", [⟨fun f => decide (f.tijelo = .stalnoVlade) && decide (f.koordinacija = true), .always⟩], Outcome.tromjesecno⟩
def g10_3 : FRule Features Outcome := c10_3
/-- čl. 10 st. 4, its own conditions: "Član povremenog radnog tijela Vlade ostvaruje pravo na naknadu, nakon usvajanja izvještaja iz člana 7. ove Uredbe, u jednokratnom iznosu, koji ne može biti veći od 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), što utvrđuje Vlada, na prijedlog predsjednika radnog tijela, zavisno od složenosti oblasti za koju je obrazovano radno tijelo, potrebe rada na terenu, opseg različitih oblasti, opsega poslova i broja održanih sjednica." -/
def c10_4 : FRule Features Outcome :=
  ⟨"čl. 10 st. 4", [⟨fun f => decide (f.tijelo = .povremenoVlade), .always⟩], Outcome.jednokratno⟩
def g10_4 : FRule Features Outcome := c10_4
/-- čl. 10 st. 5, its own conditions: "Član stalnog radnog tijela kantonalnog tijela ili službe ostvaruje pravo na mjesečnu naknadu za rad u visini do 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), pod uslovima da je tokom mjeseca održana najmanje jedna sjednica radnog tijela i da je toj sjednici prisustvovao." -/
def c10_5 : FRule Features Outcome :=
  ⟨"čl. 10 st. 5", [⟨fun f => decide (f.tijelo = .stalnoOrgana), .always⟩], Outcome.mjesecno⟩
def g10_5 : FRule Features Outcome := c10_5
/-- čl. 10 st. 6, its own conditions: "Član povremenog radnog tijela kantonalnog organa ili službe ostvaruje pravo na naknadu, nakon usvajanja izvještaja iz člana 7. ove Uredbe, u jednokratnom iznosu koji ne može biti veći od 320 KM (slovima: tri stotine dvadeset konvertibilnih maraka), što utvrđuje rukovodilac, na prijedlog predsjednika radnog tijela, zavisno od složenosti oblasti za koju je obrazovano radno tijelo, opsega poslova, broja održanih sjednica, vremena provedenog na pripremi materijala iz nadležnosti komisije u prekovremenom radu ili u dane kada se ne radi." -/
def c10_6 : FRule Features Outcome :=
  ⟨"čl. 10 st. 6", [⟨fun f => decide (f.tijelo = .povremenoOrgana), .always⟩], Outcome.jednokratno⟩
def g10_6 : FRule Features Outcome := c10_6

def rules : List (FRule Features Outcome) :=
  [g10_1, g10_2, g10_3, g10_4, g10_5, g10_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every member of a working body: čl. 10 gives the fee for the four kinds of body of čl. 3. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 10 st. 2", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 2")] := by decide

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

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c10_1 : Text.g10_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_2 : Text.g10_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_3 : Text.g10_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_4 : Text.g10_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_5 : Text.g10_5.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_5.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_6 : Text.g10_6.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_6.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 2"),
      ([], "čl. 10 st. 2", "čl. 10 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 10 st. 1", "čl. 10 st. 2"),
      ([], "čl. 10 st. 1", "čl. 10 st. 3"),
      ([], "čl. 10 st. 2", "čl. 10 st. 1"),
      ([], "čl. 10 st. 2", "čl. 10 st. 3"),
      ([], "čl. 10 st. 3", "čl. 10 st. 1"),
      ([], "čl. 10 st. 3", "čl. 10 st. 2")] := by decide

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

/-- Noexc, a9: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) = .none := by decide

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

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc, a8: every value of the domain has an outcome. -/
theorem noexc_gaps_8 : checkGaps (Noexc.schedule.at a8) Noexc.domain = .none := by decide

/-- Noexc, a9: every value of the domain has an outcome. -/
theorem noexc_gaps_9 : checkGaps (Noexc.schedule.at a9) Noexc.domain = .none := by decide

/-- Noexc, a10: every value of the domain has an outcome. -/
theorem noexc_gaps_10 : checkGaps (Noexc.schedule.at a10) Noexc.domain = .none := by decide

/-- Noexc, a11: every value of the domain has an outcome. -/
theorem noexc_gaps_11 : checkGaps (Noexc.schedule.at a11) Noexc.domain = .none := by decide

/-- Noexc, a12: every value of the domain has an outcome. -/
theorem noexc_gaps_12 : checkGaps (Noexc.schedule.at a12) Noexc.domain = .none := by decide

/-- Noexc, a13: every value of the domain has an outcome. -/
theorem noexc_gaps_13 : checkGaps (Noexc.schedule.at a13) Noexc.domain = .none := by decide

/-- Noexc, a14: every value of the domain has an outcome. -/
theorem noexc_gaps_14 : checkGaps (Noexc.schedule.at a14) Noexc.domain = .none := by decide

/-- Noexc, a15: every value of the domain has an outcome. -/
theorem noexc_gaps_15 : checkGaps (Noexc.schedule.at a15) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c10_1 : Noexc.g10_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c10_2 : Noexc.g10_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c10_3 : Noexc.g10_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c10_4 : Noexc.g10_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c10_5 : Noexc.g10_5.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_5.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c10_6 : Noexc.g10_6.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_6.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A member of a working body, by the kind of body, whether a permanent body of the Government was set up under a special regulation, and whether it is a coordination body of the canton in a project implementation team. -/
structure BodyMember where
  /-- vrsta radnog tijela -/
  tijelo : Body
  /-- radno tijelo je osnovano u skladu sa posebnim propisom -/
  poseban : Bool
  /-- koordinaciono tijelo na nivou kantona u implementacionom timu projekta -/
  koordinacija : Bool
  deriving DecidableEq, Repr

/-- The measures of a `BodyMember`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BodyMember where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.stalnoVlade, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `BodyMember`. -/
def feat (s : BodyMember) : Features := ⟨s.tijelo, s.poseban, s.koordinacija⟩

/-- čl. 10 st. 1, a duty with its exceptions čl. 10 st. 2. -/
abbrev n_c10_1 : Norm BodyMember Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 1") Text.c10_1 [(src "čl. 10 st. 2", fun f => decide (f.poseban = true))]

/-- čl. 10 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c10_3 : Norm BodyMember Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 3") Text.c10_3 []

/-- čl. 10 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c10_2 : Norm BodyMember Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 2") Text.c10_2 []

theorem collide_c10_1_c10_3 : Collide n_c10_1 n_c10_3 ⟨.stalnoVlade, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 st. 3 is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c10_3 : Settled n_c10_3 n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.stalnoVlade, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c10_3 : ¬ GenuineConflict n_c10_1 n_c10_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c10_3)

theorem collide_c10_2_c10_3 : Collide n_c10_2 n_c10_3 ⟨.stalnoVlade, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 2 only, one under čl. 10 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c10_2_c10_3 : GenuineConflictAt n_c10_2 n_c10_3 ⟨.stalnoVlade, true, true⟩ :=
  ⟨collide_c10_2_c10_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.stalnoVlade, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.stalnoVlade, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 10 st. 1 and čl. 10 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c10_1_c10_2 : ∀ s, ¬ Collide n_c10_1 n_c10_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.SbkUrt10
