import BihLaw.Defeasible

/-!
# BIH-4440: support for parents in Kanton 10 on a bank account: no subject of enforcement (Uredba 5/26 čl. 10 st. 2) vs enforcement on all funds on the debtor's accounts (FBiH Zakon o izvršnom postupku čl. 166 st. 1)

* Uredba čl. 10 st. 2: 'Novčana potpora isplaćena na temelju ove uredbe ne može biti predmet ovrhe.' It is paid to the mother's bank account (čl. 8 st. 2).
* Zakon o izvršnom postupku (ZIP) čl. 166 st. 1: 'Izvršenje radi ostvarenja novčanog potraživanja prema izvršeniku može se provesti na svim sredstvima na njegovim računima kod banke, osim ako
  zakonom nije drukčije određeno.'
* ZIP čl. 138a (19/25): 'Izuzeta su od izvršenja primanja po osnovu socijalne i humanitarne pomoći, primanja po osnovu dodatka na djecu i primanja po osnovu stipendije i pomoći učenicima i studentima.'

The candidate had not seen čl. 138a. Whether this support is 'socijalna pomoć' is an `OpenTerm`; the conflict stands only if it is not.
-/

namespace BihLaw.Findings.Bih4440

open BihLaw

def zip (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršnom postupku",
    gazette := "Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25", article }

def uredba (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Uredba o novčanoj potpori roditeljima u prvoj godini života djeteta",
    gazette := "Narodne novine Hercegbosanske županije 5/26", article }

/-- Money on a debtor's bank account, on which a creditor with a money claim seeks enforcement. -/
structure Funds where
  /-- it is the support, paid under the decree -/
  support : Bool
  /-- child allowance, or a scholarship or aid to pupils and students (the other items of čl. 138a) -/
  childAllowanceOrScholarship : Bool
  /-- maintenance under the law, and the creditor's claim is not of that kind (čl. 137 st. 1) -/
  maintenance : Bool
  deriving DecidableEq, Repr

inductive Step where
  | enforces
  | leaves
  deriving DecidableEq, Repr

/-- 'primanja po osnovu socijalne … pomoći' (ZIP čl. 138a). -/
def socialAid : OpenTerm Funds :=
  { term := "primanja po osnovu socijalne i humanitarne pomoći", source := zip "čl. 138a",
    decidedBy := "the court that decides on enforcement, on the debtor's objection (čl. 47)",
    why := "the law does not define social aid: this support is financed as 'Beneficije za socijalnu zaštitu' (Uredba čl. 10 st. 1), but is paid whatever the parents earn" }

/-- ZIP čl. 166 st. 1 (quoted above), with the exemptions of čl. 137 st. 1 and 138a. The limits of čl. 138 speak of pay, pensions and like income, not of this support. 'osim ako zakonom nije drukčije
određeno' speaks of a law, and a Government decree is none: `yields` stays empty. -/
def onAllFunds : Norm Funds Step :=
  { source := zip "čl. 166 st. 1"
    scope := fun _ => True
    exceptions :=
      [ { source := zip "čl. 138a", holds := fun s => socialAid.Holds s ∨ s.childAllowanceOrScholarship = true },
        { source := zip "čl. 137 st. 1", holds := fun s => s.maintenance = true } ]
    deontic := .permission fun _ c => c = .enforces }

/-- Uredba čl. 10 st. 2 (quoted above): the support once paid. No exception. -/
def exempt : Norm Funds Step :=
  { source := uredba "čl. 10 st. 2"
    scope := fun s => s.support = true
    deontic := .duty fun _ c => c ≠ .enforces }

/-- 1.200 KM paid to the account of a mother with a well paid job; a creditor with a final judgment for 1.000 KM seeks enforcement on it. It is one payment for a birth, no child allowance. -/
def witness : Funds := ⟨true, false, false⟩

theorem zip_applies (h : ¬ socialAid.Holds witness) : onAllFunds.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [onAllFunds, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · rintro (h' | h')
    · exact h h'
    · exact Bool.false_ne_true h'
  · exact Bool.false_ne_true

/-- **BIH-4440.** If the support is no social aid, the law allows enforcement on it and the decree forbids it. Two legal orders and ranks, and neither text yields to the other. -/
theorem conflict (h : ¬ socialAid.Holds witness) : GenuineConflict onAllFunds exempt :=
  ⟨witness, ⟨zip_applies h, Norm.applies_of_no_exceptions rfl rfl, .enforces, rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The readings not taken -/

/-- If the support is social aid, the law exempts it too and nothing collides. -/
theorem no_collision_if_social_aid (s : Funds) (h : socialAid.Holds s) : ¬ Collide onAllFunds exempt s :=
  not_collide_of_defeated_left
    ⟨{ source := zip "čl. 138a", holds := fun s => socialAid.Holds s ∨ s.childAllowanceOrScholarship = true }, by simp [onAllFunds], Or.inl h⟩

/-- 'zakonom' read as any rule of law, a cantonal decree among them. -/
def onAllFundsYielding : Norm Funds Step :=
  { onAllFunds with yields := fun _ => True }

/-- Then the law gives way to the decree and the pair is settled. -/
theorem settled_if_decree_counts_as_law : Settled exempt onAllFundsYielding := by
  refine ⟨⟨.express, rfl, Or.inl trivial⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion (hp.1 : Jurisdiction.fbih = .canton "10")
  | posterior => exact Jurisdiction.noConfusion (hp.1 : Jurisdiction.fbih = .canton "10")
  | superior => exact hp.2 trivial
  | express => rcases hp with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih4440
