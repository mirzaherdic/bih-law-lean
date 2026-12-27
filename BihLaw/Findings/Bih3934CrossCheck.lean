import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3934, cross-check (MH-2638)

Second formalization, written without reading `BihLaw.Findings.Bih3934` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.** Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera (Službeni glasnik BiH
22/16, consolidated text), čl. 174 st. 2, one sentence with two limbs:

* first: "Licima koja su osuđena na kaznu zatvora od osam do deset godina, a nisu počinila krivična djela iz tač. 1.
  i 2. stava (1) ovog člana i nisu višestruki povratnici, alkoholičari ili narkomani, pogodnosti koje se koriste van
  kruga zavoda mogu se odobriti nakon izdržane jedne polovine izrečene kazne zatvora";
* second: "a za lica osuđena na kaznu zatvora od pet do osam godina zatvora, pogodnosti koje se koriste van kruga
  zavoda, mogu se odobriti nakon izdržane jedne trećine kazne zatvora."

*Readings.*

* "Od osam do deset" and "od pet do osam" include both ends, so exactly eight years stands in both limbs. No word
  excludes an end. `no_collision_if_eight_excluded_above` and `no_collision_if_eight_excluded_below` show what each
  other reading does.
* "Mogu se odobriti nakon izdržane jedne polovine" sets a time before which the benefit may not be granted: the
  article is headed "Ograničenja za odobravanje pogodnosti", and st. 1 words its own limit "ne mogu se odobravati …
  prije nego izdrže". An inference. Read as a bare permission, the first limb forbids nothing
  (`no_collision_if_bare_permission`).

*Other provisions.* St. 1 (three fifths for listed offences, alcoholics, drug addicts, multiple recidivists), st. 9
(treatment outside the prison), čl. 175 (benefits withheld in exceptional circumstances) and čl. 176 (persons deprived
of citizenship or declared dangerous) take cases out of the permission. St. 5 leaves the leave of čl. 169 tač. 4 free
of these limits. Čl. 190 is about long-term imprisonment, another penalty. Čl. 170 asks for a risk assessment for
every benefit; the director still decides, so the permission is a power, not a right to the benefit.
-/

namespace BihLaw.Findings.Bih3934CrossCheck

open BihLaw

/-- A prisoner ("zatvorenik", čl. 2 tač. c) serving a sentence of imprisonment under this law (čl. 1), not long-term
imprisonment (čl. 190). -/
structure Situation where
  /-- the sentence pronounced, in months -/
  sentenceMonths : Nat
  /-- the part served, in months -/
  servedMonths : Nat
  /-- convicted of an offence listed in čl. 174 st. 1 tač. 1 (genocide, war crimes, terrorism, drugs, …) -/
  listedOffence : Bool
  /-- alcoholic, drug addict or multiple recidivist (čl. 174 st. 1 tač. 3) -/
  addictOrMultipleRecidivist : Bool
  /-- the director has found the prisoner's behaviour and work to deserve a benefit (čl. 168 st. 1 and 3); the finding
  as an event, not a claim about when behaviour is good -/
  foundDeserving : Bool
  /-- in treatment in a health institution outside the prison (čl. 174 st. 9) -/
  treatedOutside : Bool
  /-- the use of benefits is withheld for exceptional circumstances (čl. 175) -/
  withheld : Bool
  /-- deprived of citizenship or declared dangerous to national security (čl. 176) -/
  statusBan : Bool
  deriving Repr, DecidableEq

/-- What the director does. -/
structure Conduct where
  /-- grants a benefit used outside the prison (čl. 169) -/
  grants : Bool
  /-- the benefit is the leave of čl. 169 st. 1 tač. 4 (illness, death in the family, …) -/
  emergencyLeave : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- Čl. 174 st. 1: "Sljedećim licima ne mogu se odobravati pogodnosti … prije nego izdrže tri petine": tač. 1, up to
ten years for a listed offence; tač. 2, over ten years; tač. 3, alcoholics, addicts, multiple recidivists. -/
def ThreeFifths (s : Situation) : Prop :=
  (s.sentenceMonths ≤ 120 ∧ s.listedOffence = true) ∨ 120 < s.sentenceMonths ∨
    s.addictOrMultipleRecidivist = true

/-- Čl. 174 st. 1 as an exception of the second limb, which does not repeat the exclusions of the first. -/
def threeFifthsRule : Exception Situation := { source := zakon "čl. 174 st. 1", holds := ThreeFifths }

/-- Čl. 174 st. 9: "Za vrijeme boravka na liječenju u zdravstvenoj ustanovi van zavoda, zatvoreniku se ne mogu
odobravati vanzavodske pogodnosti." -/
def treatment : Exception Situation :=
  { source := zakon "čl. 174 st. 9", holds := fun s => s.treatedOutside = true }

/-- Čl. 175 st. 1: "U izuzetnim prilikama … korištenje pogodnosti može se uskratiti." -/
def withholding : Exception Situation := { source := zakon "čl. 175", holds := fun s => s.withheld = true }

/-- Čl. 176: "neće se odobravati pogodnosti van kruga zavoda" while the status lasts. -/
def status : Exception Situation := { source := zakon "čl. 176", holds := fun s => s.statusBan = true }

/-- A grant of a benefit outside the prison, other than the emergency leave st. 5 exempts, waits until half of the
sentence is served. -/
def NotBeforeHalf (s : Situation) (c : Conduct) : Prop :=
  c.grants = true → c.emergencyLeave = false → s.sentenceMonths ≤ 2 * s.servedMonths

/-- Čl. 174 st. 2, first limb: "osuđena na kaznu zatvora od osam do deset godina", none of the persons of st. 1:
"nakon izdržane jedne polovine izrečene kazne zatvora". St. 5 is in the conduct (`NotBeforeHalf`). -/
def afterHalf : Norm Situation Conduct :=
  { source := zakon "čl. 174 st. 2",
    scope := fun s => 96 ≤ s.sentenceMonths ∧ s.sentenceMonths ≤ 120 ∧ s.listedOffence = false ∧
      s.addictOrMultipleRecidivist = false,
    deontic := .duty NotBeforeHalf }

/-- Čl. 174 st. 2, second limb: "za lica osuđena na kaznu zatvora od pet do osam godina zatvora … mogu se odobriti
nakon izdržane jedne trećine kazne zatvora", with čl. 168 st. 1 ("Za dobro ponašanje i zalaganje na radu"). -/
def afterThird : Norm Situation Conduct :=
  { source := zakon "čl. 174 st. 2",
    scope := fun s => 60 ≤ s.sentenceMonths ∧ s.sentenceMonths ≤ 96 ∧ s.sentenceMonths ≤ 3 * s.servedMonths ∧
      s.foundDeserving = true,
    exceptions := [threeFifthsRule, treatment, withholding, status],
    deontic := .permission fun _ c => c.grants = true }

/-- Eight years, three of them served; no listed offence, addiction, recidivism or bar. -/
def witness : Situation :=
  { sentenceMonths := 96, servedMonths := 36, listedOffence := false, addictOrMultipleRecidivist := false,
    foundDeserving := true, treatedOutside := false, withheld := false, statusBan := false }

theorem afterThird_applies : afterThird.applies witness := by
  refine ⟨by simp [afterThird, witness], ?_⟩
  intro e he
  simp only [afterThird, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;>
    simp [threeFifthsRule, ThreeFifths, treatment, withholding, status, witness]

theorem collide : Collide afterHalf afterThird witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [afterHalf, witness]), afterThird_applies,
    ⟨true, false⟩, rfl, fun h => absurd (h rfl rfl) (by decide)⟩

/-- The limbs' conditions cross (nine years; six years with a third served), so *lex specialis* picks neither. -/
theorem unsettled : ¬ Settled afterHalf afterThird ∧ ¬ Settled afterThird afterHalf :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with sentenceMonths := 108 }) (by simp [afterHalf, witness])
      (by simp [afterThird, witness]))
    (not_moreSpecific_of (t := { witness with sentenceMonths := 72 }) (by simp [afterThird, witness])
      (by simp [afterHalf, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: a prisoner sentenced to exactly eight years has served three, more than a third (two years and eight
months) and less than a half (four years). "Od osam do deset" makes the director wait for the half; "od pet do osam"
lets the director grant an outing now. One act, no clause on priority, neither limb narrower. -/
theorem conflict : GenuineConflict afterHalf afterThird := ⟨witness, collide, unsettled⟩

/-- The limbs meet at exactly eight years only. -/
theorem only_at_eight (s : Situation) (h : Collide afterHalf afterThird s) : s.sentenceMonths = 96 :=
  Nat.le_antisymm h.2.1.1.2.1 h.1.1.1

/-- Control: if "od osam" meant more than eight years, nothing collides. -/
theorem no_collision_if_eight_excluded_above (s : Situation) :
    ¬ Collide { afterHalf with scope := fun s => afterHalf.scope s ∧ 96 < s.sentenceMonths } afterThird s :=
  fun h => absurd h.1.1.2 (Nat.not_lt.2 h.2.1.1.2.1)

/-- Control: if "do osam" meant less than eight years, nothing collides. -/
theorem no_collision_if_eight_excluded_below (s : Situation) :
    ¬ Collide afterHalf { afterThird with scope := fun s => afterThird.scope s ∧ s.sentenceMonths < 96 } s :=
  fun h => absurd h.2.1.1.2 (Nat.not_lt.2 h.1.1.1)

/-- Control: if the first limb only permitted and forbade nothing earlier, nothing collides. -/
theorem no_collision_if_bare_permission (s : Situation) (p : Situation → Conduct → Prop) :
    ¬ Collide { afterHalf with deontic := .permission p } afterThird s :=
  fun h => h.2.2

end BihLaw.Findings.Bih3934CrossCheck
