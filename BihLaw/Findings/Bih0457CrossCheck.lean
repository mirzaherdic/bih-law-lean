import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI

/-!
# BIH-0457, cross-check (MH-616)

Second formalization, written without reading `BihLaw.Findings.Bih0457` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The texts.** Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene
djelatnosti u zdravstvenim ustanovama (FBiH; Službene novine Federacije BiH 5/20, 1/26; Bosnian text of 5/20 with
1/26 applied in `corpus/`):

* čl. 1 st. 1: the rulebook sets the conditions of space, equipment and staff "za osnivanje i obavljanje
  zdravstvene djelatnosti kojima udovoljavaju zdravstvene ustanove"; st. 2: they are "minimum uvjeta koje mora
  ispunjavati zdravstvena ustanova".
* Chapter III, section A (Dom zdravlja), sub-section A.2 (special conditions by activity of primary health care):
  čl. 35 (space), 36 (equipment) and 37 (staff) for "patronažna djelatnost"; čl. 36 st. 1 names it "djelatnost
  polivalentnih patronažnih sestara-tehničara-služba sestara u zajednici".
* čl. 37 (Stručni kadar za patronažnu djelatnost; text of 5/20, not amended): "Polivalentnu patronažnu zaštitu
  pruža medicinska sestra-tehničar sa završenim prvim ciklusom visokog obrazovanja ili viša medicinska
  sestra-tehničar ili, izuzetno, medicinska sestra-tehničar SSS sa dodatnom edukacijom za polivalentne patronažne
  sestre, koja se dokazuje izdatim uvjerenjem …".
* čl. 66 (Stručni kadar za patronažnu djelatnost/zdravstvenu njegu u zajednici; replaced by 1/26) st. 1:
  "Patronažnu djelatnost, odnosno zdravstvenu njegu u zajednici, koja obuhvata zdravstvenu njegu u kući i
  palijativnu njegu, pruža radni tim u sljedećem sastavu: a) jedna medicinska sestra/tehničar za završenim prvim
  ciklusom VSS sa dodatnom edukacijom iz zdravstvene njege u zajednici i b) jedna medicinska sestra/tehničar za
  završenim prvim ciklusom VSS sa dodatnom edukacijom iz palijativne njege."
* 1/26 čl. 21 (in `amending_acts.jsonl`): in force on the eighth day after publication, "a počet će se primjenjivati
  01.01.2027. godine"; čl. 20 brings forward only čl. 118a and the related hospital paragraphs (a), the centre for
  health promotion and family medicine teams (b) and postpones one condition of čl. 76 (c); none concerns čl. 66.
  The dates are those of the generated validity module (`act` for čl. 37, `group1` for čl. 66).

**Readings.**

1. *One activity.* Čl. 37's "polivalentna patronažna zaštita" and čl. 66's "patronažna djelatnost, odnosno
   zdravstvena njega u zajednici" are the same activity of a dom zdravlja: both articles are headed "Stručni kadar
   za patronažnu djelatnost", in the same sub-section, and čl. 36 calls the patronage service "služba sestara u
   zajednici".
2. *Permission against duty.* Čl. 37 lists who may provide the activity, as alternatives ('ili', 'ili, izuzetno'):
   it allows it to be provided by a single viša nurse (or, exceptionally, a trained SSS nurse). Čl. 66 st. 1
   requires, as a minimum (čl. 1 st. 2), a team of two nurses with first-cycle higher education (VSS), one trained in
   community care and one in palliative care. Read as two minimum duties, a team under čl. 66 would meet čl. 37 too
   (each of its nurses has a first-cycle degree); the collision is between what čl. 37 allows and what čl. 66
   requires.
3. *The same day.* Čl. 66 st. 1 governs from 1. 1. 2027; čl. 37 has governed since 30. 1. 2020 and is unrepealed.
   The witness is dated 1. 3. 2027, after both starts and after any twelve-month period counted from the amending
   act's entry into force (17. 1. 2026).

**Priority.** Two provisions of one rulebook (amendment consolidated): posterior does not order them (method).
The same conditions (a dom zdravlja providing the patronage activity); dating adds an exception, not a scope
condition. No clause on priority: `unsettled_within_act` (with `settled_dated`).
-/

namespace BihLaw.Findings.Bih0457CrossCheck

open BihLaw

/-- A dom zdravlja providing the patronage activity on a day. -/
structure Situation where
  /-- a health institution (čl. 1), here a dom zdravlja (čl. 18; Chapter III, section A) -/
  domZdravlja : Bool
  /-- it provides the patronage activity / community nursing (čl. 35 to 37, čl. 66) -/
  patronage : Bool
  /-- the day the activity is provided -/
  day : Date
  deriving Repr, DecidableEq

/-- The nurse's qualification, as the articles name them. -/
inductive Qual where
  /-- "medicinska sestra-tehničar sa završenim prvim ciklusom visokog obrazovanja" (VSS, first cycle) -/
  | firstCycle
  /-- "viša medicinska sestra-tehničar" -/
  | visa
  /-- "medicinska sestra-tehničar SSS sa dodatnom edukacijom za polivalentne patronažne sestre" -/
  | sssTrained
  deriving Repr, DecidableEq

/-- Who provides the activity: the nurses on it. -/
structure Conduct where
  /-- a nurse providing it, with her qualification -/
  nurse : Qual
  /-- the first-cycle VSS nurses with additional training in community care -/
  vssCommunity : Nat
  /-- the first-cycle VSS nurses with additional training in palliative care -/
  vssPalliative : Nat
  deriving Repr, DecidableEq

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- 'izuzetno' in čl. 37: when a trained SSS nurse may provide the patronage protection. Added after the comparison
with the first module (MH-616): the blind version allowed the SSS limb without it; the witness never used that limb. -/
def izuzetno : OpenTerm Situation :=
  { term := "izuzetno", source := pravilnik "čl. 37",
    decidedBy := "the dom zdravlja staffing the service, subject to the minister of health deciding whether it meets the staffing conditions",
    why := "the article names no case in which the exception applies" }

/-- čl. 37: "Polivalentnu patronažnu zaštitu pruža medicinska sestra-tehničar sa završenim prvim ciklusom visokog
obrazovanja ili viša medicinska sestra-tehničar ili, izuzetno, medicinska sestra-tehničar SSS sa dodatnom edukacijom
za polivalentne patronažne sestre …".

Conditions encoded: a dom zdravlja providing the patronage activity. Permission (reading 2): it is provided by a
first-cycle or viša nurse, or, where 'izuzetno' is met, a trained SSS nurse. No exception; no clause on priority. -/
def art37 : Norm Situation Conduct :=
  { source := pravilnik "čl. 37",
    scope := fun s => s.domZdravlja = true ∧ s.patronage = true,
    deontic := .permission fun s c =>
      c.nurse = .firstCycle ∨ c.nurse = .visa ∨ (c.nurse = .sssTrained ∧ izuzetno.Holds s) }

/-- čl. 66 st. 1 (1/26): "Patronažnu djelatnost, odnosno zdravstvenu njegu u zajednici, … pruža radni tim u
sljedećem sastavu: a) jedna medicinska sestra/tehničar za završenim prvim ciklusom VSS sa dodatnom edukacijom iz
zdravstvene njege u zajednici i b) jedna medicinska sestra/tehničar za završenim prvim ciklusom VSS sa dodatnom
edukacijom iz palijativne njege."

Conditions encoded: a dom zdravlja providing the patronage activity. Duty (at least, čl. 1 st. 2): one VSS nurse
trained in community care and one trained in palliative care, the nurse providing it being a first-cycle VSS
nurse. No exception; no clause on priority. -/
def art66 : Norm Situation Conduct :=
  { source := pravilnik "čl. 66 st. 1",
    scope := fun s => s.domZdravlja = true ∧ s.patronage = true,
    deontic := .duty fun _ c => c.nurse = .firstCycle ∧ 1 ≤ c.vssCommunity ∧ 1 ≤ c.vssPalliative }

open Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI in
/-- čl. 37 governs with the act's dates (from 30. 1. 2020, unrepealed), by the day the activity is provided. -/
def τ37 : Temporal Situation :=
  { validity := act Situation, source := pravilnik "čl. 37; čl. 222", time := fun s => s.day }

open Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI in
/-- čl. 66 governs with the dates of `group1` (1/26: from 1. 1. 2027), by the day the activity is provided. -/
def τ66 : Temporal Situation :=
  { validity := group1 Situation, source := pravilnik "čl. 66; 1/26 čl. 21", time := fun s => s.day }

def art37Dated : Norm Situation Conduct := art37.dated τ37
def art66Dated : Norm Situation Conduct := art66.dated τ66

/-- A dom zdravlja providing the patronage activity on 1. 3. 2027. -/
def witness : Situation := { domZdravlja := true, patronage := true, day := ⟨2027, 3, 1⟩ }

theorem governs37 : τ37.Governs witness :=
  ⟨show (⟨2020, 1, 30⟩ : Date) ≤ witness.day by decide, Or.inl trivial⟩

theorem governs66 : τ66.Governs witness :=
  ⟨show (⟨2027, 1, 1⟩ : Date) ≤ witness.day by decide, Or.inl trivial⟩

theorem art37_applies : art37Dated.applies witness :=
  Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, governs37⟩

theorem art66_applies : art66Dated.applies witness :=
  Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, governs66⟩

/-- A single viša nurse providing the activity: čl. 37 allows it, čl. 66 st. 1 does not. -/
theorem clash : Deontic.Clash art37Dated.deontic art66Dated.deontic witness :=
  ⟨⟨.visa, 0, 0⟩, Or.inr (Or.inl rfl), fun ⟨h, _⟩ => Qual.noConfusion h⟩

/-- One act, the same scope, no clause on priority; dating changes no priority rule. -/
theorem unsettled : ¬ Settled art37Dated art66Dated ∧ ¬ Settled art66Dated art37Dated := by
  unfold art37Dated art66Dated
  rw [settled_dated, settled_dated]
  exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    (fun _ h => h)

/-- The witness: on 1. 3. 2027 a dom zdravlja has its patronage activity provided by one viša nurse. Čl. 37 allows
the patronage protection to be provided by a viša nurse; čl. 66 st. 1, applied from 1. 1. 2027, requires a team of
two first-cycle VSS nurses, one trained in community care and one in palliative care. Two provisions of one
rulebook, both governing that day, with the same conditions and no priority clause: genuine. -/
theorem conflict : GenuineConflict art37Dated art66Dated :=
  ⟨witness, ⟨art37_applies, art66_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Before 1. 1. 2027 čl. 66 st. 1 does not govern: no collision. -/
theorem no_collision_2026 :
    ¬ Collide art37Dated art66Dated { witness with day := ⟨2026, 12, 31⟩ } := by
  intro ⟨_, hb, _⟩
  have hg := (Norm.dated_applies.1 hb).2
  exact absurd (show (⟨2027, 1, 1⟩ : Date) ≤ ⟨2026, 12, 31⟩ from hg.1) (by decide)

/-- A first-cycle VSS nurse working in a team with the two trained VSS nurses is allowed by čl. 37 and meets
čl. 66: the arm of čl. 37 that names first-cycle nurses does not clash. -/
theorem first_cycle_team_ok :
    (match art66Dated.deontic with
      | .duty f => f witness ⟨.firstCycle, 1, 1⟩
      | .permission _ => False) := by
  simp only [art66Dated, Norm.dated, art66]; decide

end BihLaw.Findings.Bih0457CrossCheck
