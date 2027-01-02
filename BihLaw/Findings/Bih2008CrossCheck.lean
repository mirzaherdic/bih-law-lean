import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2008, cross-check (MH-3124)

Second formalization, written without reading `BihLaw.Findings.Bih2008` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-3124 and the texts in `corpus/`:

* ZOI: Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica (Službene novine
  Zeničko-dobojskog kantona 5/15, 10/18; the amendment left čl. 20 alone), in force 7 August 2015 (čl. 46);
* ZOD: Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25 of
  18 June 2025), in force on the eighth day after publication, 26 June 2025 (čl. 94).

**The texts.**

* ZOI čl. 20 tač. p: "[Upravni odbor obavlja sljedeće poslove i zadatke:] na prijedlog direktora, odlučuje o korištenju
  zajmova i kredita za investicijska ulaganja i održanje tekuće likvidnosti".
* ZOD čl. 14 st. 1: "Vanbudžetskom fondu i javnoj zdravstvenoj ustanovi nije dozvoljeno zaduživanje, odnosno stvaranje
  unutrašnjeg ili vanjskog duga."
* ZOD čl. 14 st. 2: "Odredbe stava (1) ovog člana ne odnose se na javnu zdravstvenu ustanovu koja se prema pravilima
  statističke metodologije Evropske unije ne razvrstava u sektor opće države."
* ZOD čl. 14 st. 3: "U slučaju kolizije ovog Zakona i zakona iz oblasti zdravstvene zaštite primjenjuju se odredbe ovog
  Zakona."
* ZOD čl. 2 tač. 20: a public health institution is one "koja obavlja zdravstvenu djelatnost u javnom interesu u skladu sa
  propisima o zdravstvenoj zaštiti i registraciji ustanova u Federaciji čiji je osnivač Parlament Federacije, skupština
  kantona, gradsko ili općinsko vijeće".
* ZOD čl. 2 tač. 47: borrowing is "stvaranje finansijske obaveze po osnovu ugovora o kreditu, zajmu, finansijskom lizingu i
  izdavanju vrijednosnih papira".

**The Institute is a public health institution.** Its founder is the Assembly of the canton (ZOI čl. 1), it does the work of
the canton's public health institute (čl. 2 st. 1, čl. 3, čl. 9 st. 1) in the public interest (čl. 11 st. 1) and is entered in
the court register (čl. 6); the FBiH Zakon o zdravstvenoj zaštiti čl. 119 st. 1 calls such an institute a
"zdravstvena ustanova". That it also does veterinary and plant-health work does not take it out of the definition, which
has no 'samo'.

**What is left open.** Three things, each shown below:

* whether the Institute is classified in the general government sector (čl. 14 st. 2): an `OpenTerm`, which `conflict`
  takes as a hypothesis;
* whether čl. 20 tač. p lets the Institute borrow, or only says which of its bodies decides where borrowing is lawful
  (`no_conflict_if_only_internal_competence`);
* whether the clause of čl. 14 st. 3 makes this cantonal law give way (`settled_if_clause_reaches_canton`). In `boardDecides` it does
  not: the clause is federal, and the cantonal law itself has no words giving way.
-/

namespace BihLaw.Findings.Bih2008CrossCheck

open BihLaw

def instituteLaw : String := "Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica"

def debtLaw : String := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"

/-- The founders named in ZOD čl. 2 tač. 20, and any other. -/
inductive Founder where
  | federationParliament | cantonalAssembly | cityOrMunicipalCouncil | other
  deriving DecidableEq

/-- A legal person that considers borrowing on a given day. -/
structure Situation where
  /-- it is the Institute of ZOI čl. 1 -/
  isInstitute : Bool
  founder : Founder
  /-- ZOD čl. 2 tač. 20: 'obavlja zdravstvenu djelatnost … u skladu sa propisima o zdravstvenoj zaštiti' -/
  healthActivity : Bool
  /-- the same: 'u javnom interesu' -/
  publicInterest : Bool
  /-- the same: 'i registraciji ustanova' -/
  registered : Bool
  /-- ZOD čl. 2 tač. 42: a social security fund -/
  extraBudgetaryFund : Bool
  /-- the director has proposed the loan (ZOI čl. 20 tač. p) -/
  directorProposed : Bool
  /-- the day, as YYYYMMDD -/
  day : Nat

/-- ZOD čl. 2 tač. 47: the forms of borrowing. -/
inductive Instrument where
  | credit | loan | financialLease | securities
  deriving DecidableEq

/-- ZOI čl. 20 tač. p: 'za investicijska ulaganja i održanje tekuće likvidnosti'. -/
inductive Purpose where
  | investment | liquidity | other
  deriving DecidableEq

structure Borrowing where
  instrument : Instrument
  purpose : Purpose
  decidedByBoard : Bool

/-- What is done: new debt is created, or none (`none`). -/
abbrev Conduct := Option Borrowing

/-- ZOD čl. 2 tač. 20, every condition. -/
def PublicHealthInstitution (s : Situation) : Prop :=
  s.healthActivity = true ∧ s.publicInterest = true ∧ s.registered = true ∧ s.founder ≠ .other

def debtSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := debtLaw
    gazette := "Službene novine Federacije BiH 45/25", article := article }

/-- ZOD čl. 14 st. 2: the institution is not classified in the general government sector. -/
def outsideGeneralGovernment : OpenTerm Situation :=
  { term := "koja se prema pravilima statističke metodologije Evropske unije ne razvrstava u sektor opće države"
    source := debtSource "čl. 14 st. 2"
    decidedBy := "the body that classifies institutional units under the statistical methodology of the European Union"
    why := "the law refers to a methodology outside it, and no classification of the Institute is in the corpus" }

/-- What ZOI čl. 20 tač. p lets the board decide: a credit or a loan, for investments or liquidity. -/
def BoardLoan : Conduct → Prop
  | none => False
  | some b => (b.instrument = .credit ∨ b.instrument = .loan) ∧ (b.purpose = .investment ∨ b.purpose = .liquidity) ∧
      b.decidedByBoard = true

/-- ZOI čl. 20 tač. p: on the director's proposal the management board of the Institute may decide to use credits and loans
for investments and for current liquidity. No consent of the founder is asked for, unlike items i and o. -/
def boardDecides : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := instituteLaw
        gazette := "Službene novine Zeničko-dobojskog kantona 5/15, 10/18", article := "čl. 20 tač. p" }
    enacted := 20150807
    scope := fun s => s.isInstitute = true ∧ s.directorProposed = true ∧ 20150807 ≤ s.day
    deontic := .permission fun _ c => BoardLoan c }

/-- ZOD čl. 14 st. 1: an extra-budgetary fund and a public health institution (čl. 2 tač. 20) may create no debt, in any form of
čl. 2 tač. 47. Exception, čl. 14 st. 2: a public health institution outside the general government sector. `overrides` is
čl. 14 st. 3, 'U slučaju kolizije ovog Zakona i zakona iz oblasti zdravstvene zaštite primjenjuju se odredbe ovog Zakona', read
widely, as covering the law on the Institute; in this framework such a clause orders only laws of one legal order. -/
def noBorrowing : Norm Situation Conduct :=
  { source := debtSource "čl. 14 st. 1"
    enacted := 20250626
    scope := fun s => (s.extraBudgetaryFund = true ∨ PublicHealthInstitution s) ∧ 20250626 ≤ s.day
    exceptions := [{ source := debtSource "čl. 14 st. 2"
                     holds := fun s => PublicHealthInstitution s ∧ outsideGeneralGovernment.Holds s }]
    overrides := fun src => src.act = instituteLaw
    deontic := .duty fun _ c => c = none }

/-- Laws of a canton and of the Federation, and the cantonal law has no words giving way. -/
theorem unsettled : ¬ Settled boardDecides noBorrowing ∧ ¬ Settled noBorrowing boardDecides :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- On 1 March 2026 the director of the Institute, founded by the cantonal Assembly and registered, proposes a loan. -/
def witness : Situation :=
  { isInstitute := true, founder := .cantonalAssembly, healthActivity := true, publicInterest := true, registered := true
    extraBudgetaryFund := false, directorProposed := true, day := 20260301 }

/-- A bank credit for liquidity, decided by the board. -/
def liquidityCredit : Conduct := some { instrument := .credit, purpose := .liquidity, decidedByBoard := true }

/-- **The conflict**, if the Institute is classified in the general government sector. On the director's proposal the board
decides on a bank credit for liquidity: ZOI čl. 20 tač. p lets it, ZOD čl. 14 st. 1 allows the Institute no borrowing at all. -/
theorem conflict (h : ¬ outsideGeneralGovernment.Holds witness) : GenuineConflict boardDecides noBorrowing := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨Or.inr ⟨rfl, rfl, rfl, by decide⟩, by decide⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    cases he
  · intro e he hs
    simp only [noBorrowing, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact h hs.2
  · exact ⟨liquidityCredit, ⟨Or.inl rfl, Or.inr rfl, rfl⟩, fun hc => nomatch hc⟩

/-! ## Controls: the other readings -/

/-- Outside the general government sector (čl. 14 st. 2) nothing collides. -/
theorem no_conflict_outside_sector (s : Situation) (hp : PublicHealthInstitution s)
    (h : outsideGeneralGovernment.Holds s) : ¬ GenuineConflictAt boardDecides noBorrowing s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self .., hp, h⟩)

/-- ZOI čl. 20 tač. p read only as a rule on who decides inside the Institute: whoever takes a credit or loan for these
purposes needs the board's decision. -/
def onlyInternalCompetence : Norm Situation Conduct :=
  { boardDecides with
    deontic := .duty fun _ c => ∀ b, c = some b → (b.instrument = .credit ∨ b.instrument = .loan) → b.decidedByBoard = true }

/-- On that reading not borrowing honours both. -/
theorem no_conflict_if_only_internal_competence (s : Situation) :
    ¬ GenuineConflictAt onlyInternalCompetence noBorrowing s := by
  intro ⟨⟨_, _, hc⟩, _⟩
  refine hc none ⟨?_, rfl⟩
  intro b hb
  cases hb

/-- The cantonal permission if ZOD čl. 14 st. 3 binds the canton, so that its law gives way to the debt law. -/
def boardDecidesGivingWay : Norm Situation Conduct :=
  { boardDecides with yields := fun src => src.act = debtLaw }

/-- On that reading the collision is settled for the ban. -/
theorem settled_if_clause_reaches_canton : Settled noBorrowing boardDecidesGivingWay := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.canton "Zeničko-dobojski" = .fbih from hp.1)
  | posterior => exact nomatch (show Jurisdiction.canton "Zeničko-dobojski" = .fbih from hp.1)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih2008CrossCheck
