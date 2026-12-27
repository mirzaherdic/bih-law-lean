import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3230, cross-check (MH-2410)

Second formalization, written without reading `BihLaw.Findings.Bih3230` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2410 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` ("the law") and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/` ("the rulebook").

**The texts.**

* Law čl. 54a st. 1: "Punoljetno fizičko lice koje je državljanin Bosne i Hercegovine sa stalnim mjestom prebivališta u Bosni i Hercegovini,
  koje je kupac stambenog objekta, ima pravo na povrat PDV-a prilikom kupovine prvog stambenog objekta." St. 2: a newly built
  house or flat in BiH, "namijenjeni za stanovanje".
* St. 4: "Ako se naknadnim provjerama UIO ili organa iz stava 3. ovog člana utvrdi postupanje suprotno odredbama ovog člana, UIO će naknadno
  obračunati i naplatiti PDV." St. 5: "Propise kojima će se bliže regulirati uslovi i način povrata PDV-a donosi Upravni odbor UIO."
* Rulebook čl. 105a st. 14: "Saglasno odredbi člana 54a. stav (4) Zakona o PDV-u, lice kojem je odobren povrat PDV-a po osnovu kupovine prvog stana
  ne može otuđiti nabavljeni stan prije isteka roka od 5 (pet) godina računajući od dana kada mu je rješenje kojim je odobren povrat uručeno."
* St. 15: a buyer who does is "dužan … obračunati, prijaviti i jednokratno platiti PDV … u iznosu koji je jednak ukupnom iznosu odobrenog povrata PDV-a
  uvećanom za pripadajući iznos kamate".

**Reading.** Čl. 54a ties the right to the buyer, the home and the moment of purchase ("prilikom kupovine"). Its st. 4 takes the refund back only for
conduct contrary to čl. 54a itself, and no paragraph speaks of keeping or selling the home. So a buyer who met st. 1 and 2 keeps the refund after a
sale. The rulebook names st. 4 as its basis, but adds the breach that st. 4 presupposes. The law does not say expressly that the
home may be sold, so the conduct compared here is only what happens to the refund once it was sold (st. 15);
`defeated_if_sale_is_a_breach` is the reading that finds the ban in st. 4.
-/

namespace BihLaw.Findings.Bih3230CrossCheck

open BihLaw

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article }

/-- A buyer whose refund was approved, and what became of the home. -/
structure Situation where
  adult : Bool
  citizen : Bool
  /-- permanent residence in BiH -/
  resident : Bool
  /-- the first home of the buyer -/
  firstHome : Bool
  /-- newly built, in BiH, intended for living (law čl. 54a st. 2) -/
  newHomeInBih : Bool
  /-- the refund was approved by a decision, served on the buyer -/
  refundApproved : Bool
  /-- later checks found conduct contrary to čl. 54a st. 1 or 2, for instance another home before or false papers (st. 4) -/
  breachOfArt54a : Bool
  /-- completed months from service of the decision to the sale, if the home was sold -/
  soldAfterMonths : Option Nat
  deriving DecidableEq, Repr

inductive Conduct where
  | keepRefund
  | repayWithInterest
  deriving DecidableEq, Repr

/-- Law čl. 54a st. 1 and 2: the refund belongs to a buyer who met the conditions; st. 4 is the only case in which it is taken back. -/
def lawKeep : Norm Situation Conduct :=
  { source := zpdv "čl. 54a st. 1"
    scope := fun s => s.adult = true ∧ s.citizen = true ∧ s.resident = true ∧ s.firstHome = true ∧ s.newHomeInBih = true ∧
      s.refundApproved = true
    exceptions := [ { source := zpdv "čl. 54a st. 4", holds := fun s => s.breachOfArt54a = true } ]
    deontic := .permission fun _ c => c = .keepRefund }

/-- Rulebook čl. 105a st. 14 and 15: sold before five years have run from service of the decision, the refund is repaid with interest. -/
def rulebookRepay : Norm Situation Conduct :=
  { source := pravilnik "čl. 105a st. 14 i 15"
    scope := fun s => s.refundApproved = true ∧ ∃ m, s.soldAfterMonths = some m ∧ m < 60
    deontic := .duty fun _ c => c = .repayWithInterest }

theorem collide_when_sold_early (s : Situation) (h : lawKeep.applies s) (m : Nat) (hm : s.soldAfterMonths = some m) (h60 : m < 60) :
    Collide lawKeep rulebookRepay s :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.2.2.2.2.2, m, hm, h60⟩, .keepRefund, rfl, fun hc => nomatch hc⟩

/-- An adult citizen living in Tuzla bought a first flat in a new building, got the refund lawfully, and sold the flat three years
after the decision was served, to move for work. -/
def witness : Situation :=
  { adult := true, citizen := true, resident := true, firstHome := true, newHomeInBih := true, refundApproved := true
    breachOfArt54a := false, soldAfterMonths := some 36 }

theorem witness_law : lawKeep.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawKeep, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

/-- Control: if a sale within five years were itself conduct contrary to čl. 54a, st. 4 would take the refund back and nothing would collide. -/
theorem defeated_if_sale_is_a_breach (s : Situation) (h : s.breachOfArt54a = true) : ¬ Collide lawKeep rulebookRepay s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

theorem unsettled : ¬ Settled lawKeep rulebookRepay ∧ ¬ Settled rulebookRepay lawKeep :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3230.** The witness met čl. 54a and broke nothing in it, so the law leaves it the refund; it sold within five years, so the
rulebook makes it repay with interest. A bylaw does not displace its law. -/
theorem conflict : GenuineConflict lawKeep rulebookRepay :=
  ⟨witness, collide_when_sold_early witness witness_law 36 rfl (by decide), unsettled⟩

/-- Control: čl. 54a st. 5 read as making the right of st. 1 give way to whatever the Governing Board prescribes. -/
def ifLawYields : Norm Situation Conduct :=
  { lawKeep with yields := fun src => src.rank = .bylaw }

theorem settled_if_law_yields : Settled rulebookRepay ifLawYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.law = Rank.bylaw)
  | posterior => cases (h.2.1 : Rank.law = Rank.bylaw)
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3230CrossCheck
