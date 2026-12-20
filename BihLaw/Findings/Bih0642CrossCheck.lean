import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0642, cross-check (MH-725)

Second formalization, written without reading `BihLaw.Findings.Bih0642` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-725 and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(51/11 with 55/12, 5/16 and 62/21 applied by the project; no amending rulebook touches čl. 2, 4, 19 or 21 st. 2).

**The text.** čl. 19: "Za obavljene veterinarsko-zdravstvene preglede i kontrolu pošiljki iz uvoza u objektima
za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla, prehrambenih proizvoda,
veterinarskih lijekova, medicinskih pomagala, hrane za životinje i otpadaka prilikom istovara plaća se naknada
za: a) pošiljke mesa, mesa peradi, mesa divljači, proizvoda od mesa, ribe, školjki, rakova, jaja i proizvoda od
jaja i ostale proizvode životinjskog porijekla i to: 1. od 10 do 25 t 60,00 KM 2. od 5 do 10 t 50,00 KM 3. od 2,5
do 5 t 40,00 KM 4. od 1,5 t do 2,5 t 20,00 KM". čl. 2 defines "težina pošiljke: … neto težinu utovarene pošiljke
nezavisno o nosivosti prijevoznog sredstva" and "pošiljka: … životinje, proizvode životinjskog porijekla i otpad
životinjskog porijekla, koji se otpremaju jednim prijevoznim sredstvom, nezavisno o broju pošiljalaca ili
primalaca". So the measure is the consignment's net weight, and the charge is one amount per consignment.

**Reading of the band ends.** "od x" and "do x" both include x, as the act's own pairs show (čl. 5 st. 1 tač. 5
"do 2000 komada" / "od 2001 …"; čl. 10 tač. 1 "do 1.000 kg" / "od 1.001 kg …"; čl. 18 "do 50 t" / "Preko 50 t").
Read so, a consignment of exactly 10 t net is in point 1 ("od 10 do 25 t") and point 2 ("od 5 do 10 t"), and
likewise 5 t in points 2 and 3 and 2,5 t in points 3 and 4. Under an exclusive "do" the list of tač. a would be a
clean split; the act's usage elsewhere rules that reading out.

**Other provisions checked.** čl. 4 st. 1 (30% more outside working hours) raises both amounts alike (78,00
against 65,00 KM): modelled, the clash stays. čl. 4 st. 2 transport costs are a separate item. čl. 21 st. 2 (the
90% reduction) does not list čl. 19. Who carries out the examination (čl. 20, 22, 26) decides only where the
charge goes, not its amount. No provision makes an exception to čl. 19 tač. a.

**The norms.** Each point of tač. a is a duty to pay its amount for the consignment. Conditions: a consignment
from import, examined on unloading in an establishment for chilling, freezing and storage of the goods the
lead-in lists, a consignment of the goods of tač. a, and its net weight in the point's band. The conduct is the
amount paid, in fening.

**Priority.** One article of one rulebook, no clause on priority, bands that cross (20 t only in point 1, 7 t
only in point 2): `genuine_of_one_act`.
-/

namespace BihLaw.Findings.Bih0642CrossCheck

open BihLaw BihLaw.Patterns

/-- One consignment examined on unloading. -/
structure Situation where
  /-- "pošiljki iz uvoza" -/
  fromImport : Bool
  /-- "u objektima za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla,
  prehrambenih proizvoda, …" -/
  coldStore : Bool
  /-- "prilikom istovara" -/
  onUnloading : Bool
  /-- tač. a: "pošiljke mesa, mesa peradi, mesa divljači, proizvoda od mesa, ribe, školjki, rakova, jaja i
  proizvoda od jaja i ostale proizvode životinjskog porijekla" -/
  meatAndOtherAnimalProducts : Bool
  /-- "težina pošiljke" (čl. 2): net weight of the consignment, in kg -/
  netWeightKg : Nat
  /-- examinations outside working hours (čl. 4 st. 1) -/
  outsideWorkingHours : Bool
  deriving DecidableEq, Repr

/-- The amount paid for the consignment, in fening. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The amount due for a printed base amount, raised by 30% outside working hours (čl. 4 st. 1). -/
def Due (base : Nat) (s : Situation) (c : Conduct) : Prop :=
  c * 10 = base * (if s.outsideWorkingHours then 13 else 10)

/-- A point of čl. 19 tač. a. -/
def point (article : String) (band : Band .count) (base : Nat) : Norm Situation Conduct :=
  { source := src article
    enacted := 20110811
    scope := fun s => s.fromImport = true ∧ s.coldStore = true ∧ s.onUnloading = true ∧
      s.meatAndOtherAnimalProducts = true ∧ band.Contains ⟨s.netWeightKg⟩
    deontic := .duty (Due base) }

/-- čl. 19 tač. a point 1: "od 10 do 25 t 60,00 KM". -/
def from10to25t : Norm Situation Conduct :=
  point "čl. 19 tač. a podtač. 1" { lower := .atLeast ⟨10000⟩, upper := .atMost ⟨25000⟩ } (km 60).val

/-- čl. 19 tač. a point 2: "od 5 do 10 t 50,00 KM". -/
def from5to10t : Norm Situation Conduct :=
  point "čl. 19 tač. a podtač. 2" { lower := .atLeast ⟨5000⟩, upper := .atMost ⟨10000⟩ } (km 50).val

/-- čl. 19 tač. a point 3: "od 2,5 do 5 t 40,00 KM". -/
def from2500to5t : Norm Situation Conduct :=
  point "čl. 19 tač. a podtač. 3" { lower := .atLeast ⟨2500⟩, upper := .atMost ⟨5000⟩ } (km 40).val

/-- čl. 19 tač. a point 4: "od 1,5 t do 2,5 t 20,00 KM". -/
def from1500to2500 : Norm Situation Conduct :=
  point "čl. 19 tač. a podtač. 4" { lower := .atLeast ⟨1500⟩, upper := .atMost ⟨2500⟩ } (km 20).val

/-- An imported meat consignment of exactly 10 t net, unloaded and examined in a cold store in working hours. -/
def witness : Situation :=
  { fromImport := true, coldStore := true, onUnloading := true, meatAndOtherAnimalProducts := true
    netWeightKg := 10000, outsideWorkingHours := false }

def ofKg (kg : Nat) : Situation := { witness with netWeightKg := kg }

theorem clash_of_ne {b₁ b₂ : Nat} (h : b₁ ≠ b₂) (s : Situation) :
    Deontic.Clash (.duty (Due b₁)) (.duty (Due b₂)) s := by
  intro c ⟨h₁, h₂⟩
  apply h
  have hk : 0 < (if s.outsideWorkingHours then 13 else 10) := by split <;> decide
  exact Nat.eq_of_mul_eq_mul_right hk (h₁.symm.trans h₂)

/-- In the witness, an imported consignment of meat of exactly 10 t net is examined on unloading in a cold
store: point 1 ("od 10 do 25 t") and point 2 ("od 5 do 10 t") of čl. 19 tač. a both take it, so the charge is
60,00 KM under one and 50,00 KM under the other. Same article, crossing bands, no priority clause: genuine. -/
theorem conflict : GenuineConflict from10to25t from5to10t :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
     clash_of_ne (by decide) witness⟩
    rfl (t₁ := ofKg 20000) (t₂ := ofKg 7000)
    ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 5 t: point 2 (50,00 KM) and point 3 (40,00 KM). -/
theorem conflict_5t : GenuineConflict from5to10t from2500to5t :=
  genuine_of_one_act (s := ofKg 5000)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := ofKg 7000) (t₂ := ofKg 3000)
    ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 2,5 t: point 3 (40,00 KM) and point 4 (20,00 KM). -/
theorem conflict_2500kg : GenuineConflict from2500to5t from1500to2500 :=
  genuine_of_one_act (s := ofKg 2500)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := ofKg 3000) (t₂ := ofKg 2000)
    ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: outside working hours both amounts rise by 30% and still differ. -/
theorem conflict_outside_hours :
    Collide from10to25t from5to10t { witness with outsideWorkingHours := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
   clash_of_ne (by decide) _⟩

/-- Control: one kg past 10 t, only point 1 governs. -/
theorem no_collide_10001kg : ¬ Collide from10to25t from5to10t (ofKg 10001) :=
  fun h => absurd h.2.1.1.2.2.2.2 (by decide)

/-- Control: if "do 10 t" excluded its figure, points 1 and 2 would not meet at 10 t. -/
theorem no_collide_if_exclusive :
    ¬ Collide from10to25t
      (point "čl. 19 tač. a podtač. 2" { lower := .atLeast ⟨5000⟩, upper := .below ⟨10000⟩ } (km 50).val)
      witness :=
  fun h => absurd h.2.1.1.2.2.2.2 (by decide)

end BihLaw.Findings.Bih0642CrossCheck
