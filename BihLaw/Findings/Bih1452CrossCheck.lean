import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1452, cross-check (MH-1353)

Second formalization, written without reading `BihLaw.Findings.Bih1452` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The federal rule.** Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (35/05; in force from
28. 6. 2005) čl. 34 st. 2: "Upravne organizacije, po pravilu, osnivaju se na nivou Federacije i kantona, a, izuzetno,
mogu se osnivati i u općini i gradu - općinama sa najmanje 50.000 stanovnika, ako za njihovim osnivanjem ima stvarne
potrebe i ako postoje poslovi koji spadaju u nadležnost upravnih organizacija."

**The cantonal rule.** Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (9/06, 6/20; in force from
7. 10. 2006) čl. 33 st. 2: "Upravne organizacije, osnivaju se na razini Županije, a iznimno mogu se osnivati i u gradu
i općini, i to prvenstveno u većim općinama, ako za njihovim osnivanjem ima stvarne potrebe i ako postoje poslovi koji
spadaju u nadležnost upravnih organizacija." St. 3: "… mogu se osnovati samo pod uvjetom ako se poslovi iz stavka 1.
ovoga članka, ne mogu obavljati u okviru gradskog, odnosno općinskog tijela uprave …". čl. 46 st. 3 repeats 'samo
izuzetno … ako ima potrebe'.

**Readings.**

* The federal paragraph states a rule (Federation and cantons) and an exception with its conditions; outside the
  exception the rule holds. In a municipality under 50.000 inhabitants founding one is therefore not allowed: a
  prohibition. 'Po pravilu' is the opening the paragraph itself fills with 'izuzetno, … sa najmanje 50.000'.
* 'u općini i gradu - općinama sa najmanje 50.000 stanovnika' leaves open whether the threshold also binds a city.
  Only municipalities are formalized; nothing is claimed about cities.
* 'prvenstveno u većim općinama' ranks the municipalities and excludes none; it gives no number. The witness has the
  size of the larger municipalities there are, so the paragraph's preference is met too.
* cantonal čl. 34 st. 1 d) (number and kind of bodies 'prilagođen broju stanovnika') is a criterion for organising
  the administration, with no threshold.
* 'Stvarna potreba' is an open term. The other two conditions (tasks of an administrative organisation exist; they
  cannot be done within the municipal body) are facts of the situation.
* An organisation shared by several municipalities (st. 3 of both articles) is not covered: whose inhabitants count
  there is not said. The situation is a municipality founding one of its own.

**Priority.** A federal and a cantonal norm: specialis and posterior do not reach across legal orders, and neither
yields. 35/05 čl. 154 orders the canton to align its rules on administration with this law.
-/

namespace BihLaw.Findings.Bih1452CrossCheck

open BihLaw

/-- A municipality considers founding an administrative organisation (zavod, direkcija, agencija) of its own. -/
structure Situation where
  /-- a municipality ('općina', not a city) of Županija Zapadnohercegovačka, hence of the Federation -/
  municipalityOfZapadnohercegovacka : Bool
  inhabitants : Nat
  /-- 'postoje poslovi koji spadaju u nadležnost upravnih organizacija' -/
  tasksExist : Bool
  /-- the tasks can be done within the municipal administrative body (st. 3) -/
  municipalBodyCanDoThem : Bool
  /-- the day of the founding, `YYYYMMDD` -/
  day : Nat
  deriving Repr, DecidableEq

/-- What the municipality does. -/
inductive Conduct where
  | found
  | refrain
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := "čl. 33 st. 2 i 3" }

/-- 'ako za njihovim osnivanjem ima stvarne potrebe'. -/
def stvarnaPotreba : OpenTerm Situation :=
  { term := "ako za njihovim osnivanjem ima stvarne potrebe",
    source := cantonalSource,
    decidedBy := "the body that founds the municipal administrative organisation (općinski načelnik, čl. 46 st. 4)",
    why := "neither law says when the need for an administrative organisation is real" }

/-- 9/06 čl. 33 st. 2 and 3. Conditions: a municipality of the canton; a real need (open term); tasks of an
administrative organisation exist; the municipal body cannot do them; the law in force. Content: it may found one. -/
def cantonal : Norm Situation Conduct :=
  { source := cantonalSource,
    enacted := 20061007,
    scope := fun s => s.municipalityOfZapadnohercegovacka = true ∧ stvarnaPotreba.Holds s ∧ s.tasksExist = true ∧
      s.municipalBodyCanDoThem = false ∧ 20061007 ≤ s.day,
    deontic := .permission fun _ c => c = .found }

/-- 35/05 čl. 34 st. 2. Conditions: a municipality of the Federation with fewer than 50.000 inhabitants; the law in
force. Content: no administrative organisation is founded there. -/
def federal : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/05", article := "čl. 34 st. 2" },
    enacted := 20050628,
    scope := fun s => s.municipalityOfZapadnohercegovacka = true ∧ s.inhabitants < 50000 ∧ 20050628 ≤ s.day,
    deontic := .duty fun _ c => c ≠ .found }

/-- A municipality of the canton with 28.000 inhabitants, with tasks its own body cannot do, on 1. 6. 2026. -/
def witness : Situation :=
  { municipalityOfZapadnohercegovacka := true, inhabitants := 28000, tasksExist := true,
    municipalBodyCanDoThem := false, day := 20260601 }

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A municipality with 28.000 inhabitants has tasks for a zavod that its services cannot do, and the need for it is
found to be real. The cantonal law lets it found the zavod; the federal law keeps municipal administrative
organisations to municipalities of at least 50.000. The need is the founding body's determination, a hypothesis. -/
theorem conflict (h : Determined [stvarnaPotreba] witness) : GenuineConflict cantonal federal :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _), rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    .found, rfl, fun hn => hn rfl⟩,
   unsettled⟩

/-- Control: from 50.000 inhabitants the federal prohibition does not reach the municipality. -/
theorem no_collision_from_50000 (s : Situation) (h : 50000 ≤ s.inhabitants) : ¬ Collide cantonal federal s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hc.2.1.1.2.1 h)

end BihLaw.Findings.Bih1452CrossCheck
