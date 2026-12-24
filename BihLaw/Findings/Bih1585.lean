import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1585 (rejected): the amount of Zapadnohercegovački kanton's internal borrowing: the Assembly decides on it (2026 budget execution law čl. 51 st. 2) and the cantonal Government adopts the special decision that sets it (FBiH debt law čl. 19 st. 2)

Formalized in MH-1109.

* Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine ŽZH 28/25, 14/26) čl. 51 st. 2: 'O visini
  zaduživanja Županije i jamstava Županije odlučuje Skupština na prijedlog Vlade, u skladu s iznosima i namjenama utvrđenih godišnjim
  Proračunom i Zakonom o izvršavanju Proračuna.' Čl. 50: the canton borrows up to 2.000.000 KM in 2026.
* Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25) čl. 19 st. 1: the budget and
  the execution law are 'opća ovlaštenja za zaduživanje tokom fiskalne godine … do propisanog iznosa'; st. 2: 'U skladu sa odredbama propisa iz
  člana 12. st. (1), (2) i (4) Zakona … vlada kantona … donose posebnu odluku o zaduženju kojom se utvrđuje visina i svrha zaduženja, …'.

**Why both can be honoured.** Each provision asks for an act of one body; neither says that only that body may act, and neither forbids the
act of the other. The Government proposes an amount, the Assembly decides on it, and the Government then adopts its special decision with that
amount. The borrowing has the decision the debt law asks for, so čl. 7 st. 1 of that law (borrowing not made in its way is not valid) is not
touched, and the federal law already binds the Government's decision to an amount the Assembly has set (čl. 12 st. 1, čl. 19 st. 1).

* Conduct: the amount the Assembly decides on and the amount in the Government's special decision (`none`: no such act), in KM.
* **The reading not taken**: čl. 19 st. 2 as giving the amount to the Government *alone*. Then the provisions collide (`clash_if_exclusive`).
  Its words ('donose posebnu odluku … kojom se utvrđuje visina') say what the Government's decision contains, not that nobody may decide before
  it.
-/

namespace BihLaw.Findings.Bih1585

/-- An internal loan of the canton in 2026. -/
structure Loan where
  /-- The yearly limit of the budget and the execution law, in KM (čl. 50: 2.000.000). -/
  limit : Nat
  deriving Repr

/-- The acts on the amount, in KM. -/
structure Acts where
  /-- The Assembly's decision on the amount, on the Government's proposal. -/
  assembly : Option Nat
  /-- The amount in the Government's special decision on borrowing. -/
  government : Option Nat
  deriving Repr

/-- Budget execution law čl. 51 st. 2 (quoted above). Conditions: borrowing of the canton. Compliant: the Assembly decides on the amount, within
the limit. -/
def assemblyDecides : Norm Loan Acts :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu",
        gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 51 st. 2" }
    enacted := 20251223
    scope := fun _ => True
    deontic := .duty fun l a => ∃ n, a.assembly = some n ∧ n ≤ l.limit }

/-- Debt law čl. 19 st. 2 with st. 1 (quoted above). Conditions: internal borrowing of the canton. Compliant: the cantonal Government adopts the
special decision that sets the amount, within the limit; where the Assembly has decided on an amount, that is the amount of the loan. -/
def governmentDecides : Norm Loan Acts :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 19 st. 2" }
    enacted := 20250626
    scope := fun _ => True
    deontic := .duty fun l a => ∃ n, a.government = some n ∧ n ≤ l.limit ∧ ∀ m, a.assembly = some m → n = m }

/-- For every loan and every amount within the limit, the Assembly's decision followed by the Government's with the same amount honours both. -/
theorem compatible (l : Loan) (n : Nat) (h : n ≤ l.limit) :
    (∃ k, (Acts.mk (some n) (some n)).assembly = some k ∧ k ≤ l.limit) ∧
      ∃ k, (Acts.mk (some n) (some n)).government = some k ∧ k ≤ l.limit ∧
        ∀ m, (Acts.mk (some n) (some n)).assembly = some m → k = m :=
  ⟨⟨n, rfl, h⟩, n, rfl, h, fun _ hm => Option.some.inj hm⟩

/-- The two provisions collide in no case. -/
theorem not_genuine : ¬ GenuineConflict assemblyDecides governmentDecides :=
  fun ⟨l, ⟨_, _, h⟩, _⟩ => h ⟨some 0, some 0⟩ (compatible l 0 (Nat.zero_le _))

/-- The reading not taken: the Government alone decides on the amount. -/
def governmentAlone : Norm Loan Acts :=
  { governmentDecides with deontic := .duty fun l a => a.assembly = none ∧ ∃ n, a.government = some n ∧ n ≤ l.limit }

theorem clash_if_exclusive : GenuineConflict assemblyDecides governmentAlone :=
  ⟨⟨2000000⟩,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨⟨_, h1, _⟩, h2, _⟩ => Option.noConfusion (h2.symm.trans h1)⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun e => e) (fun e => e)⟩

end BihLaw.Findings.Bih1585
