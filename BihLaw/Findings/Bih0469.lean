import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0469: services on one project in FBiH for two periods of two months, with a 30-day break, within twelve months: a permanent establishment (FBiH Zakon o porezu na dobit čl. 6 st. 4) vs none, the three months counting only as a continuous period (Pravilnik o primjeni Zakona o porezu na dobit čl. 11 st. 2 tač. c and st. 7)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only; čl. 3, 6 and 35 are the
15/16 text, in force since the eighth day after its publication, čl. 62) and the Federal Minister of Finance's
Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22,
36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's consolidation of 3 June 2026, corrected after a
comparison with 88/16 and the eleven amending rulebooks), adopted under čl. 60 st. 1 of the law. No amending rulebook
touches čl. 11 (read in MH-567: the amending acts' instructions name čl. 1, 4, 12, 36, 41, 42, 47, 55, 57, 61, 62, 91,
93–95, 99, 101–119 and 121; 11/17, a scan, writes čl. 1, 38, 89, 92, 107, 110 and 118 by `meta.json`), so čl. 11 is the
88/16 text, in force since the eighth day after its publication in 2016 (čl. 126). Formalized in MH-567.

Law čl. 6 st. 4: 'Pojam stalno mjesto poslovanja obuhvaća i pružanje usluga, uključujući i savjetodavne usluge od
pravnog lica putem zaposlenih ili drugog lica koje je u tu svrhu angažiralo pravno lice, ukoliko se djelatnost odnosi na
isti ili povezani projekt u Federaciji u periodu ili periodima koji ukupno traju duže od tri mjeseca u bilo kojem
dvanaestomjesečnom periodu.' čl. 6 st. 1: such a place makes a business unit of the non-resident; čl. 3 st. 3: 'Obveznik
poreza na dobit je i poslovna jedinica nerezidentnog pravnog lica koja posluje putem stalnog mjesta poslovanja na
teritoriji Federacije i koja je rezident Federacije.'; čl. 49 st. 1: 'Porezni obveznici dužni su … poreznu prijavu
podnijeti …'; čl. 6 st. 9: where such legal persons file no return, the Tax Administration determines by decision
that they are taxpayers. čl. 35 st. 1: treaties ratified by BiH 'imaju prioritet u odnosu na odredbe ovog zakona'.
Rulebook čl. 11 st. 2 tač. c repeats the law ('u razdoblju ili razdobljima koji ukupno traju dulje od tri mjeseca u
bilo kojem dvanaestomjesečnom razdoblju'); st. 7: 'Razdoblje od tri mjeseca iz stava (2) tačka c) ovoga člana smatra se
kontinuirano razdoblje u kojem jedan mjesec slijedi drugi, pri čemu se prekidi do sedam dana ne smatraju prekidom
kontinuiteta. Vremenski kontinuitet od tri mjeseca zaredom računa se u vremenskom trajanju nekog projekta ili posla,
neovisno o broju sudionika u projektu.' Where there is no business unit, the rulebook taxes the service income by
withholding (čl. 55 st. 4 tač. b).

Modelling choices.
* Situation: a non-resident legal person providing services (consulting included) in the Federation through its
  employees or persons it engaged, on one project or connected projects, in two periods within one twelve-month
  period: their lengths in whole calendar months and the break between them in calendar days (months are not converted
  to days); whether it has a fixed place of business in the Federation (law čl. 6 st. 1–2, rulebook čl. 11 st. 1–2
  tač. a), which would make it a permanent establishment on another ground; whether BiH has a double-tax treaty with its
  state of residence; whether its activity is only preparatory or auxiliary (law čl. 6 st. 5). Conduct: whether it
  registers the business unit and files profit tax returns as the taxpayer of law čl. 3 st. 3.
* Law čl. 6 st. 4, with čl. 3 st. 3 and čl. 49 st. 1, is a duty to file. The treaty (čl. 35) and the preparatory or
  auxiliary activities (čl. 6 st. 5, 'Izuzetno od odredbi st. od (1) do (4)') are `Exception`s.
* Rulebook čl. 11 st. 2 tač. c with st. 7 is read *a contrario* as a permission not to file: the rulebook counts the
  three months only as a continuous run (breaks of up to seven days bridged), so where no run is longer than three
  months and there is no fixed place, the rulebook knows no permanent establishment, and with it no taxpayer of čl. 3
  st. 3 and no duty to file. That the rulebook's definition yields a permission is a reading; so is reading st. 7's
  'kontinuirano razdoblje' as replacing st. 2 tač. c's sum (its second sentence, 'tri mjeseca zaredom', leaves no other
  reading). Rulebook čl. 11 st. 10 (seconded persons who pay income tax) also denies a business unit and is not needed.
* A run: the two periods form one run if the break is at most seven days, else the longer period is the longest run.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0469

/-- A non-resident legal person's services in the Federation within one twelve-month period. -/
structure Services where
  /-- A non-resident legal person provides services (consulting included) in the Federation through its employees or
  persons it engaged for the purpose, on one project or connected projects. -/
  servicesOnProject : Bool
  /-- The two periods of activity lie within one twelve-month period. -/
  withinTwelveMonths : Bool
  /-- The first period, in whole calendar months. -/
  firstMonths : Nat
  /-- The second period, in whole calendar months. -/
  secondMonths : Nat
  /-- The break between the periods, in calendar days. -/
  breakDays : Nat
  /-- It has a fixed place of business in the Federation (law čl. 6 st. 1–2, rulebook čl. 11 st. 1–2 tač. a). -/
  fixedPlace : Bool
  /-- BiH has a double-tax treaty with its state of residence (law čl. 35). -/
  treaty : Bool
  /-- Its activity is only preparatory or auxiliary (law čl. 6 st. 5). -/
  auxiliaryOnly : Bool
  deriving Repr

/-- What the non-resident does. -/
structure Conduct where
  /-- It registers the business unit and files profit tax returns as the taxpayer of law čl. 3 st. 3. -/
  filesAsUnit : Bool
  deriving DecidableEq, Repr

/-- The longest continuous run of activity, in months, as rulebook čl. 11 st. 7 counts it: breaks of up to seven days
do not interrupt it. -/
def longestRun (s : Services) : Nat :=
  if s.breakDays ≤ 7 then s.firstMonths + s.secondMonths else max s.firstMonths s.secondMonths

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 35 st. 1: treaties ratified by BiH "imaju prioritet u odnosu na odredbe ovog zakona". -/
def treatyPriority : Exception Services :=
  { source := lawSrc "čl. 35 st. 1", holds := fun s => s.treaty = true }

/-- Law čl. 6 st. 5: "Izuzetno od odredbi st. od (1) do (4) ovog člana, stalnim mjestom poslovanja ne smatra se: …"
(preparatory or auxiliary activities, tač. a–f). -/
def auxiliary : Exception Services :=
  { source := lawSrc "čl. 6 st. 5", holds := fun s => s.auxiliaryOnly = true }

/-- Law čl. 6 st. 4: "Pojam stalno mjesto poslovanja obuhvaća i pružanje usluga, uključujući i savjetodavne usluge od
pravnog lica putem zaposlenih ili drugog lica koje je u tu svrhu angažiralo pravno lice, ukoliko se djelatnost odnosi na
isti ili povezani projekt u Federaciji u periodu ili periodima koji ukupno traju duže od tri mjeseca u bilo kojem
dvanaestomjesečnom periodu.", with čl. 3 st. 3 and čl. 49 st. 1.

Conditions encoded: services through employees or engaged persons on one or connected projects, periods within twelve
months totalling more than three months. Exceptions: a treaty (čl. 35), preparatory or auxiliary activity (čl. 6 st. 5).
Compliant: the non-resident files as the business unit. -/
def unitByTotal : Norm Services Conduct :=
  { source := lawSrc "čl. 6 st. 4"
    scope := fun s => s.servicesOnProject = true ∧ s.withinTwelveMonths = true ∧ 3 < s.firstMonths + s.secondMonths
    exceptions := [treatyPriority, auxiliary]
    deontic := .duty fun _ c => c.filesAsUnit = true }

/-- Rulebook čl. 11 st. 7 with st. 2 tač. c (a contrario): "Razdoblje od tri mjeseca iz stava (2) tačka c) ovoga člana
smatra se kontinuirano razdoblje u kojem jedan mjesec slijedi drugi, pri čemu se prekidi do sedam dana ne smatraju
prekidom kontinuiteta."

Conditions encoded: services through employees or engaged persons on one or connected projects within twelve months,
no run longer than three months, no fixed place of business. Allowed: not filing as a business unit. -/
def noUnitWithoutRun : Norm Services Conduct :=
  { source := rulebookSrc "čl. 11 st. 7 (a contrario)"
    scope := fun s => s.servicesOnProject = true ∧ s.withinTwelveMonths = true ∧ longestRun s ≤ 3 ∧
      s.fixedPlace = false
    deontic := .permission fun _ c => c.filesAsUnit = false }

/-- Witness: February–March and May–June 2026 on one project, a 30-day break (April), no fixed place, no treaty. -/
def witness : Services :=
  { servicesOnProject := true, withinTwelveMonths := true, firstMonths := 2, secondMonths := 2, breakDays := 30,
    fixedPlace := false, treaty := false, auxiliaryOnly := false }

theorem unit_applies : unitByTotal.applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp only [unitByTotal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h; exact Bool.noConfusion h
  · intro h; exact Bool.noConfusion h

theorem collide : Collide noUnitWithoutRun unitByTotal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, unit_applies,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: the staff of a consulting company resident in a state with which BiH has no double-tax treaty
work at a client's offices in Sarajevo on one project from 1 February to 31 March 2026 and again from 1 May to 30 June
2026; the company has no office or other fixed place of its own in the Federation. The periods total four months within
twelve, so under law čl. 6 st. 4 the services are a permanent establishment: a business unit that is a profit taxpayer
(čl. 3 st. 3) and must file returns (čl. 49 st. 1). Under rulebook čl. 11 st. 7 the 30-day break interrupts the run, no
continuous period is longer than three months, and there is no permanent establishment: the company need not register
or file, and its fees are taxed by withholding (čl. 55 st. 4 tač. b). The rulebook allows what the law forbids. It is a
bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict noUnitWithoutRun unitByTotal :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the break is at most seven days, the rulebook joins the periods, so a total above three months is a
run above three months and nothing collides. -/
theorem no_collision_short_break (s : Services) (h : s.breakDays ≤ 7) :
    ¬ Collide noUnitWithoutRun unitByTotal s := by
  intro ⟨⟨⟨_, _, hr, _⟩, _⟩, ⟨⟨_, _, ht⟩, _⟩, _⟩
  simp only [longestRun, h, if_true] at hr
  omega

/-- Control: one period alone longer than three months is a run under the rulebook too; nothing collides. -/
theorem no_collision_one_long_period (s : Services) (h : 3 < s.firstMonths) :
    ¬ Collide noUnitWithoutRun unitByTotal s := by
  intro ⟨⟨⟨_, _, hr, _⟩, _⟩, _, _⟩
  unfold longestRun at hr
  split at hr <;> omega

/-- Control: for a resident of a treaty state, the law's paragraph gives way to the treaty (čl. 35); nothing collides. -/
theorem no_collision_with_treaty (s : Services) (h : s.treaty = true) :
    ¬ Collide noUnitWithoutRun unitByTotal s :=
  not_collide_of_defeated_right ⟨treatyPriority, by simp [unitByTotal], h⟩

end BihLaw.Findings.Bih0469
