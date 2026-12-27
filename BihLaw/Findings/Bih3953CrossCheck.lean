import BihLaw.Defeasible

/-!
# BIH-3953, cross-check (MH-2643): no enforcement on public money against a final judgment

Written from the articles, before the first module was opened.

* RS Закон о извршном поступку čl. 166 st. 7 (119/26): 'Одредбе овог члана не примјењују се на новчана средства потребна за обављање послова од општег
  интереса Републике Српске, градова, општина и јавних предузећа која су неопходна за обављање послова од општег интереса, а која се налазе
  код банака у Републици Српској и на подручју Босне и Херцеговине.' St. 8: the same for enforcement 'започети прије ступања на снагу овог закона, а у
  којима извршење на новчаним средствима извршеника није у цијелости спроведено'; it ends 'у складу са ставом 7'.
* Protokol uz Konvenciju čl. 1: 'Svako fizičko ili pravno lice ima pravo na neometano uživanje svoje imovine. Niko ne može biti lišen svoje imovine,
  osim u javnom interesu i pod uvjetima predviđenim zakonom i općim načelima međunarodnog prava.' Konvencija čl. 6 st. 1: a hearing 'u razumnom roku'.
* Ustav BiH čl. II st. 2: the Convention and its protocols apply directly and 'imaju prioritet nad svim ostalim zakonima'; st. 6 binds 'svi sudovi'.

**No other way in the act.** Čl. 166 is the only basis for enforcement on money in a bank account, and čl. 7 st. 3 takes the other property
needed for work of general interest out too. So the court may take nothing from this money.

**A final judgment is protected.** The texts do not say so. The European Court does: a claim under a final judgment is a possession and its execution
part of čl. 6 (Burdov v. Russia, 59498/00, §§ 34, 35, 40; Jeličić v. Bosnia and Herzegovina, 41183/02, §§ 38, 48, on a statutory ban in Republika Srpska; read on
HUDOC, not in `corpus/`). Without it nothing collides (`no_collision_if_judgment_unprotected`).

**Open terms.** Whether money is needed for work of general interest is for the enforcement court; whether the ban is justified in the case is for the
courts. Lack of money is no excuse for a public debtor, a delay may be justified (Jeličić §§ 39, 42, 45; Čolić and Others, 1218/07, § 15: a ban for a whole class of judgments).
Both are hypotheses of the theorem.
-/

namespace BihLaw.Findings.Bih3953CrossCheck

inductive Debtor where
  | republic | town | municipality | publicCompany | other
  deriving DecidableEq

/-- An enforcement of a money claim on a debtor's money in a bank account. Amounts in KM. -/
structure Case where
  debtor : Debtor
  /-- The claim is laid down in a final, enforceable court judgment. -/
  finalJudgment : Bool
  /-- The time for payment has passed so long ago that waiting is no longer 'u razumnom roku'. -/
  overdue : Bool
  /-- What is still owed. -/
  owed : Nat
  /-- What the creditor gets in another way: paid by the debtor, or from money or property the ban does not cover. -/
  otherwise : Nat
  /-- The money is with a bank in Republika Srpska or elsewhere in BiH. -/
  bankInBiH : Bool
  /-- The enforcement began before 119/26 came into force. -/
  begunBefore : Bool
  /-- It has been carried out in full. -/
  completed : Bool

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о извршном поступку"
    gazette := "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26"
    article := "čl. 166 st. 7, 8" }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Protokol uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda (Protokol broj 1)"
    gazette := "Službeni glasnik BiH 6/99; text read: Council of Europe / European Court of Human Rights, Bosnian translation"
    article := "čl. 1 (and Konvencija čl. 6 st. 1; Ustav BiH čl. II st. 2, 6)" }

def needed : OpenTerm Case :=
  { term := "новчана средства потребна за обављање послова од општег интереса"
    source := rsSource
    decidedBy := "the enforcement court (čl. 4, 166; on the bank's notice čl. 170)"
    why := "the act does not say which money is needed, nor lists the work of general interest" }

def justified : OpenTerm Case :=
  { term := "u javnom interesu i pod uvjetima predviđenim zakonom"
    source := protocolSource
    decidedBy := "the courts of BiH, the Constitutional Court and the European Court of Human Rights"
    why := "whether the public interest outweighs the creditor's right depends on the case: the length, the sum, what the creditor is offered instead" }

/-- Čl. 166 st. 7 and 8. Conditions: a debtor of the list; money needed for work of general interest, with a bank in BiH; an enforcement begun
later, or begun before and not finished. Content: nothing is taken from this money (the conduct is the sum in KM the court has the bank transfer). -/
def ban : Norm Case Nat :=
  { source := rsSource
    enacted := 20261212
    scope := fun s => s.debtor ≠ .other ∧ needed.Holds s ∧ s.bankInBiH = true ∧ (s.begunBefore = false ∨ s.completed = false)
    deontic := .duty fun _ km => km = 0 }

/-- Protocol čl. 1 with Convention čl. 6 st. 1, for the court (Ustav BiH čl. II st. 6). Conditions: a final judgment, still unpaid beyond a reasonable time.
Exception: an interference justified in the public interest. Content: with what comes from elsewhere the creditor gets what is owed. -/
def execution : Norm Case Nat :=
  { source := protocolSource
    scope := fun s => s.finalJudgment = true ∧ s.overdue = true ∧ 0 < s.owed
    exceptions := [{ source := protocolSource, holds := justified.Holds }]
    outranks := fun src => src.jurisdiction = .rs
    deontic := .duty fun s km => s.owed ≤ km + s.otherwise }

/-- A worker's final judgment for 20.000 KM of unpaid wages against a municipality, unpaid for years. Enforcement was begun before 119/26. The
municipality pays nothing and has no other money or property that may be taken. -/
def witness : Case := ⟨.municipality, true, true, 20000, 0, true, true, false⟩

theorem unsettled : ¬ Settled ban execution ∧ ¬ Settled execution ban :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both norms govern and the creditor cannot get the whole sum in another way, they collide. -/
theorem genuineAt (s : Case) (hb : ban.scope s) (he : execution.scope s) (hj : ¬ justified.Holds s) (h : s.otherwise < s.owed) :
    GenuineConflictAt ban execution s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hb, ⟨he, ?_⟩, ?_⟩, unsettled⟩
  · intro e hm
    cases hm with
    | head => exact hj
    | tail _ h => cases h
  · intro km ⟨h0, h1⟩
    have h0 : km = 0 := h0
    have h1 : s.owed ≤ km + s.otherwise := h1
    omega

/-- **BIH-3953.** If the municipality's money is needed for work of general interest and the public interest does not justify the ban in the worker's
case, the court may take nothing and must have the judgment carried out. -/
theorem conflict (hn : needed.Holds witness) (hj : ¬ justified.Holds witness) : GenuineConflict ban execution :=
  ⟨witness, genuineAt witness ⟨by decide, hn, rfl, Or.inr rfl⟩ ⟨rfl, rfl, by decide⟩ hj (by decide)⟩

/-- The same worker with an enforcement begun after 119/26 (st. 7 alone). -/
def witnessNew : Case := { witness with begunBefore := false }

theorem conflict_new (hn : needed.Holds witnessNew) (hj : ¬ justified.Holds witnessNew) : GenuineConflictAt ban execution witnessNew :=
  genuineAt witnessNew ⟨by decide, hn, rfl, Or.inl rfl⟩ ⟨rfl, rfl, by decide⟩ hj (by decide)

/-- The Convention's norm is the one to apply (Ustav BiH čl. II st. 2); this does not settle the pair. -/
theorem convention_first : PrevailsBy .superior execution ban := ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- Control: where the ban is justified nothing collides. -/
theorem no_collision_if_justified (s : Case) (h : justified.Holds s) : ¬ Collide ban execution s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Control: where the creditor is paid in full from elsewhere both can be met. -/
theorem no_collision_if_paid_otherwise (s : Case) (h : s.owed ≤ s.otherwise) : ¬ Collide ban execution s :=
  fun hc => hc.2.2 0 ⟨rfl, by show s.owed ≤ 0 + s.otherwise; omega⟩

/-- Control: other money of the debtor is outside the ban. -/
theorem no_collision_if_not_needed (s : Case) (h : ¬ needed.Holds s) : ¬ Collide ban execution s :=
  fun hc => h hc.1.1.2.1

/-- Reading not taken: the two texts protect the way to the judgment and not its execution, so they ask nothing of the enforcement court. -/
def executionUnprotected : Norm Case Nat := { execution with deontic := .duty fun _ _ => True }

theorem no_collision_if_judgment_unprotected (s : Case) : ¬ Collide ban executionUnprotected s :=
  fun hc => hc.2.2 0 ⟨rfl, trivial⟩

end BihLaw.Findings.Bih3953CrossCheck
