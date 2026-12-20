import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata61

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-61.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 6.1.3-6.1.6 and 6.1.8: the account each kind of compulsory insurance contribution of tač. 6.1.2 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 6.1.2.
* measures: .
* feature `kind` (`r1` (1. Doprinos za penzijsko i invalidsko osiguranje 712112), `r2` (2. Doprinos za penzijsko i invalidsko osiguranje na primitke od druge samostalne djelatnosti i povremenog samostalnog rada 712126), `r3` (3. Dodatni doprinos za penzijsko-invalidsko osiguranje 712114), `r4` (4. Doprinos za penzijsko i invalidsko osiguranje koje za nezaposlene osobe plaćaju kantonalne službe za zapošljavanje 712131), `r5` (5. Doprinos za zdravstveno osiguranje 712111), `r6` (6. Doprinos za zdravstveno osiguranje iz primitaka od druge samostalne djelatnosti i povremenog samostalnog rada 712116), `r7` (7. Doprinos za zdravstveno osiguranje poljoprivrednika 712132), `r8` (8. Dodatni doprinos za zdravstveno osiguranje 712115), `r9` (9. Doprinos za zdravstveno osiguranje koje za nezaposlene osobe plaćaju kantonalne službe za zapošljavanje 712133), `r10` (10. Doprinos za zdravstveno osiguranje licima kojima je priznat izbjeglički status 712134), `r11` (11. Doprinos za zdravstveno osiguranje koji plaćaju nadležni organi za osobe koje se nalaze u statusu socijalne potrebe 712135), `r12` (12. Doprinosi za zdravstveno osiguranje za borce i članove njihovih porodica čiji obračun i uplatu vrše nadležni organi u skladu sa propisima 712136), `r13` (13. Doprinos za zdravstveno osiguranje radnika na radu u inostranstvu 712191), `r14` (14. Doprinos za osiguranje od nezaposlenosti 712113), `r15` (15. Doprinos za penzijsko i invalidsko osiguranje lica osiguranih u određenim okolnostima 712127)): vrsta prihoda iz tačke 6.1.2. (čl. 6.1 st. 2: "6.1.2. Vrste javnih prihoda od doprinosa za obavezno i dodatno osiguranje su:").
* the search runs once per feature assignment (15, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 6.1.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 6.1 st. 2: "6.1.2. Vrste javnih prihoda od doprinosa za obavezno i dodatno osiguranje su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The outcome of 6.1.4 and 6.1.6 is named by the part paid to the cantonal institutions; the other part (10,2% to the Solidarity Fund, 30% to the Federal employment institute) belongs to the same rule.
* not modelled (unsupported): čl. 6.1 st. 4, "Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine, 89,8% iznosa se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine.": an exception within 6.1.4 for employees resident in the RS or the Brčko District (where their 89,8% part goes), on the same kinds; residence is not a feature of the table and no other rule reaches these kinds; read under semantic.
* not modelled (unsupported): čl. 6.1 st. 6, "Izuzetno, za zaposlenike sa prebivalištem u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine, 70% iznosa se uplaćuje u korist računa propisanih u Republici Srpskoj i Brčko Distriktu Bosne i Hercegovine.": the same exception within 6.1.6; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata61

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 6.1.2. (čl. 6.1 st. 2: "6.1.2. Vrste javnih prihoda od doprinosa za obavezno i dodatno osiguranje su:"). -/
inductive Kind where
  /-- 1. Doprinos za penzijsko i invalidsko osiguranje 712112 (čl. 6.1 st. 2) -/
  | r1
  /-- 2. Doprinos za penzijsko i invalidsko osiguranje na primitke od druge samostalne djelatnosti i povremenog samostalnog rada 712126 (čl. 6.1 st. 2) -/
  | r2
  /-- 3. Dodatni doprinos za penzijsko-invalidsko osiguranje 712114 (čl. 6.1 st. 2) -/
  | r3
  /-- 4. Doprinos za penzijsko i invalidsko osiguranje koje za nezaposlene osobe plaćaju kantonalne službe za zapošljavanje 712131 (čl. 6.1 st. 2) -/
  | r4
  /-- 5. Doprinos za zdravstveno osiguranje 712111 (čl. 6.1 st. 2) -/
  | r5
  /-- 6. Doprinos za zdravstveno osiguranje iz primitaka od druge samostalne djelatnosti i povremenog samostalnog rada 712116 (čl. 6.1 st. 2) -/
  | r6
  /-- 7. Doprinos za zdravstveno osiguranje poljoprivrednika 712132 (čl. 6.1 st. 2) -/
  | r7
  /-- 8. Dodatni doprinos za zdravstveno osiguranje 712115 (čl. 6.1 st. 2) -/
  | r8
  /-- 9. Doprinos za zdravstveno osiguranje koje za nezaposlene osobe plaćaju kantonalne službe za zapošljavanje 712133 (čl. 6.1 st. 2) -/
  | r9
  /-- 10. Doprinos za zdravstveno osiguranje licima kojima je priznat izbjeglički status 712134 (čl. 6.1 st. 2) -/
  | r10
  /-- 11. Doprinos za zdravstveno osiguranje koji plaćaju nadležni organi za osobe koje se nalaze u statusu socijalne potrebe 712135 (čl. 6.1 st. 2) -/
  | r11
  /-- 12. Doprinosi za zdravstveno osiguranje za borce i članove njihovih porodica čiji obračun i uplatu vrše nadležni organi u skladu sa propisima 712136 (čl. 6.1 st. 2) -/
  | r12
  /-- 13. Doprinos za zdravstveno osiguranje radnika na radu u inostranstvu 712191 (čl. 6.1 st. 2) -/
  | r13
  /-- 14. Doprinos za osiguranje od nezaposlenosti 712113 (čl. 6.1 st. 2) -/
  | r14
  /-- 15. Doprinos za penzijsko i invalidsko osiguranje lica osiguranih u određenim okolnostima 712127 (čl. 6.1 st. 2) -/
  | r15
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 6.1.2. (čl. 6.1 st. 2: "6.1.2. Vrste javnih prihoda od doprinosa za obavezno i dodatno osiguranje su:") -/
  kind : Kind
  deriving DecidableEq, Repr

/-- kind = r1 -/
def a0 : Features := ⟨.r1⟩
/-- kind = r2 -/
def a1 : Features := ⟨.r2⟩
/-- kind = r3 -/
def a2 : Features := ⟨.r3⟩
/-- kind = r4 -/
def a3 : Features := ⟨.r4⟩
/-- kind = r5 -/
def a4 : Features := ⟨.r5⟩
/-- kind = r6 -/
def a5 : Features := ⟨.r6⟩
/-- kind = r7 -/
def a6 : Features := ⟨.r7⟩
/-- kind = r8 -/
def a7 : Features := ⟨.r8⟩
/-- kind = r9 -/
def a8 : Features := ⟨.r9⟩
/-- kind = r10 -/
def a9 : Features := ⟨.r10⟩
/-- kind = r11 -/
def a10 : Features := ⟨.r11⟩
/-- kind = r12 -/
def a11 : Features := ⟨.r12⟩
/-- kind = r13 -/
def a12 : Features := ⟨.r13⟩
/-- kind = r14 -/
def a13 : Features := ⟨.r14⟩
/-- kind = r15 -/
def a14 : Features := ⟨.r15⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- računa javnih prihoda budžeta Federacije -/
  | fed
  /-- 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje -/
  | zdr
  /-- računa javnih prihoda Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine -/
  | zzofbih
  /-- 70% iznosa u korist računa javnih prihoda kantonalnih službi/zavoda za zapošljavanje -/
  | zap
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 6.1 st. 3, its own conditions: "6.1.3. Prihodi iz tačke 6.1.2. rbr 1. do 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije jednim nalogom, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." | "6.1.3. Prihodi iz tačke 6.1.2. rbr 1. do 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije jednim nalogom, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." | "6.1.3. Prihodi iz tačke 6.1.2. rbr 1. do 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije jednim nalogom, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." | "6.1.3. Prihodi iz tačke 6.1.2. rbr 1. do 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije jednim nalogom, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." -/
def c6d1_3 : FRule Features Outcome :=
  ⟨"čl. 6.1 st. 3", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.fed⟩
def g6d1_3 : FRule Features Outcome := c6d1_3
/-- čl. 6.1 st. 4, its own conditions: "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." | "6.1.4. Prihodi iz tačke 6.1.2. rbr 5. do 12. ovog pravilnika uplaćuju se: 89,8% iznosa u korist računa javnih prihoda budžeta kantonalnih zavoda za zdravstveno osiguranje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 10,2% iznosa jednim nalogom u korist računa Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine – izdvojena sredstva Fonda solidarnosti Federacije Bosne i Hercegovine prema Odluci o izdvajanju sredstava u Fond solidarnosti Federacije Bosne i Hercegovine za 2020. godinu ("Službene novine Federacije BiH", broj: 90/19) i primjenjuje se od 01.01.2020. godine." -/
def c6d1_4 : FRule Features Outcome :=
  ⟨"čl. 6.1 st. 4", [⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩, ⟨fun f => decide (f.kind = .r9), .always⟩, ⟨fun f => decide (f.kind = .r10), .always⟩, ⟨fun f => decide (f.kind = .r11), .always⟩, ⟨fun f => decide (f.kind = .r12), .always⟩], Outcome.zdr⟩
def g6d1_4 : FRule Features Outcome := c6d1_4
/-- čl. 6.1 st. 5, its own conditions: "6.1.5. Prihodi iz tačke 6.1.2. rbr 13. ovog pravilnika uplaćuju se u korist računa javnih prihoda Zavoda za zdravstveno osiguranje i reosiguranje Federacije Bosne i Hercegovine." -/
def c6d1_5 : FRule Features Outcome :=
  ⟨"čl. 6.1 st. 5", [⟨fun f => decide (f.kind = .r13), .always⟩], Outcome.zzofbih⟩
def g6d1_5 : FRule Features Outcome := c6d1_5
/-- čl. 6.1 st. 6, its own conditions: "6.1.6. Prihodi iz tačke 6.1.2. rbr 14. ovog pravilnika uplaćuju se: 70% iznosa u korist računa javnih prihoda kantonalnih službi/zavoda za zapošljavanje, a u platni nalog se unosi šifra općine prema prebivalištu zaposlenika, i 30% iznosa jednim nalogom u korist računa Federalnog zavoda za zapošljavanje Federacije Bosne i Hercegovine." -/
def c6d1_6 : FRule Features Outcome :=
  ⟨"čl. 6.1 st. 6", [⟨fun f => decide (f.kind = .r14), .always⟩], Outcome.zap⟩
def g6d1_6 : FRule Features Outcome := c6d1_6
/-- čl. 6.1 st. 8, its own conditions: "6.1.8. Prihodi iz tačke 6.1.2. rbr 15. koji se plaćaju u skladu sa članom 17. Zakona o penzijskom i invalidskom osiguranju ("Službene novine Federacije BiH", br. 13/18, 90/21 i 19/22), uključujući i zaostale prihode koji se plaćaju u skladu sa Odlukom o visini doprinosa za penzijsko i invalidsko osiguranje za lica osigurana u određenim okolnostima ("Službene novine Federacije BiH", broj 26/14), uplaćuju se u korist računa javnih prihoda budžeta Federacije jednim nalogom, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica i budžetska organizacija Federalnog zavoda za penzijsko i invalidsko osiguranje 5102001." -/
def c6d1_8 : FRule Features Outcome :=
  ⟨"čl. 6.1 st. 8", [⟨fun f => decide (f.kind = .r15), .always⟩], Outcome.fed⟩
def g6d1_8 : FRule Features Outcome := c6d1_8

def rules : List (FRule Features Outcome) :=
  [g6d1_3, g6d1_4, g6d1_5, g6d1_6, g6d1_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 6.1.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
def domain : Condition := .always

end Text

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c6d1_3 : Text.g6d1_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6d1_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6d1_4 : Text.g6d1_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6d1_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6d1_5 : Text.g6d1_5.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6d1_5.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6d1_6 : Text.g6d1_6.Holds a13 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6d1_6.cond a13) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6d1_8 : Text.g6d1_8.Holds a14 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6d1_8.cond a14) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata61
