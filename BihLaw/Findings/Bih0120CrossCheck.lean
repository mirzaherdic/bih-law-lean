import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0120, cross-check (MH-329)

Second formalization, written without reading `BihLaw.Findings.Bih0120` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/` (13/24, not
amended), `corpus/fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(79/24, not amended) and `corpus/rs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti/`
(22/24, not amended).

**The provisions.** Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni
glasnik BiH 13/24), a state law binding the obliged entities of the whole country (čl. 5):

* čl. 12 st. 1: "Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere identifikacije i praćenja
  klijenta prilikom: … e) postojanja sumnje na pranje novca ili finansiranje terorističkih aktivnosti bez
  obzira na iznos transakcije ili sredstava, bez obzira na sva moguća odstupanja, izuzeća ili pragove."
* No provision of the law lets an obliged entity stop the measures to avoid tipping off; čl. 88 st. 1
  forbids disclosing a report to the client but makes no exception to čl. 12.
* čl. 93 makes the banking agencies supervisors; čl. 101 st. 2 lets supervisors give "preporuke ili
  smjernice". čl. 105: in force on 27. 2. 2024.

Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti (Službene novine
Federacije BiH 79/24), of the FBiH Banking Agency, for the obliged entities it supervises (čl. 3 st. 1:
banks and banking groups, microcredit organisations, leasing companies, exchange offices, factoring
companies, other financial organisations under its supervision); terms as in the law (čl. 2 st. 1):

* čl. 18 st. 5: "Ako bi sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod klijenta da
  obveznik sprovodi radnje i mjere radi dostavljanja podataka FOO-u, obveznici su dužni da obustave
  poduzimanje tih radnji i mjera i o tome sastave službenu zabilješku u pismenoj formi, koju odmah i bez
  odlaganja treba dostaviti FOO-u."
* čl. 48: in force on the eighth day after publication (9. 10. 2024), so 17. 10. 2024.

Одлука о управљању ризиком од прања новца и финансирања терористичких активности (Službeni glasnik
Republike Srpske 22/24), of the RS Banking Agency, for the obliged entities it supervises (čl. 3 st. 1:
banks and banking groups, microcredit organisations, leasing providers, e-money institutions, other
financial organisations under its supervision):

* čl. 18 st. 5, the same rule: "Ако би спровођење мјера идентификације и праћења изазвало сумњу код
  клијента да обвезник спроводи радње и мјере ради достављања података ФОО-у, обвезници су дужни да
  обуставе предузимање тих радњи и мјера и о томе саставе службену забиљешку …".
* čl. 47 st. 4: in force on the eighth day after publication (8. 3. 2024), so 16. 3. 2024.

**The collision.** A bank suspects money laundering by a client, and carrying out the identification and
monitoring would make the client suspect that the bank is gathering data for the FIU. The law obliges it to
carry out the measures whatever the exemptions; each decision obliges it to stop them. No conduct does both.

**Priority.** A state law against an entity bylaw: different rank and legal order, neither yields to the
other. Genuine (`unsettled_of_rank_ne`). No *lex superior* across legal orders is built in for a state
law over an entity bylaw (`Basis.superior` needs one legal order or a constitution's clause), so no
`Prevails` theorem is given.

**Open term.** Whether the measures "would arouse the client's suspicion" ("izazvalo sumnju kod klijenta")
is the obliged entity's prognosis on the facts of the case, reviewed by the agency; the decisions give no
criteria. Each decision's term is an `OpenTerm`, and the theorems take its determination as a hypothesis.

**Readings.**

* The decisions' rule does not require a suspicion of money laundering; the law's duty does. The witness
  has that suspicion, the case where the two meet.
* "dužni su da obustave" is a duty to stop the measures; the official note to the FIU is a second element
  the law does not contradict, so the clash is on carrying on the measures alone.
* A bank is an obliged entity of the law (čl. 5 st. 1 tač. a) and of each decision (čl. 3 st. 1); the
  witness is a bank supervised by the agency of its entity.
-/

namespace BihLaw.Findings.Bih0120CrossCheck

open BihLaw

/-- An obliged entity facing a suspicion about a client. -/
structure Situation where
  /-- an obliged entity of the law's čl. 5 -/
  obligedEntity : Bool
  /-- an obliged entity the FBiH Banking Agency supervises (FBiH decision čl. 3 st. 1) -/
  fbaSupervised : Bool
  /-- an obliged entity the RS Banking Agency supervises (RS decision čl. 3 st. 1) -/
  abrsSupervised : Bool
  /-- it suspects money laundering or terrorist financing (law čl. 12 st. 1 tač. e) -/
  mlOrTfSuspicion : Bool
  deriving Repr, DecidableEq

/-- What the obliged entity does. -/
structure Conduct where
  /-- it carries on the measures of identification and monitoring of the client -/
  carriesOnMeasures : Bool
  /-- it writes an official note and sends it to the FIU -/
  notifiesFiu : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
    gazette := "Službeni glasnik Republike Srpske 22/24", article }

/-- FBiH decision čl. 18 st. 5: "Ako bi sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod
klijenta da obveznik sprovodi radnje i mjere radi dostavljanja podataka FOO-u". -/
def fbihArousal : OpenTerm Situation :=
  { term := "Ako bi sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod klijenta da obveznik sprovodi radnje i mjere radi dostavljanja podataka FOO-u",
    source := fbihSrc "čl. 18 st. 5",
    decidedBy := "the obliged entity, under review by the FBiH Banking Agency",
    why := "a prognosis of how the client would react; the decision gives no criteria" }

/-- RS decision čl. 18 st. 5, the same words in Cyrillic. -/
def rsArousal : OpenTerm Situation :=
  { term := "Ако би спровођење мјера идентификације и праћења изазвало сумњу код клијента да обвезник спроводи радње и мјере ради достављања података ФОО-у",
    source := rsSrc "čl. 18 st. 5",
    decidedBy := "the obliged entity, under review by the RS Banking Agency",
    why := "a prognosis of how the client would react; the decision gives no criteria" }

/-- Law čl. 12 st. 1 tač. e: "Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere identifikacije i
praćenja klijenta prilikom: … postojanja sumnje na pranje novca ili finansiranje terorističkih aktivnosti
…, bez obzira na sva moguća odstupanja, izuzeća ili pragove." Conditions: an obliged entity; a suspicion of
ML or TF. Duty: carry on the measures. No exception. -/
def lawDuty : Norm Situation Conduct :=
  { source := lawSrc "čl. 12 st. 1 tač. e",
    enacted := 20240227,
    scope := fun s => s.obligedEntity = true ∧ s.mlOrTfSuspicion = true,
    deontic := .duty fun _ c => c.carriesOnMeasures = true }

/-- FBiH decision čl. 18 st. 5: "obveznici su dužni da obustave poduzimanje tih radnji i mjera i o tome
sastave službenu zabilješku …, koju odmah … treba dostaviti FOO-u". Conditions: an obliged entity the
Agency supervises; the measures would arouse the client's suspicion (open term). Duty: stop and notify. -/
def fbihDuty : Norm Situation Conduct :=
  { source := fbihSrc "čl. 18 st. 5",
    enacted := 20241017,
    scope := fun s => s.fbaSupervised = true ∧ fbihArousal.Holds s,
    deontic := .duty fun _ c => c.carriesOnMeasures = false ∧ c.notifiesFiu = true }

/-- RS decision čl. 18 st. 5: "обвезници су дужни да обуставе предузимање тих радњи и мјера и о томе
саставе службену забиљешку …". Conditions: an obliged entity the Agency supervises; the measures would
arouse the client's suspicion (open term). Duty: stop and notify. -/
def rsDuty : Norm Situation Conduct :=
  { source := rsSrc "čl. 18 st. 5",
    enacted := 20240316,
    scope := fun s => s.abrsSupervised = true ∧ rsArousal.Holds s,
    deontic := .duty fun _ c => c.carriesOnMeasures = false ∧ c.notifiesFiu = true }

/-- The witness in FBiH: a bank the FBiH Agency supervises that suspects money laundering. -/
def witness : Situation :=
  { obligedEntity := true, fbaSupervised := true, abrsSupervised := false, mlOrTfSuspicion := true }

/-- The witness in RS: a bank the RS Agency supervises that suspects money laundering. -/
def witnessRs : Situation :=
  { obligedEntity := true, fbaSupervised := false, abrsSupervised := true, mlOrTfSuspicion := true }

theorem clash_stop {s : Situation} :
    Deontic.Clash (fbihDuty.deontic) (lawDuty.deontic) s := by
  intro c hc
  have h₁ : c.carriesOnMeasures = false := hc.1.1
  have h₂ : c.carriesOnMeasures = true := hc.2
  rw [h₁] at h₂
  exact Bool.false_ne_true h₂

theorem collide (h : Determined [fbihArousal] witness) : Collide fbihDuty lawDuty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash_stop⟩

theorem collide_rs (h : Determined [rsArousal] witnessRs) : Collide rsDuty lawDuty witnessRs :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash_stop⟩

/-- An FBiH bank suspects that a client launders money, and (as the bank determines) carrying out the
identification and monitoring would make the client suspect that the bank is gathering data for the FIU.
Law čl. 12 st. 1 tač. e obliges it to take the measures whatever the exemptions; FBiH decision čl. 18
st. 5 obliges it to stop them. Entity bylaw against state law: no reconciling rule decides it. -/
theorem conflict (h : Determined [fbihArousal] witness) : GenuineConflict fbihDuty lawDuty :=
  ⟨witness, collide h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision for an RS bank and RS decision čl. 18 st. 5. -/
theorem conflict_rs (h : Determined [rsArousal] witnessRs) : GenuineConflict rsDuty lawDuty :=
  ⟨witnessRs, collide_rs h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0120CrossCheck
