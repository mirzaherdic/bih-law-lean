import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1785: start of work of a new research institute in Kanton Sarajevo: allowed by the Ministry's decision (law čl. 19 st. 6) vs only after the entry in the Register (rulebook čl. 3 st. 4)

Formalized in MH-1290.

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Kantona Sarajevo 26/16):
* čl. 19 st. 6: the commission gives the minister an opinion on the conditions 'za početak rada i daljnji rad' and a proposal
  'u odnosu na donošenje rješenja kojim se novoosnovanom naučnoistraživačkom institutu kao ustanovi dozvoljava početak rada';
* st. 7: 'Na osnovu rješenja o ispunjenosti uslova za početak rada novoosnovani naučnoistraživački institut kao ustanova upisuje
  se u Registar …';
* st. 8: 'Postupak upisa i brisanja iz Registra …, kao i ostala pitanja bitna za postupak osnivanja i daljnji rad …' are left to
  the minister's rulebook;
* čl. 15 tač. c: research is carried out by 'naučnoistraživački instituti kao ustanove registrovani na području Kantona'.

Pravilnik o postupku upisa i brisanja … (Službene novine Kantona Sarajevo 22/22), čl. 3:
* st. 3: 'Ministarstvo donosi posebno rješenje o upisu u Registar.'
* st. 4: 'Naučnoistraživački institut kao ustanova može početi sa radom nakon izvršenog upisa u Registar.'

Uredba sa zakonskom snagom o ustanovama (Službeni list RBiH 6/92, 8/93, 13/94), which applies in the Federation as a law:
* čl. 46 st. 1, 3: an institution is entered in the court register and becomes a legal person by that entry;
* čl. 51 st. 1: 'Zakonom se može propisati da ustanova stiče zakonom utvrđena prava upisom u posebni registar koji vodi nadležni
  organ uprave.'

Modelling choices.
* **'Registrovani na području Kantona' (law čl. 15 tač. c) is read as the court register.** Tač. b uses the same word for higher
  education institutions, which the Register of čl. 19 st. 7 does not hold; tač. d, on the staff, names 'Registar iz člana 19.
  stav (7)' where it means it; and the court register is the one every institution is entered in. The condition is in the scope
  of the permission (`courtRegistered`). Were the Register of čl. 19 meant, the law itself would tie work to the entry and nothing
  would collide (`no_collision_if_ministry_register`).
* **'Može početi sa radom nakon izvršenog upisa' is read as: not before.** The decision under čl. 19 st. 6 already allows the
  start of work, so a sentence that only allowed it once more, later, would regulate nothing. The canton's higher education law
  sets the order of entry and start of work in the same words (36/22, 28/25, čl. 47 st. 4, 53). Were it a mere permission,
  nothing would collide (`no_collision_if_only_permission`).
* The decision is read as the law describes it, without a term or condition that puts the start of work off to the entry.
* Situation: a newly founded institute as an institution ('ustanova') that has not yet started work; both norms are on it.
  Institutes whose founding began under the earlier rules are left out for both norms: it ends under those rules (law čl. 37 st. 4).
-/

namespace BihLaw.Findings.Bih1785

/-- A newly founded research institute as an institution, before it starts work. -/
structure Institute where
  /-- Entered in the court register of institutions: 'registrovani na području Kantona' (law čl. 15 tač. c). -/
  courtRegistered : Bool
  /-- The Ministry has given the decision 'kojim se … dozvoljava početak rada' (law čl. 19 st. 6). -/
  startAllowed : Bool
  /-- Entered in the Ministry's Register (law čl. 19 st. 7), after the 'posebno rješenje o upisu' (rulebook čl. 3 st. 3). -/
  entered : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | startWork
  | wait
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Kantona Sarajevo 26/16",
    article := "čl. 19 st. 6, čl. 15 tač. c" }

def rulebookSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Pravilnik o postupku upisa i brisanja naučnoistraživačkog instituta kao ustanove iz Registra naučnoistraživačkih subjekata na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 22/22",
    article := "čl. 3 st. 4" }

/-- Law čl. 19 st. 6. Conditions: the Ministry has given the decision 'kojim se novoosnovanom naučnoistraživačkom institutu kao
ustanovi dozvoljava početak rada', and the institute is registered (čl. 15 tač. c). Allowed: to start work. Published 30 June
2016, in force on the eighth day after (čl. 39). -/
def decisionAllows : Norm Institute Conduct :=
  { source := lawSource
    enacted := 20160708
    scope := fun s => s.startAllowed = true ∧ s.courtRegistered = true
    deontic := .permission fun _ c => c = .startWork }

/-- Rulebook čl. 3 st. 4: 'može početi sa radom nakon izvršenog upisa u Registar'. No condition but being an institute as an
institution. Duty: no work before the entry. In force 2 June 2022 (čl. 6). -/
def onlyAfterEntry : Norm Institute Conduct :=
  { source := rulebookSource
    enacted := 20220602
    scope := fun _ => True
    deontic := .duty fun s c => c = .startWork → s.entered = true }

/-- It has the decision and is in the court register; the separate decision on the entry has not been given. -/
def waiting : Institute := { courtRegistered := true, startAllowed := true, entered := false }

theorem law_applies : decisionAllows.applies waiting :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem rulebook_applies : onlyAfterEntry.applies waiting :=
  Norm.applies_of_no_exceptions rfl trivial

theorem collide : Collide decisionAllows onlyAfterEntry waiting :=
  ⟨law_applies, rulebook_applies, .startWork, rfl, fun h => by simpa [waiting] using h rfl⟩

/-- **BIH-1785.** A new institute in Sarajevo is in the court register and holds the Ministry's decision that allows it to start
work; the Ministry has not yet given the separate decision on the entry in its Register, for which neither act sets a time
limit. By the law it may start work; by the rulebook it may not before the entry. The rulebook is the lower act, so the rule on
ranks tells which to apply but does not reconcile them. -/
theorem conflict : GenuineConflict decisionAllows onlyAfterEntry :=
  ⟨waiting, collide, unsettled_of_rank_ne (by simp [decisionAllows, onlyAfterEntry, lawSource, rulebookSource]) id id⟩

/-- The law is the one to apply, although the rulebook is later. -/
theorem law_prevails : Prevails decisionAllows onlyAfterEntry waiting :=
  (superior_beats_posterior (a := decisionAllows) (b := onlyAfterEntry) rfl (by decide) id id law_applies rulebook_applies).2

/-- The permission if 'registrovani' in law čl. 15 tač. c meant the Ministry's Register. -/
def decisionAllowsEntered : Norm Institute Conduct :=
  { decisionAllows with scope := fun s => s.startAllowed = true ∧ s.entered = true }

/-- On that reading the law itself asks for the entry, and nothing collides. -/
theorem no_collision_if_ministry_register (s : Institute) : ¬ Collide decisionAllowsEntered onlyAfterEntry s := by
  rintro ⟨⟨⟨_, he⟩, _⟩, _, c, _, hn⟩
  exact hn fun _ => he

/-- Rulebook čl. 3 st. 4 read as a mere permission to work once entered, silent on the time before. -/
def mayAfterEntry : Norm Institute Conduct :=
  { onlyAfterEntry with
    scope := fun s => s.entered = true
    deontic := .permission fun _ c => c = .startWork }

theorem no_collision_if_only_permission (s : Institute) : ¬ Collide decisionAllows mayAfterEntry s :=
  fun h => h.2.2

end BihLaw.Findings.Bih1785
