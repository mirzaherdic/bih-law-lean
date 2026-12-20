import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0642: charge for an imported consignment of meat or other products of animal origin of exactly 10 tonnes: 60,00 KM 'od 10 do 25 t' vs 50,00 KM 'od 5 do 10 t' (FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede i kontrolu, čl. 19 tač. a points 1–2)

Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu
na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; no official
consolidated text: the 51/11 text with the amending rulebooks applied, as `corpus/` holds it; čl. 2 (the
definitions used here), 4 and 19 are as 51/11 printed them). A rulebook of the Federal Minister of Agriculture, Water
Management and Forestry, in force on the day after publication (čl. 34). Formalized in MH-720.

Čl. 19: 'Za obavljene veterinarsko-zdravstvene preglede i kontrolu pošiljki iz uvoza u objektima za hlađenje,
zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla, prehrambenih proizvoda, veterinarskih
lijekova, medicinskih pomagala, hrane za životinje i otpadaka prilikom istovara plaća se naknada za: a) pošiljke
mesa, mesa peradi, mesa divljači, proizvoda od mesa, ribe, školjki, rakova, jaja i proizvoda od jaja i ostale
proizvode životinjskog porijekla i to: 1. od 10 do 25 t 60,00 KM 2. od 5 do 10 t 50,00 KM 3. od 2,5 do 5 t 40,00 KM
4. od 1,5 t do 2,5 t 20,00 KM b) pošiljke mlijeka i proizvoda od mlijeka … c) pošiljke hrane za životinje … d)
pošiljke veterinarskih lijekova, medicinska pomagala i sjemena za vještačko osjemenjavanje …'.

Čl. 2: 'težina pošiljke: podrazumijeva neto težinu utovarene pošiljke nezavisno o nosivosti prijevoznog sredstva';
'pošiljka: podrazumijeva životinje, proizvode životinjskog porijekla i otpad životinjskog porijekla, koji se
otpremaju jednim prijevoznim sredstvom, nezavisno o broju pošiljalaca ili primalaca'.

Čl. 4 st. 1: 'Za veterinarsko-zdravstvene preglede utvrđene ovim pravilnikom, koji se obavljaju izvan radnog vremena
plaća se naknada povećana za 30%.'

Modelling choices.
* Situation: one consignment ('pošiljka', čl. 2: what one vehicle carries): whether it is imported ('iz uvoza'),
  whether it is examined on unloading ('prilikom istovara') in a chilling, freezing and storage establishment of the
  kind the lead-in names, which list of čl. 19 its goods fall under (`Goods`: tač. a, b, c or d), its weight in
  kilograms (čl. 2: the net weight of the consignment, whatever the vehicle carries), and whether the examination was
  carried out outside working hours (čl. 4 st. 1). Kilograms, so the bands' ends are whole numbers (2,5 t =
  2 500 kg, 10 t = 10 000 kg).
* Conduct: the charge for the consignment, in fening (`Qty .fening`). Each point fixes one amount ('plaća se naknada
  … 60,00 KM'); the person the examination concerns pays it (čl. 29 st. 1), the veterinary inspector computes it
  (čl. 21 st. 1). Outside working hours the amount is increased by 30 % (čl. 4 st. 1), for both points alike;
  written as `charge · 10 = base · 13` so no rounding enters (78,00 against 65,00 KM).
* Not modelled, because they do not change the amount the points fix: the transport costs of čl. 4 st. 2; the 90 %
  reduction of čl. 21 st. 2, which names čl. 5-11 and 13, not čl. 19; where the money goes (čl. 20).
* Endpoints (the reading the finding rests on): 'od 10 do 25 t' includes 10 t and 25 t, 'od 5 do 10 t' includes 5 t
  and 10 t (the ordinary meaning of 'od' and 'do'). The points run downwards, so here the higher band begins 'od 10'
  where the lower one ends 'do 10'. Read 'do 10 t' as stopping below 10 t where the other point begins 'od 10' (a
  continuous ladder, likely the intent), the overlap disappears (`no_conflict_on_exclusive_reading`). The text does
  not say so. The same holds at 5 and 2,5 t in tač. a and at 10, 5 and 2,5 t in tač. b and c; they are not part of
  this finding.
* Priority: one act and one article, so *lex posterior* does not order the points; no clause of the rulebook says
  which prevails; neither band contains the other (20 t is in point 1 only, 7 t in point 2 only).
-/

namespace BihLaw.Findings.Bih0642

open BihLaw.Patterns

/-- The lists of čl. 19, by the goods of the consignment. -/
inductive Goods where
  /-- tač. a: 'mesa, mesa peradi, mesa divljači, proizvoda od mesa, ribe, školjki, rakova, jaja i proizvoda od jaja i
  ostale proizvode životinjskog porijekla' -/
  | meatAndOtherAnimalProducts
  /-- tač. b: 'mlijeka i proizvoda od mlijeka' -/
  | milk
  /-- tač. c: feed, its raw materials and additives, products of animal origin for industrial use, waste -/
  | feedIndustrialWaste
  /-- tač. d: 'veterinarskih lijekova, medicinska pomagala i sjemena za vještačko osjemenjavanje' -/
  | medicinesAndSemen
  deriving DecidableEq, Repr

/-- One consignment, for the charge of čl. 19. -/
structure Consignment where
  /-- 'pošiljke iz uvoza' -/
  imported : Bool
  /-- examined 'prilikom istovara' in an establishment 'za hlađenje, zamrzavanje i uskladištenje …' -/
  unloadedInColdStore : Bool
  goods : Goods
  /-- 'težina pošiljke' (čl. 2: net weight), in kilograms -/
  netKg : Nat
  /-- the examination was carried out outside working hours (čl. 4 st. 1) -/
  outsideHours : Bool
  deriving Repr

/-- Conduct: the charge for the consignment, in fening. -/
abbrev Charge := Qty .fening

/-- The amount due: the point's amount, increased by 30 % outside working hours (čl. 4 st. 1). -/
def Due (outside : Bool) (base c : Charge) : Prop :=
  if outside = true then c.val * 10 = base.val * 13 else c.val = base.val

theorem due_ne {o : Bool} {b₁ b₂ c : Charge} (hne : b₁.val ≠ b₂.val) : ¬ (Due o b₁ c ∧ Due o b₂ c) := by
  cases o <;> simp [Due] <;> omega

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 19's lead-in and of tač. a, common to its points. -/
def listA (c : Consignment) : Prop :=
  c.imported = true ∧ c.unloadedInColdStore = true ∧ c.goods = .meatAndOtherAnimalProducts

/-- Čl. 19 tač. a point 1: "Za obavljene veterinarsko-zdravstvene preglede i kontrolu pošiljki iz uvoza u objektima
za hlađenje, zamrzavanje i uskladištenje … prilikom istovara plaća se naknada za: a) pošiljke mesa, … i ostale
proizvode životinjskog porijekla i to: 1. od 10 do 25 t 60,00 KM"

Conditions encoded: an imported consignment examined on unloading in such an establishment, goods of tač. a, a net
weight from 10 000 to 25 000 kg, both included. Compliant: 60,00 KM (increased by 30 % outside working hours). -/
def point1 : Norm Consignment Charge :=
  { source := src "čl. 19 tač. a"
    scope := fun c => listA c ∧ 10000 ≤ c.netKg ∧ c.netKg ≤ 25000
    deontic := .duty fun c x => Due c.outsideHours (km 60) x }

/-- Čl. 19 tač. a point 2: "2. od 5 do 10 t 50,00 KM"

Conditions encoded: the lead-in's and tač. a's, a net weight from 5 000 to 10 000 kg, both included. Compliant:
50,00 KM (increased by 30 % outside working hours). -/
def point2 : Norm Consignment Charge :=
  { source := src "čl. 19 tač. a"
    scope := fun c => listA c ∧ 5000 ≤ c.netKg ∧ c.netKg ≤ 10000
    deontic := .duty fun c x => Due c.outsideHours (km 50) x }

/-- Witness: an imported consignment of meat, net 10 tonnes, examined on unloading in a cold store in working
hours. -/
def witness : Consignment :=
  { imported := true, unloadedInColdStore := true, goods := .meatAndOtherAnimalProducts, netKg := 10000,
    outsideHours := false }

/-- Wherever both points govern, they collide: no amount is both 60,00 KM and 50,00 KM, with or without the
surcharge. -/
theorem collide_of {c : Consignment} (h1 : point1.scope c) (h2 : point2.scope c) : Collide point1 point2 c :=
  ⟨Norm.applies_of_no_exceptions rfl h1, Norm.applies_of_no_exceptions rfl h2,
    fun _ h => due_ne (by decide) h⟩

theorem collide : Collide point1 point2 witness :=
  collide_of ⟨⟨rfl, rfl, rfl⟩, by decide⟩ ⟨⟨rfl, rfl, rfl⟩, by decide⟩

/-- The witness in words: an imported consignment of meat, 10 tonnes net, is examined on unloading in a chilling,
freezing and storage establishment in working hours. Its weight is 'od 10 do 25 t', so point 1 of tač. a fixes
60,00 KM; it is 'od 5 do 10 t', so point 2 fixes 50,00 KM. One examination of one consignment carries one charge,
and no amount is both. One article, neither band narrower than the other (20 t falls under point 1 only, 7 t under
point 2 only), no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with netKg := 20000 }) (t₂ := { witness with netKg := 7000 })
    ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2.2 (by decide))
    ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2.1 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The overlap is that one weight: above 10 t only point 1 governs, below it only point 2. -/
theorem overlap_only_at_10t (c : Consignment) (h1 : point1.scope c) (h2 : point2.scope c) : c.netKg = 10000 := by
  have a := h1.2.1
  have b := h2.2.2
  omega

/-- Control: on the exclusive reading of 'do 10 t' in point 2 (below 10 000 kg) the two points never meet. -/
def point2Exclusive : Norm Consignment Charge :=
  { point2 with scope := fun c => listA c ∧ 5000 ≤ c.netKg ∧ c.netKg < 10000 }

theorem no_conflict_on_exclusive_reading : ¬ GenuineConflict point1 point2Exclusive :=
  not_genuine_of_no_collide fun _ ⟨h1, h2, _⟩ => by
    have a := h1.1.2.1
    have b := h2.1.2.2
    omega

end BihLaw.Findings.Bih0642
