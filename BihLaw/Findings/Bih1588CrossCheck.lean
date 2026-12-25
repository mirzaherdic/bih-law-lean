import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1588, cross-check (MH-1448)

Second formalization, written without reading `BihLaw.Findings.Bih1588` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1448 and the texts in `corpus/`.

**The texts.**

* Execution law for 2026 čl. 15 st. 6: "Ministar financija može raspolagati sredstvima tekuće zalihe Proračuna do iznosa od 50.000 KM
  tromjesečno." Budget law of the canton čl. 59 st. 1: the use of the reserve "odobrava, do određenih iznosa sukladno Zakonu o
  izvršavanju proračuna, Vlada na prijedlog Ministarstva financija, predsjednik Vlade i ministar financija".
* FBiH budget law čl. 61 st. 1: "Korištenje sredstava tekuće rezerve iz člana 60. ovog zakona odobrava do određenih iznosa u skladu sa
  zakonom o izvršavanju budžeta Vlada na prijedlog Ministarstva finansija, premijer i zamjenici premijera." Čl. 66: "Odredbe čl. od
  46. do 65. ovog zakona shodno se primjenjuju kod izvršavanja budžeta kantona, gradova i općina i vanbudžetskih fondova."

**Readings.**

* A list of who approves is a rule of competence: nobody else may. The execution law is left the amounts ('do određenih
  iznosa'), not the persons, so čl. 61 st. 1 does not yield to it.
* 'Shodno' does not turn a deputy prime minister into the minister of finance: the canton has a prime minister and two deputies of its
  own (Constitution of the canton čl. 38: "Iz reda ministara imenuju se dva dopredsjednika Vlade."). The deputies are ministers,
  so a minister of finance who is also a deputy is on the federal list (`no_collision_dopredsjednik`); the witness is one who is not.
* The federal clause on contrary laws (čl. 105) names the law to apply. Between two legal orders that does not settle the
  pair (`docs/method/conflicts.md`, on čl. 113 of the misdemeanour law); it shows which norm gives way.
-/

namespace BihLaw.Findings.Bih1588CrossCheck

open BihLaw

/-- Who approves a payment from the reserve. -/
inductive Odobrava where
  | vladaNaPrijedlogMinistarstva
  | predsjednikVlade
  | dopredsjednikVlade
  /-- the minister of finance, as such -/
  | ministarFinancija
  deriving Repr, DecidableEq

/-- A payment from the reserve of a budget in the Federation. -/
structure Situation where
  zupanijskiProracun : Bool
  fiskalnaGodina : Nat
  /-- the payment, and what the minister already approved in the quarter, KM -/
  iznos : Nat
  ranijeUTromjesecju : Nat
  /-- the purpose is one the reserve may serve (both laws' articles on its use) -/
  dozvoljenaNamjena : Bool
  ministarJeDopredsjednik : Bool
  deriving Repr, DecidableEq

/-- Execution law čl. 15 st. 6 with budget law čl. 59 st. 1: the minister may approve up to 50.000 KM in a quarter. -/
def zupanijski : Norm Situation Odobrava where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 15 st. 6" }
  enacted := 20251223
  scope s := s.zupanijskiProracun = true ∧ s.fiskalnaGodina = 2026 ∧ s.dozvoljenaNamjena = true ∧
    s.iznos + s.ranijeUTromjesecju ≤ 50000
  deontic := .permission fun _ c => c = .ministarFinancija

/-- The permission's other source: čl. 59 st. 1 of the canton's budget law, which leaves the amount to the execution law. -/
def zupanijskiProracuni : Norm Situation Odobrava :=
  { zupanijski with
    source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 59 st. 1" }
    enacted := 20201231 }

/-- FBiH budget law čl. 61 st. 1 with čl. 66: only the Government, the prime minister and his deputies. -/
def federalni : Norm Situation Odobrava where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
      article := "čl. 61 st. 1, čl. 66" }
  enacted := 20140101
  scope s := s.dozvoljenaNamjena = true
  deontic := .duty fun s c => c = .ministarFinancija → s.ministarJeDopredsjednik = true

/-- 10.000 KM for an unforeseen expense in 2026, the first payment of the quarter; the minister of finance is not a deputy prime
minister. -/
def witness : Situation := ⟨true, 2026, 10000, 0, true, false⟩

/-- The minister alone may approve the witness payment under the canton's laws, and is not among those who approve it under the federal
law. -/
theorem conflict : GenuineConflict zupanijski federalni :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    .ministarFinancija, rfl, fun h => absurd (h rfl) (by decide)⟩, unsettled_of_order_ne (by decide) id id⟩

/-- The same with čl. 59 st. 1 of the canton's budget law. -/
theorem conflict_proracuni : GenuineConflict zupanijskiProracuni federalni :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    .ministarFinancija, rfl, fun h => absurd (h rfl) (by decide)⟩, unsettled_of_order_ne (by decide) id id⟩

/-- Control: a minister of finance who is also a deputy prime minister is on the federal list. -/
theorem no_collision_dopredsjednik (s : Situation) (h : s.ministarJeDopredsjednik = true) : ¬ Collide zupanijski federalni s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih1588CrossCheck
