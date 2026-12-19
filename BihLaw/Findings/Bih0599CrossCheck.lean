import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0599, cross-check (MH-689)

Second formalization, written without reading `BihLaw.Findings.Bih0599` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-689 and the text in
`corpus/fbih/zakon-o-porezu-na-dohodak/` (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; the Tax
Administration's unofficial consolidation, compared with the gazette texts in MH-291, `meta.json`).

**The texts** (Zakon o porezu na dohodak):

* čl. 37 st. 1: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav (3) ovoga
  Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog
  obveznika."
* čl. 37 st. 2: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti Federacije iz člana 2. stav (4)
  ovoga Zakona i strani državljani, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu gdje
  se nalazi sjedište poslodavca, odnosno isplatioca naknade za rad."
* čl. 2 st. 3: "Rezidentom Federacije, u smislu ovog Zakona, smatra se fizičko lice koje: 1) ima prebivalište na
  teritoriji Federacije, 2) na teritoriji Federacije neprekidno ili sa prekidima boravi 183 ili više dana u bilo kojem
  poreznom periodu, 3) ima prebivalište u Federaciji a na osnovu obavljanja nesamostalne djelatnosti van područja
  Federacije ostvaruje prihode iz federalnog budžeta i/ili budžeta Bosne i Hercegovine."
* čl. 2 st. 4: "Izuzetno, rezidentima Federacije smatraju se i fizička lica-povratnici koji su ostvarili povratak na
  područje Republike Srpske i/ili Brčko Distrikta kao i druga fizička lica koja imaju prebivalište na području
  Republike Srpske i/ili Brčko Distrikta a koja ostvaruju dohodak od nesamostalne djelatnosti kod poslodavaca koji
  imaju sjedište na području Federacije."
* čl. 3 st. 1 (exception): "Obavezi obračunavanja i plaćanja poreza na dohodak ne podliježu sljedeća fizička lica koja
  imaju prebivalište na teritoriji Federacije:" heads of foreign diplomatic missions, their staff, consuls, UN
  technical-assistance officials and household staff of missions (points 1 to 7, most "ukoliko nisu državljani Bosne i
  Hercegovine"). čl. 3 st. 2 (exception): "Oporezivanju ne podliježu fizička lica - rezidenti Federacije koja se
  nalaze u radnom odnosu sa Uredom visokog predstavnika …".
* čl. 27 st. 1 and 2 (what "utvrđen u skladu sa članom 27." refers to): the advance of the tax on salary is computed,
  withheld and paid at each payment of salary, by the employer or the taxpayer.

**Reading.**

* *Residents under čl. 2 st. 3* are persons meeting any of its three points (the list is alternative: each point a
  separate kind of person). Point 3 implies point 1.
* *Residents under čl. 2 st. 4* are returnees to the RS/Brčko District and other persons with their prebivalište
  there, earning salary from an employer seated in the Federation. Whether "a koja ostvaruju dohodak … kod
  poslodavaca koji imaju sjedište na području Federacije" binds the returnees too is open; the narrower reading
  (it binds both groups) is encoded, which only shrinks st. 2.
* "Izuzetno, … smatraju se **i**" adds persons to the residents; nothing in st. 4 makes it apply only to persons who
  are not already residents under st. 3, and st. 3 says nothing excluding st. 4's persons. So a person can be both:
  e.g. a person with prebivalište in the RS who stays 183 or more days in the Federation (st. 3 tač. 2) and earns
  salary from an employer seated there (st. 4).
* "strani državljani" in čl. 37 st. 2 is read as any foreign national earning salary taxed by the act (as a
  condition: `foreignNational`). The act itself counts on foreign nationals with prebivalište in the Federation:
  čl. 3 st. 1 exempts some "fizička lica koja imaju prebivalište na teritoriji Federacije … ukoliko nisu državljani
  Bosne i Hercegovine", so not being a BiH citizen and having prebivalište in the Federation go together in the
  act's own terms. Such a person is a resident under čl. 2 st. 3 tač. 1.
* "plaća se prema mjestu …": the tax is paid according to one place (the municipality whose revenue account the tax
  goes to; čl. 1 st. 2 leaves the allocation of the revenue to special regulations, but čl. 37 fixes the place of
  payment). Conduct: the place the tax on the salary is paid according to. The two paragraphs each name one place
  for the same tax; paying part by one place and part by the other honours neither, so one place is modelled.
* Exceptions: čl. 3 st. 1 and st. 2 take their persons out of the duty to pay the tax, so out of both paragraphs.
  čl. 37 st. 7 (tax on income from several sources, by prebivalište) is a third rule for the annual tax on income
  from several sources; the witnesses earn salary from one employer only, so it does not reach them.
* Both paragraphs are of one act (in the words 7/13 gave them); no clause of either gives way to or overrides the
  other; their conditions cross (a BiH citizen with prebivalište in the Federation falls only under st. 1; a person
  with prebivalište in the RS staying under 183 days and working for an employer in the Federation only under st. 2).

**The conflict.** A foreign national with prebivalište in a municipality of the Federation (say Mostar) whose salary
is paid by an employer seated in another municipality of the Federation (say Sarajevo), the advance withheld under
čl. 27: st. 1 says the tax is paid by Mostar, st. 2 by Sarajevo. No place is both (`conflict`). The same holds for a
person with prebivalište in the RS staying 183 days or more in the Federation and working for an employer seated in
it (`conflict_st4`).
-/

namespace BihLaw.Findings.Bih0599CrossCheck

open BihLaw

/-- Where a place lies. -/
inductive Territory where
  | federation
  | rs
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- A place: the territory and the municipality (a code, distinct for distinct municipalities). -/
structure Place where
  territory : Territory
  municipality : Nat
  deriving DecidableEq, Repr

/-- The taxpayer, the salary and the employer in one tax period. -/
structure Situation where
  /-- "dohodak od nesamostalne djelatnosti" is earned -/
  salaryIncome : Bool
  /-- the tax on it is "utvrđen u skladu sa članom 27." (advance computed, withheld and paid at each payment) -/
  determinedUnderArt27 : Bool
  /-- "prebivalište … poreznog obveznika" -/
  residence : Place
  /-- days the person "na teritoriji Federacije neprekidno ili sa prekidima boravi" in the tax period -/
  daysInFederation : Nat
  /-- čl. 2 st. 3 tač. 3: "na osnovu obavljanja nesamostalne djelatnosti van područja Federacije ostvaruje prihode iz
  federalnog budžeta i/ili budžeta Bosne i Hercegovine" -/
  budgetIncomeAbroad : Bool
  /-- čl. 2 st. 4: "fizička lica-povratnici koji su ostvarili povratak na područje Republike Srpske i/ili Brčko
  Distrikta" -/
  returneeToRsOrBrcko : Bool
  /-- "sjedište poslodavca, odnosno isplatioca naknade za rad" -/
  employerSeat : Place
  /-- "strani državljani" -/
  foreignNational : Bool
  /-- one of the persons of čl. 3 st. 1 tač. 1 to 7 (diplomatic and consular staff and the like) -/
  art3Person : Bool
  /-- "u radnom odnosu sa Uredom visokog predstavnika" (čl. 3 st. 2) -/
  ohrEmployee : Bool

/-- What is done with the tax: the place it is paid according to. -/
structure Conduct where
  paymentPlace : Place

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13",
    article }

/-- čl. 2 st. 3: "Rezidentom Federacije … smatra se fizičko lice koje: 1) ima prebivalište na teritoriji Federacije,
2) … boravi 183 ili više dana u bilo kojem poreznom periodu, 3) ima prebivalište u Federaciji a … ostvaruje prihode
iz federalnog budžeta i/ili budžeta Bosne i Hercegovine." -/
def ResidentSt3 (s : Situation) : Prop :=
  s.residence.territory = .federation ∨ 183 ≤ s.daysInFederation ∨
    (s.residence.territory = .federation ∧ s.budgetIncomeAbroad = true)

/-- čl. 2 st. 4: returnees to the RS/Brčko District, and other persons with prebivalište there, earning salary from
an employer seated in the Federation (the employer condition read as binding both groups). -/
def ResidentSt4 (s : Situation) : Prop :=
  (s.returneeToRsOrBrcko = true ∨ s.residence.territory = .rs ∨ s.residence.territory = .brcko) ∧
    s.salaryIncome = true ∧ s.employerSeat.territory = .federation

/-- čl. 3 st. 1: the listed persons "koja imaju prebivalište na teritoriji Federacije" are not liable to the tax. -/
def art3St1 : Exception Situation :=
  { source := zpd "čl. 3 st. 1",
    holds := fun s => s.residence.territory = .federation ∧ s.art3Person = true }

/-- čl. 3 st. 2: "rezidenti Federacije" employed by the OHR are not taxed. -/
def art3St2 : Exception Situation :=
  { source := zpd "čl. 3 st. 2",
    holds := fun s => (ResidentSt3 s ∨ ResidentSt4 s) ∧ s.ohrEmployee = true }

/-- čl. 37 st. 1. Conditions: salary income ("dohodak od nesamostalne djelatnosti"), earned by a resident under
čl. 2 st. 3 ("koji ostvare rezidenti iz člana 2. stav (3)"), the tax determined under čl. 27 ("utvrđen u skladu sa
članom 27."). Content: paid by the taxpayer's place of prebivalište ("plaća se prema mjestu prebivališta poreznog
obveznika"). Exceptions: čl. 3 st. 1 and 2. -/
def residencePlaceRule : Norm Situation Conduct :=
  { source := zpd "čl. 37 st. 1"
    scope := fun s => s.salaryIncome = true ∧ s.determinedUnderArt27 = true ∧ ResidentSt3 s
    exceptions := [art3St1, art3St2]
    deontic := .duty fun s c => c.paymentPlace = s.residence }

/-- čl. 37 st. 2. Conditions: salary income, earned by a resident under čl. 2 st. 4 or a foreign national ("koji
ostvare rezidenti Federacije iz člana 2. stav (4) ovoga Zakona i strani državljani"), the tax determined under
čl. 27. Content: paid by the place of the employer's (payer's) seat ("plaća se prema mjestu gdje se nalazi sjedište
poslodavca, odnosno isplatioca naknade za rad"). Exceptions: čl. 3 st. 1 and 2. -/
def employerSeatRule : Norm Situation Conduct :=
  { source := zpd "čl. 37 st. 2"
    scope := fun s => s.salaryIncome = true ∧ s.determinedUnderArt27 = true ∧
      (ResidentSt4 s ∨ s.foreignNational = true)
    exceptions := [art3St1, art3St2]
    deontic := .duty fun s c => c.paymentPlace = s.employerSeat }

/-- A foreign national with prebivalište in a municipality of the Federation (code 1, say Mostar), resident under
čl. 2 st. 3 tač. 1, working for an employer seated in another municipality of the Federation (code 2, say Sarajevo),
the advance withheld under čl. 27; not a person of čl. 3. -/
def witness : Situation :=
  { salaryIncome := true, determinedUnderArt27 := true,
    residence := ⟨.federation, 1⟩, daysInFederation := 365, budgetIncomeAbroad := false,
    returneeToRsOrBrcko := false, employerSeat := ⟨.federation, 2⟩, foreignNational := true,
    art3Person := false, ohrEmployee := false }

/-- A person with prebivalište in the RS (municipality 3), staying 200 days in the Federation (čl. 2 st. 3 tač. 2)
and working for an employer seated in the Federation (municipality 2): resident under st. 3 and st. 4 alike. -/
def witnessSt4 : Situation :=
  { salaryIncome := true, determinedUnderArt27 := true,
    residence := ⟨.rs, 3⟩, daysInFederation := 200, budgetIncomeAbroad := false,
    returneeToRsOrBrcko := false, employerSeat := ⟨.federation, 2⟩, foreignNational := false,
    art3Person := false, ohrEmployee := false }

/-- A BiH citizen with prebivalište in the Federation: only st. 1. -/
def onlySt1 : Situation :=
  { witness with foreignNational := false }

/-- A person with prebivalište in the RS staying 20 days in the Federation, employer seated there: only st. 2. -/
def onlySt2 : Situation :=
  { witnessSt4 with daysInFederation := 20 }

theorem no_exception {s : Situation} (h1 : s.art3Person = false) (h2 : s.ohrEmployee = false) :
    ∀ e ∈ [art3St1, art3St2], ¬ e.holds s := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h
    have h' : s.art3Person = true := h.2
    rw [h1] at h'; cases h'
  · intro h
    have h' : s.ohrEmployee = true := h.2
    rw [h2] at h'; cases h'

/-- Neither norm's conditions are narrower than the other's, and neither has a priority clause. -/
theorem unsettled : ¬ Settled residencePlaceRule employerSeatRule ∧
    ¬ Settled employerSeatRule residencePlaceRule := by
  refine unsettled_within_act_of_incomparable (a := residencePlaceRule) (b := employerSeatRule)
    rfl ?_ ?_ ?_ ?_ ?_ ?_
  · apply not_moreSpecific_of (t := onlySt1)
    · exact ⟨rfl, rfl, Or.inl rfl⟩
    · intro ⟨_, _, h⟩
      rcases h with ⟨h, _, _⟩ | h
      · rcases h with h | h | h <;> cases h
      · cases h
  · apply not_moreSpecific_of (t := onlySt2)
    · exact ⟨rfl, rfl, Or.inl ⟨Or.inr (Or.inl rfl), rfl, rfl⟩⟩
    · intro ⟨_, _, h⟩
      rcases h with h | h | ⟨h, _⟩
      · cases h
      · revert h; decide
      · cases h
  all_goals intro _ h; exact h

/-- The foreign national with prebivalište in Mostar, employer in Sarajevo, falls under čl. 37 st. 1 (resident
under čl. 2 st. 3 tač. 1) and st. 2 (foreign national); the tax must be paid by Mostar and by Sarajevo, and no place
is both. No priority rule decides between two paragraphs of one article whose conditions cross. -/
theorem conflict : GenuineConflict residencePlaceRule employerSeatRule := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · exact ⟨⟨rfl, rfl, Or.inl rfl⟩, no_exception rfl rfl⟩
  · exact ⟨⟨rfl, rfl, Or.inr rfl⟩, no_exception rfl rfl⟩
  · intro c ⟨h1, h2⟩
    have : witness.residence = witness.employerSeat := h1.symm.trans h2
    revert this; decide

/-- The čl. 2 st. 4 route: prebivalište in the RS, 200 days in the Federation, employer seated in the Federation;
st. 1 says the RS place of prebivalište, st. 2 the employer's seat. -/
theorem conflict_st4 : GenuineConflictAt residencePlaceRule employerSeatRule witnessSt4 := by
  refine ⟨⟨?_, ?_, ?_⟩, unsettled⟩
  · exact ⟨⟨rfl, rfl, Or.inr (Or.inl (by decide))⟩, no_exception rfl rfl⟩
  · exact ⟨⟨rfl, rfl, Or.inl ⟨Or.inr (Or.inl rfl), rfl, rfl⟩⟩, no_exception rfl rfl⟩
  · intro c ⟨h1, h2⟩
    have : witnessSt4.residence = witnessSt4.employerSeat := h1.symm.trans h2
    revert this; decide

end BihLaw.Findings.Bih0599CrossCheck
