import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0643, cross-check (MH-725)

Second formalization, written without reading `BihLaw.Findings.Bih0643` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-725 and the text in
`corpus/fbih/pravilnik-o-visini-i-nacinu-raspodjele-naknada-za-svjedodzbu-o-zdravstvenom-stanju-zivotinja/`
(55/12; the act lists show no amending act, `meta.json`).

**The text.** čl. 5: "Veterinarsko-zdravstvene preglede i kontrole životinja iz uvoza obavlja kantonalna
veterinarska inspekcija u objektima za klanje i objektima za obavljanje karantena uvezenih životinja prilikom
istovara životinja i za to se plaća naknada za: a) kopitare, papkare, perad, kuniće, divljač i ptice i to:
1. od 10 do 25 t 20 KM 2. od 5 do 10 t 16 KM 3. od 2,5 do 5 t 11 KM 4. do 2,5 t 8 KM". čl. 10 confirms who
examines: "pregled i kontrolu pošiljki životinja iz uvoza u objektima za klanje i objektima za obavljanje
karantena uvezenih životinja obavljaju kantonalni veterinarski inspektori". The measure is the weight in tonnes
of the imported animals unloaded (the consignment, "pošiljki životinja iz uvoza", čl. 10); both points measure
the same quantity, which is all the conflict needs.

**Reading of the band ends.** "od x" and "do x" both include x. 55/12 has no pair of its own that settles it;
the reading is that of ordinary legal usage ("od … do …" names both ends), and of the same minister's rulebook on
charges for veterinary examinations (Službene novine Federacije BiH 51/11, issued under the same clauses: čl. 118
st. 1 tač. 2 of the Zakon o veterinarstvu and the state Odluka o veterinarskoj svjedodžbi), whose pairs "do 2000
komada" / "od 2001" (čl. 5 st. 1 tač. 5) and "do 1.000 kg" / "od 1.001 kg" (čl. 10 tač. 1) leave no hole only if
"do x" takes x. Read so, a consignment of exactly 10 t is in point 1 ("od 10 do 25 t") and point 2 ("od 5 do
10 t"); likewise 5 t in points 2 and 3, and 2,5 t in points 3 and 4. Under an exclusive "do" the list would be a
clean split (`no_collide_if_exclusive`): the finding stands on the inclusive reading.

**Other provisions checked.** 55/12 has no surcharge, reduction or exception touching čl. 5 (čl. 8 st. 2: the
charge goes to the budgets, without VAT; čl. 9 covers čl. 3, 6, 7 only). The animals of tač. a are named by
kind; tač. b (fish, bees, laboratory animals …) is a separate list.

**The norms.** Each point of tač. a is a duty to pay its amount. Conditions: animals from import, examined by
the cantonal veterinary inspection on unloading in a slaughter establishment or a quarantine establishment for
imported animals, animals of the kinds of tač. a, and their weight in the point's band. The conduct is the
amount paid, in fening.

**Priority.** One article of one rulebook, no clause on priority, bands that cross (20 t only in point 1, 7 t
only in point 2): `genuine_of_one_act`.
-/

namespace BihLaw.Findings.Bih0643CrossCheck

open BihLaw BihLaw.Patterns

/-- One unloading of imported animals. -/
structure Situation where
  /-- "životinja iz uvoza" -/
  fromImport : Bool
  /-- "u objektima za klanje i objektima za obavljanje karantena uvezenih životinja" -/
  slaughterOrQuarantine : Bool
  /-- "prilikom istovara životinja" -/
  onUnloading : Bool
  /-- "obavlja kantonalna veterinarska inspekcija" (čl. 5, čl. 10) -/
  byCantonalInspection : Bool
  /-- tač. a: "kopitare, papkare, perad, kuniće, divljač i ptice" -/
  groupA : Bool
  /-- the weight of the animals unloaded, in kg -/
  weightKg : Nat
  deriving DecidableEq, Repr

/-- The amount paid, in fening. -/
abbrev Conduct := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja"
    gazette := "Službene novine Federacije BiH 55/12", article }

/-- A point of čl. 5 tač. a: the amount `amount` is due. -/
def point (article : String) (band : Band .count) (amount : Nat) : Norm Situation Conduct :=
  { source := src article
    enacted := 20120628
    scope := fun s => s.fromImport = true ∧ s.slaughterOrQuarantine = true ∧ s.onUnloading = true ∧
      s.byCantonalInspection = true ∧ s.groupA = true ∧ band.Contains ⟨s.weightKg⟩
    deontic := .duty fun _ c => c = amount }

/-- čl. 5 tač. a point 1: "od 10 do 25 t 20 KM". -/
def from10to25t : Norm Situation Conduct :=
  point "čl. 5 tač. a podtač. 1" { lower := .atLeast ⟨10000⟩, upper := .atMost ⟨25000⟩ } (km 20).val

/-- čl. 5 tač. a point 2: "od 5 do 10 t 16 KM". -/
def from5to10t : Norm Situation Conduct :=
  point "čl. 5 tač. a podtač. 2" { lower := .atLeast ⟨5000⟩, upper := .atMost ⟨10000⟩ } (km 16).val

/-- čl. 5 tač. a point 3: "od 2,5 do 5 t 11 KM". -/
def from2500to5t : Norm Situation Conduct :=
  point "čl. 5 tač. a podtač. 3" { lower := .atLeast ⟨2500⟩, upper := .atMost ⟨5000⟩ } (km 11).val

/-- čl. 5 tač. a point 4: "do 2,5 t 8 KM". -/
def upTo2500 : Norm Situation Conduct :=
  point "čl. 5 tač. a podtač. 4" { upper := .atMost ⟨2500⟩ } (km 8).val

/-- Imported cattle of exactly 10 t unloaded in a slaughterhouse and examined by the cantonal inspection. -/
def witness : Situation :=
  { fromImport := true, slaughterOrQuarantine := true, onUnloading := true, byCantonalInspection := true
    groupA := true, weightKg := 10000 }

def ofKg (kg : Nat) : Situation := { witness with weightKg := kg }

theorem clash_of_ne {a b : Nat} (h : a ≠ b) (s : Situation) :
    Deontic.Clash (S := Situation) (C := Conduct) (.duty fun _ c => c = a) (.duty fun _ c => c = b) s :=
  fun _ hc => h (hc.1.symm.trans hc.2)

/-- In the witness, imported animals of tač. a weighing exactly 10 t are examined on unloading in a
slaughterhouse: point 1 ("od 10 do 25 t") and point 2 ("od 5 do 10 t") both take 10 t, so the charge is 20 KM
under one and 16 KM under the other. Same article, crossing bands, no priority clause: genuine. -/
theorem conflict : GenuineConflict from10to25t from5to10t :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
     clash_of_ne (by decide) witness⟩
    rfl (t₁ := ofKg 20000) (t₂ := ofKg 7000)
    ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 5 t: point 2 (16 KM) and point 3 (11 KM). -/
theorem conflict_5t : GenuineConflict from5to10t from2500to5t :=
  genuine_of_one_act (s := ofKg 5000)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := ofKg 7000) (t₂ := ofKg 3000)
    ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at 2,5 t: point 3 (11 KM) and point 4 (8 KM). -/
theorem conflict_2500kg : GenuineConflict from2500to5t upTo2500 :=
  genuine_of_one_act (s := ofKg 2500)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
     Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
     clash_of_ne (by decide) _⟩
    rfl (t₁ := ofKg 3000) (t₂ := ofKg 2000)
    ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.2.2.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: one kg past 10 t, only point 1 governs. -/
theorem no_collide_10001kg : ¬ Collide from10to25t from5to10t (ofKg 10001) :=
  fun h => absurd h.2.1.1.2.2.2.2.2 (by decide)

/-- Control: animals examined elsewhere than on unloading in a slaughter or quarantine establishment are
outside čl. 5. -/
theorem no_collide_elsewhere :
    ¬ Collide from10to25t from5to10t { witness with slaughterOrQuarantine := false } :=
  fun h => absurd h.1.1.2.1 (by decide)

/-- Control: if "do 10 t" excluded its figure, points 1 and 2 would not meet at 10 t. -/
theorem no_collide_if_exclusive :
    ¬ Collide from10to25t
      (point "čl. 5 tač. a podtač. 2" { lower := .atLeast ⟨5000⟩, upper := .below ⟨10000⟩ } (km 16).val)
      witness :=
  fun h => absurd h.2.1.1.2.2.2.2.2 (by decide)

end BihLaw.Findings.Bih0643CrossCheck
