import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0470: services on one project in FBiH for five months through employees seconded from abroad: a permanent establishment (FBiH Zakon o porezu na dobit čl. 6 st. 4) vs no business unit, because the seconded persons pay income tax (Pravilnik o primjeni Zakona o porezu na dobit čl. 11 st. 10)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only; čl. 3, 6 and 35 are the 15/16 text, in force since the eighth
day after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026, corrected after a comparison with 88/16 and the eleven amending
rulebooks), adopted under čl. 60 st. 1 of the law. No amending rulebook touches čl. 11 (read in MH-567 from the
amending acts' instructions, see `Bih0469.lean`), so čl. 11 st. 10 is the 88/16 text, in force since the eighth day
after its publication in 2016 (čl. 126). Zakon o porezu na dohodak (FBiH; 10/08, 9/10, 44/11, 7/13, 65/13): čl. 2 is
the 7/13 text. Formalized in MH-577.

Law čl. 6 st. 4: 'Pojam stalno mjesto poslovanja obuhvaća i pružanje usluga, uključujući i savjetodavne usluge od
pravnog lica putem zaposlenih ili drugog lica koje je u tu svrhu angažiralo pravno lice, ukoliko se djelatnost odnosi na
isti ili povezani projekt u Federaciji u periodu ili periodima koji ukupno traju duže od tri mjeseca u bilo kojem
dvanaestomjesečnom periodu.' čl. 6 st. 1: such a place makes a business unit of the non-resident; čl. 3 st. 3: the
business unit operating through a permanent establishment is a profit taxpayer; čl. 49 st. 1: taxpayers must file the
return; čl. 6 st. 9: where they do not, the Tax Administration determines by decision that they are taxpayers. čl. 6
st. 5 (preparatory or auxiliary activities, 'Izuzetno od odredbi st. od (1) do (4)') and čl. 35 st. 1 (treaties
'imaju prioritet u odnosu na odredbe ovog zakona') are the law's exceptions.
Rulebook čl. 11 st. 10: 'Ne smatra se poslovnom jedinicom nerezidenta iz člana 6. stava (4) Zakona obavljanje poslova
osoba upućenih iz inozemstva, koji su obveznici poreza na dohodak prema propisima koji uređuju oporezivanje fizičkih
osoba.' Rulebook čl. 12 st. 1: the business unit of čl. 6 must register within eight days.
Zakon o porezu na dohodak čl. 2 st. 1: 'Obveznik poreza na dohodak je rezident Federacije i nerezident koji ostvaruje
dohodak, i to: … 3) nerezident koji obavlja nesamostalnu djelatnost na teritoriji Federacije'; a person staying 183 days
or more in a tax period is a resident (st. 3 tač. 2) and a taxpayer under tač. 1. The income tax rulebook (48/21)
čl. 83 st. 4 names exactly these persons: 'zaposlenike - nerezidentne porezne obveznike, koji su upućeni na rad u Bosnu
i Hercegovinu odnosno Federaciju, i ostvaruju dohodak od nesamostalne djelatnosti'.

Modelling choices.
* Situation: a non-resident legal person providing services (consulting included) in the Federation on one project or
  connected projects; the total of its periods within twelve months, in whole calendar months; whether the work is done
  by persons it seconded from abroad; whether they are FBiH income taxpayers; whether BiH has a double-tax treaty with
  its state; whether its activity is only preparatory or auxiliary. Conduct: whether it registers the business unit
  and files profit tax returns as the taxpayer of law čl. 3 st. 3.
* Law čl. 6 st. 4, with čl. 3 st. 3 and čl. 49 st. 1, is a duty to file; the treaty (čl. 35) and čl. 6 st. 5 are
  `Exception`s, as in BIH-0469.
* Rulebook čl. 11 st. 10 is read as a permission not to file: where it says there is no business unit under čl. 6
  st. 4, the non-resident is not the taxpayer of čl. 3 st. 3 on that ground, and need not register or file. That is a
  reading of a definitional provision ('Ne smatra se …').
* 'Osobe upućene iz inozemstva' is read literally: persons sent from abroad to work in the Federation, the non-resident's
  own employees included. The narrower reading (secondment where the FBiH recipient becomes the economic employer and
  the work is the recipient's, not the non-resident's) is not in the words; on it there would be no services of the
  non-resident and no collision. That doubt stays in the finding.
* The rulebook's paragraph has no condition of duration; the witness's five months are above the law's three in both
  readings of the law's period (the sum, BIH-0469's issue, or a continuous run).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0470

/-- A non-resident legal person's services in the Federation within one twelve-month period. -/
structure Services where
  /-- A non-resident legal person provides services (consulting included) in the Federation through its employees or
  persons it engaged for the purpose, on one project or connected projects. -/
  servicesOnProject : Bool
  /-- The total of the periods of activity within one twelve-month period, in whole calendar months. -/
  totalMonths : Nat
  /-- The work in the Federation is done by persons seconded from abroad ('osobe upućene iz inozemstva'). -/
  secondedFromAbroad : Bool
  /-- Those persons are FBiH income taxpayers (Zakon o porezu na dohodak čl. 2 st. 1). -/
  incomeTaxpayers : Bool
  /-- BiH has a double-tax treaty with the non-resident's state of residence (law čl. 35). -/
  treaty : Bool
  /-- Its activity is only preparatory or auxiliary (law čl. 6 st. 5). -/
  auxiliaryOnly : Bool
  deriving Repr

/-- What the non-resident does. -/
structure Conduct where
  /-- It registers the business unit and files profit tax returns as the taxpayer of law čl. 3 st. 3. -/
  filesAsUnit : Bool
  deriving DecidableEq, Repr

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

Conditions encoded: services through employees or engaged persons on one or connected projects, more than three months
within twelve. Exceptions: a treaty (čl. 35), preparatory or auxiliary activity (čl. 6 st. 5). Compliant: the
non-resident files as the business unit. -/
def unitByServices : Norm Services Conduct :=
  { source := lawSrc "čl. 6 st. 4"
    scope := fun s => s.servicesOnProject = true ∧ 3 < s.totalMonths
    exceptions := [treatyPriority, auxiliary]
    deontic := .duty fun _ c => c.filesAsUnit = true }

/-- Rulebook čl. 11 st. 10: "Ne smatra se poslovnom jedinicom nerezidenta iz člana 6. stava (4) Zakona obavljanje
poslova osoba upućenih iz inozemstva, koji su obveznici poreza na dohodak prema propisima koji uređuju oporezivanje
fizičkih osoba."

Conditions encoded: the services of čl. 6 st. 4 (on one or connected projects) are performed by persons seconded from
abroad who are FBiH income taxpayers. Allowed: not filing as a business unit. -/
def noUnitIfSeconded : Norm Services Conduct :=
  { source := rulebookSrc "čl. 11 st. 10"
    scope := fun s => s.servicesOnProject = true ∧ s.secondedFromAbroad = true ∧ s.incomeTaxpayers = true
    deontic := .permission fun _ c => c.filesAsUnit = false }

/-- Witness: three engineers of a company resident in a state without a treaty with BiH, seconded to Mostar for five
months on one project. -/
def witness : Services :=
  { servicesOnProject := true, totalMonths := 5, secondedFromAbroad := true, incomeTaxpayers := true,
    treaty := false, auxiliaryOnly := false }

theorem unit_applies (s : Services) (hp : s.servicesOnProject = true) (hm : 3 < s.totalMonths)
    (ht : s.treaty = false) (ha : s.auxiliaryOnly = false) : unitByServices.applies s := by
  refine ⟨⟨hp, hm⟩, ?_⟩
  intro e he
  simp only [unitByServices, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h; change s.treaty = true at h; rw [ht] at h; exact Bool.noConfusion h
  · intro h; change s.auxiliaryOnly = true at h; rw [ha] at h; exact Bool.noConfusion h

theorem collide : Collide noUnitIfSeconded unitByServices witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, unit_applies witness rfl (by decide) rfl rfl,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: an engineering company resident in a state with which BiH has no double-tax treaty sends
three of its employees to Mostar from 1 March to 31 July 2026 to give technical consulting on one project for an FBiH
client; the company has no office of its own in the Federation and its activity is not preparatory or auxiliary. As
non-residents doing dependent work in the Federation the engineers are FBiH income taxpayers (Zakon o porezu na
dohodak čl. 2 st. 1 tač. 3; income tax rulebook čl. 83 st. 4). Under law čl. 6 st. 4 the five months of services make
a permanent establishment: a business unit that is a profit taxpayer (čl. 3 st. 3) and must register and file returns
(čl. 49 st. 1). Under rulebook čl. 11 st. 10 the work of seconded persons who pay income tax is no business unit under
čl. 6 st. 4, so the company need not register or file. The rulebook allows what the law forbids. It is a bylaw of the
law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict noUnitIfSeconded unitByServices :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: services of at most three months are no permanent establishment under the law either; nothing collides. -/
theorem no_collision_short (s : Services) (h : s.totalMonths ≤ 3) :
    ¬ Collide noUnitIfSeconded unitByServices s := by
  intro ⟨_, ⟨⟨_, hm⟩, _⟩, _⟩
  omega

/-- Control: where the work is done by persons who are not seconded from abroad (e.g. persons the non-resident engaged
in the Federation), the rulebook's paragraph does not govern; nothing collides. -/
theorem no_collision_if_not_seconded (s : Services) (h : s.secondedFromAbroad = false) :
    ¬ Collide noUnitIfSeconded unitByServices s := by
  intro ⟨⟨⟨_, hs, _⟩, _⟩, _, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

/-- Control: for a resident of a treaty state, the law's paragraph gives way to the treaty (čl. 35); nothing collides. -/
theorem no_collision_with_treaty (s : Services) (h : s.treaty = true) :
    ¬ Collide noUnitIfSeconded unitByServices s :=
  not_collide_of_defeated_right ⟨treatyPriority, by simp [unitByServices], h⟩

end BihLaw.Findings.Bih0470
