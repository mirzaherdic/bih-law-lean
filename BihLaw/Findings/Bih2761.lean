import BihLaw.Defeasible

/-!
# BIH-2761: file asked for by defence counsel during the investigation: may be refused (FBiH ZKP čl. 61 st. 1) vs must be given to a lawyer (Zakon o advokaturi čl. 38)

Formalized in MH-2680.

Zakon o krivičnom postupku Federacije Bosne i Hercegovine:
* čl. 61 st. 1: 'U toku istrage, branitelj ima pravo da razmatra spise i razgleda pribavljene predmete koji idu u korist osumnjičenom. Ovo pravo se branitelju može
  uskratiti ako je riječ o spisima i predmetima čije bi otkrivanje moglo dovesti u opasnost cilj istrage.' The words are of 35/03; 9/09 čl. 17 changed only st. 2 to 5.
* čl. 53 st. 2: counsel is 'advokat pod uvjetima koji su propisani Zakonom o advokaturi' or, since 55/06, a legal representative of a cantonal or federal legal aid institution.

Zakon o advokaturi Federacije Bosne i Hercegovine (1/25):
* čl. 38 st. 1: 'Advokat ima pravo da, u cilju pružanja pravne pomoći, od državnih, odnosno drugih nadležnih organa, … traži i pravovremeno dobije informacije, spise
  i dokaze koji su u njihovom posjedu ili pod njihovom kontrolom.'
* čl. 38 st. 2: 'Državni, odnosno drugi nadležni organi, ustanove i privredna društva dužna su da, u skladu s ovim zakonom, advokatu omoguće pristup informacijama,
  spisima i dokazima iz stava (1) ovog člana.' 'Ovim zakonom' is the law on lawyers, which has no exception for investigations.
* čl. 4 tač. d: defence is part of legal aid, so counsel's request serves 'pružanje pravne pomoći'.

**Open term.** Whether disclosure could endanger the aim of the investigation is assessed case by case: a hypothesis of the theorem.

**Priority: the result depends on what is compared.** Neither law has a clause on the other.
* The refusal of a counsel who is a lawyer is strictly narrower than čl. 38 and earlier; nothing settles the pair (`conflict`). Taken so here, since čl. 38 meets only
  this limb, and čl. 53 st. 2 names lawyers apart.
* Čl. 61 st. 1 as one rule for every counsel also covers the legal aid institutions, whom čl. 38 does not. The conditions cross, and the later law on lawyers
  prevails (`settled_if_compared_whole`).

**Readings on which nothing collides**: čl. 38 does not reach the prosecutor as a party to the proceedings (`no_collision_if_prosecutor_not_covered`), or leaves access to
the file of the proceedings to the procedure law (`no_collision_if_procedure_law_governs`). Neither is written in čl. 38.
-/

namespace BihLaw.Findings.Bih2761

open BihLaw

/-- Who holds the file. -/
inductive Holder where
  | prosecutor
  /-- Another state or competent body, an institution or a company. -/
  | other
  deriving DecidableEq, Repr

/-- A request for a file or an object which the holder has, made in order to give legal aid. That is common to both norms and so stands in the type. -/
structure Request where
  /-- The person asking is an 'advokat' (čl. 2 st. 1 tač. a of the law on lawyers). -/
  lawyer : Bool
  /-- The person asking is the suspect's 'branitelj' in the case. -/
  defenceCounsel : Bool
  /-- 'U toku istrage'. -/
  duringInvestigation : Bool
  /-- 'koji idu u korist osumnjičenom'. -/
  favoursSuspect : Bool
  holder : Holder
  deriving Repr

inductive Conduct where
  | givesAccess
  | refuses
  deriving DecidableEq, Repr

def procedureSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 61 st. 1" }

def lawyersSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article := "čl. 38 st. 1 i 2" }

/-- The condition of the refusal. -/
def endangersInvestigation : OpenTerm Request :=
  { term := "čije bi otkrivanje moglo dovesti u opasnost cilj istrage"
    source := procedureSource
    decidedBy := "the prosecutor who conducts the investigation"
    why := "the law gives no criteria; it depends on the file and on the state of the investigation" }

/-- The conditions of čl. 61 st. 1, second sentence: 'Ovo pravo' is the right of the first sentence, of counsel, during the investigation, to what favours the suspect.
The prosecutor conducts the investigation (čl. 45 st. 2 tač. a, b) and so is the one who refuses. -/
def Refusable (r : Request) : Prop :=
  r.defenceCounsel = true ∧ r.duringInvestigation = true ∧ r.favoursSuspect = true ∧ r.holder = .prosecutor ∧ endangersInvestigation.Holds r

/-- čl. 61 st. 1 for the counsel who is a lawyer (čl. 53 st. 2, first limb). 'Može se uskratiti': both conducts are allowed. `enacted`: 35/03, in force
1. 8. 2003 (čl. 459). -/
def mayRefuseLawyer : Norm Request Conduct :=
  { source := procedureSource
    enacted := 20030801
    scope := fun r => r.lawyer = true ∧ Refusable r
    deontic := .permission fun _ _ => True }

/-- čl. 38 st. 1 and 2: whoever holds the file gives a lawyer access. A prosecutor's office is taken as a 'državni, odnosno drugi nadležni organ'.
`enacted`: 1/25, published 10. 1. 2025, in force on the eighth day (čl. 130). -/
def mustGiveAccess : Norm Request Conduct :=
  { source := lawyersSource
    enacted := 20250118
    scope := fun r => r.lawyer = true
    deontic := .duty fun _ c => c = .givesAccess }

/-- A lawyer defends a suspect and, during an investigation in 2026, asks the prosecutor for a statement that favours the suspect. -/
def witness : Request :=
  { lawyer := true, defenceCounsel := true, duringInvestigation := true, favoursSuspect := true, holder := .prosecutor }

theorem unsettled : ¬ Settled mayRefuseLawyer mustGiveAccess ∧ ¬ Settled mustGiveAccess mayRefuseLawyer :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.1, { witness with duringInvestigation := false }, rfl, fun h => Bool.false_ne_true h.2.2.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- If disclosing the statement could endanger the aim of the investigation, the procedure law lets the prosecutor refuse it to counsel; the law on lawyers obliges the
prosecutor to give the same person access. The earlier rule is the narrower one, so no rule of priority settles the pair. -/
theorem conflict (h : Determined [endangersInvestigation] witness) : GenuineConflict mayRefuseLawyer mustGiveAccess :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, h _ (List.Mem.head _)⟩, Norm.applies_of_no_exceptions rfl rfl,
    .refuses, trivial, fun hc => Conduct.noConfusion hc⟩, unsettled⟩

/-- Control: where disclosure does not endanger the investigation, there is no power to refuse and nothing collides. -/
theorem no_collision_if_not_endangered (r : Request) (h : ¬ endangersInvestigation.Holds r) : ¬ Collide mayRefuseLawyer mustGiveAccess r :=
  fun hc => h hc.1.1.2.2.2.2.2

/-- čl. 61 st. 1 as one rule for every counsel. -/
def mayRefuseCounsel : Norm Request Conduct := { mayRefuseLawyer with scope := Refusable }

/-- The same request by counsel from a legal aid institution (čl. 53 st. 2, second limb). -/
def institutionCase : Request := { witness with lawyer := false }

/-- Control: compared whole, čl. 61 st. 1 is not the narrower rule, since a file can also be refused to counsel who is no lawyer; the later law on lawyers prevails. -/
theorem settled_if_compared_whole (h : endangersInvestigation.Holds institutionCase) : Settled mustGiveAccess mayRefuseCounsel := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Bool.false_ne_true (hp.2.2.1 institutionCase ⟨rfl, rfl, rfl, rfl, h⟩)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior => revert hp; simp [PrevailsBy, SameOrder, StateConstitutionOver, mayRefuseCounsel, mayRefuseLawyer, mustGiveAccess, procedureSource, lawyersSource, Rank.Above]
  | express => revert hp; simp [PrevailsBy, mayRefuseCounsel, mayRefuseLawyer, mustGiveAccess]

/-- čl. 38 read as not reaching the prosecutor, a party to the proceedings (ZKP čl. 21 tač. f). -/
def prosecutorNotCovered : Norm Request Conduct :=
  { mustGiveAccess with scope := fun r => r.lawyer = true ∧ r.holder ≠ .prosecutor }

theorem no_collision_if_prosecutor_not_covered (r : Request) : ¬ Collide mayRefuseLawyer prosecutorNotCovered r :=
  fun hc => hc.2.1.1.2 hc.1.1.2.2.2.2.1

/-- čl. 38 read as leaving counsel's access to the file of the investigation to the procedure law. -/
def procedureLawGoverns : Exception Request :=
  { source := procedureSource, holds := fun r => r.defenceCounsel = true ∧ r.duringInvestigation = true ∧ r.holder = .prosecutor }

theorem no_collision_if_procedure_law_governs (r : Request) :
    ¬ Collide mayRefuseLawyer { mustGiveAccess with exceptions := [procedureLawGoverns] } r :=
  fun hc => hc.2.1.2 procedureLawGoverns (List.Mem.head _) ⟨hc.1.1.2.1, hc.1.1.2.2.1, hc.1.1.2.2.2.2.1⟩

end BihLaw.Findings.Bih2761
