import BihLaw.Findings.Bih3951

/-!
# BIH-3953: no enforcement of a final judgment on a public debtor's money needed for work of general interest (RS Zakon o izvršnom postupku čl. 166 st. 7, 8) vs the right to property and to have a judgment carried out (Protocol 1 to the European Convention čl. 1; Convention čl. 6)

Formalized in MH-2642. The result rests on two open terms (`publicInterest`; `generalInterest`, a plain fact here until the cross-check, MH-2643). This module also holds the source of Protocol 1 that `Bih3954` uses.

**The law** ("ZIP"), čl. 166 st. 7: 'Одредбе овог члана не примјењују се на новчана средства потребна за обављање послова од општег интереса Републике Српске, градова, општина и јавних предузећа која су неопходна за обављање послова од општег интереса, а која се налазе код банака у
Републици Српској и на подручју Босне и Херцеговине.' St. 8 applies it to enforcement already begun and has it finished 'у складу са ставом 7'. Čl. 7 takes other property needed for such work out of enforcement as well. The law sets no time, no share and no other way to be paid. St. 7 and 8 are of
119/26; its gazette page was not found and the text read is the one the National Assembly adopted.

**Protocol 1**, čl. 1: 'Svako fizičko ili pravno lice ima pravo na neometano uživanje svoje imovine. Niko ne može biti lišen svoje imovine, osim u javnom interesu i pod uvjetima predviđenim zakonom i općim načelima međunarodnog prava.' The second paragraph leaves the state laws on the use of
property 'u skladu s općim interesima'. A claim under a final judgment is such property and čl. 6 of the Convention covers its enforcement: Čolić and Others v. BiH, 1218/07, § 15 (read in MH-2631), on a law of RS that suspended a class of final judgments.

**Who is bound.** The court and the bank, by the ZIP; the courts and all authorities of the entities also by the Convention (Ustav BiH čl. II st. 6).

**Priority.** Ustav BiH čl. II st. 2: the Convention and its protocols 'imaju prioritet nad svim ostalim zakonima' (`outranks`). That names the norm to apply and does not cure the law (`convention_superior`).

**Open term.** Whether leaving the creditor unpaid is 'u javnom interesu' and strikes a fair balance. That the exemption is fixed proves neither answer; the theorem supposes that for the witness it is no.
-/

namespace BihLaw.Findings.Bih3953

open BihLaw
open Bih3951 (zip)

def protocol (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Protokol uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda (Protokol broj 1)",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)", article }

/-- A creditor who asks for enforcement on the bank accounts of a debtor. -/
structure Debt where
  /-- a final and enforceable judgment orders the payment -/
  finalJudgment : Bool
  /-- the debt has not been paid in any way -/
  unpaid : Bool
  /-- the debtor is the Republic, a town, a municipality or a public company -/
  publicDebtor : Bool
  /-- the accounts hold money the debtor says is needed for work of general interest; whether it is, `generalInterest` says -/
  neededMoney : Bool
  /-- the accounts also hold other money that covers the debt -/
  otherMoney : Bool
  /-- enforcement had begun before 119/26 (st. 8) -/
  begunBefore : Bool
  deriving Repr

/-- From which money the court has the bank pay the creditor. -/
structure Payment where
  fromNeeded : Bool
  fromOther : Bool
  deriving Repr

/-- `Holds`: leaving this creditor without enforcement is in the public interest, with a fair balance. -/
def publicInterest : OpenTerm Debt :=
  { term := "u javnom interesu", source := protocol "čl. 1"
    decidedBy := "the court, in the end the Constitutional Courts and the European Court of Human Rights"
    why := "the article allows an interference in the public interest and leaves to the court whether this one strikes a fair balance" }

/-- `Holds`: the money on the accounts is needed for work of general interest. The ZIP does not say which money is. -/
def generalInterest : OpenTerm Debt :=
  { term := "новчана средства потребна за обављање послова од општег интереса", source := zip "čl. 166 st. 7"
    decidedBy := "the enforcement court (čl. 4, 166; on the bank's notice čl. 170)"
    why := "the act does not say which money is needed, nor list the work of general interest" }

/-- Čl. 166 st. 7 with st. 8 (quoted above): nothing is taken from the needed money, whenever the enforcement began. -/
def exempt : Norm Debt Payment :=
  { source := zip "čl. 166 st. 7, 8"
    enacted := 20261212
    scope := fun s => s.publicDebtor = true ∧ s.neededMoney = true ∧ generalInterest.Holds s
    deontic := .duty fun _ c => c.fromNeeded = false }

/-- Protocol 1 čl. 1 with Convention čl. 6 (quoted above): the final judgment is carried out, from money that is there, unless an exception holds. -/
def carriedOut (extra : List (Exception Debt)) : Norm Debt Payment :=
  { source := protocol "čl. 1"
    scope := fun s => s.finalJudgment = true ∧ s.unpaid = true
    exceptions := { source := protocol "čl. 1", holds := fun s => publicInterest.Holds s } :: extra
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s c => (c.fromNeeded = true ∧ s.neededMoney = true) ∨ (c.fromOther = true ∧ s.otherMoney = true) }

/-- A municipality whose accounts hold only needed money. -/
def witness : Debt := ⟨true, true, true, true, false, true⟩

theorem carriedOut_applies (hp : ¬ publicInterest.Holds witness) : (carriedOut []).applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact hp

/-- The witness in words: a final judgment gives a person damages against a municipality. Enforcement was begun before 119/26 and nothing has been paid. All the money on the municipality's accounts is, as the court finds, needed for work of general interest. St. 7 and 8 have the court and the bank take none of it;
if that is not in the public interest with a fair balance, Protocol 1 has the judgment carried out, and there is no other money. -/
theorem conflict (hn : generalInterest.Holds witness) (hp : ¬ publicInterest.Holds witness) : GenuineConflict exempt (carriedOut []) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hn⟩, carriedOut_applies hp, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  rintro c ⟨h, ⟨h', _⟩ | ⟨_, h'⟩⟩
  · exact Bool.noConfusion (h.symm.trans h')
  · exact Bool.noConfusion h'

/-- The Convention's protocol is the norm to apply. -/
theorem convention_superior : PrevailsBy .superior (carriedOut []) exempt :=
  ⟨.inr (.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

theorem no_collision_if_public_interest (s : Debt) (h : publicInterest.Holds s) : ¬ Collide exempt (carriedOut []) s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- A debtor with other money is made to pay from it. -/
theorem no_collision_if_other_money (s : Debt) (h : s.otherMoney = true) : ¬ Collide exempt (carriedOut []) s :=
  fun hc => hc.2.2 ⟨false, true⟩ ⟨rfl, .inr ⟨rfl, h⟩⟩

/-- A debt paid in another way needs no enforcement. -/
theorem no_collision_if_paid (s : Debt) (h : s.unpaid = false) : ¬ Collide exempt (carriedOut []) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- Not taken: a clear line drawn by the legislator is enough by itself. -/
def clearLine : Exception Debt :=
  { source := protocol "čl. 1", holds := fun s => s.publicDebtor = true ∧ s.neededMoney = true ∧ generalInterest.Holds s }

theorem no_collision_if_clear_line_enough (s : Debt) : ¬ Collide exempt (carriedOut [clearLine]) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.1.1

end BihLaw.Findings.Bih3953
