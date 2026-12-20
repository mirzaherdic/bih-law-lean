import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0637, cross-check (MH-723)

Second formalization, written without reading `BihLaw.Findings.Bih0637` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine/`
(Službene novine Federacije BiH 51/11 with the amending rulebooks 55/12, 5/16 and 62/21 applied; no official
consolidated text; none of the amendments touches čl. 1, 2, 3, 4 or 11). In force the day after publication,
11. 8. 2011 (čl. 34).

**The act.** A rulebook of the Federal Minister of Agriculture, Water Management and Forestry:

* čl. 1: it sets "visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji
  Federacije Bosne i Hercegovine …"; čl. 3: charges are paid for the examinations and controls prescribed by
  the acts it names.
* čl. 2: "obrtnička - zanatski objekat: objekat u kojem se zakolje do 10 životinja dnevno odnosno do 1000
  komada peradi na sat ili se zaprimi sirovog mlijeka do 1000 litara dnevno."
* čl. 11 st. 1: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu i preradu mlijeka plaća
  se naknada po litri zaprimljenog sirovog mlijeka u toku dana i to: 1. do 10.000 litara 0,004 KM 2. od 10.000
  do 50.000 litara 0,0015 KM 3. Preko 50.000 litara 0,0009 KM".
* čl. 11 st. 2: "U objektima iz stava 1. ovog člana manjeg kapaciteta (obrtničko-zanatski objekti) se plaća
  naknada u visini 10,00 KM za prvu zaprimljenu količinu mlijeka u sedmici, a za svaku narednu naknada
  propisana u stavu 1. ovog člana." Modelled as an exception to both points (`craftFirstOfWeek`): the first
  quantity of the week in a craft establishment.
* čl. 4 st. 1 (+30 % outside working hours), čl. 4 st. 2 (transport costs added) and čl. 21 st. 2 (−90 % in
  an establishment registered for export with HACCP or ISO standards applied; it names čl. 11) change the
  charge whichever point fixes it, alike for both points (`adjusted_rates_differ`). No other provision carves
  a case out of čl. 11 st. 1 or orders its points (read: čl. 1 to 34).

**The collision (class reading).** An establishment working and processing milk that receives exactly
10.000 litres of raw milk in a day, not a craft establishment (it receives more than 1.000 litres a day).
Point 1 ("do 10.000 litara") fixes the charge at 0,004 KM per litre, point 2 ("od 10.000 do 50.000 litara")
at 0,0015 KM; both classes take 10.000 litres, and one rate cannot be both (`conflict`). Point 3 ("Preko
50.000") is exclusive and meets no other point.

**Priority.** One act and paragraph, so *posterior* does not apply; the classes cross (5.000 litres only under
point 1, 20.000 only under point 2), so *specialis* does not; no clause orders the points. Genuine
(`unsettled_within_act_of_incomparable`).

**Readings.**

* "do x" and "od x" are read inclusive. The paragraph shows it itself: point 3 starts "Preko 50.000", so
  point 2's "do 50.000" includes 50.000, and point 1's "do 10.000", read the same way, includes 10.000; so do
  čl. 5 st. 1 tač. 5 ("do 2000 komada" / "od 2001") and čl. 10 tač. 1 ("do 1.000 kg" / "od 1.001 kg").
* **Class against graduated reading.** On the *class* reading the day's whole intake falls into one class,
  which fixes the rate for every litre of it; this module proves the conflict on that reading (`conflict`).
  The text also bears a *graduated* reading: the first 10.000 litres of a day at 0,004 KM, the litres between
  10.000 and 50.000 at 0,0015 KM, and those above 50.000 at 0,0009 KM. Over a continuous quantity the
  graduated points charge disjoint parts of the intake and nothing collides (`graduated_parts_split`,
  `graduated_part2_at_10000l`). Written blind, this module left that reading open. *Added after the
  comparison (MH-723):* the charge is "po litri", per litre received, so a graduated reading charges the day's
  litres one by one. With both ends inclusive, the 10.000th litre is "do 10.000 litara" and "od 10.000 do
  50.000 litara" alike, and it collides there too (`graduated_litre_collide`), as the first module says. Only
  the exclusive reading of "do" removes the collision, and point 3's "Preko 50.000" excludes it (above).
* The measure is the litres of raw milk received in the day ("zaprimljenog sirovog mlijeka u toku dana");
  the conduct is the rate charged per litre, in ten-thousandths of a KM (0,004 KM is 40, 0,0015 KM is 15),
  the unit in which both printed rates are whole.
* "obradu i preradu" is encoded as worded (both). The witness does both.
-/

namespace BihLaw.Findings.Bih0637CrossCheck

open BihLaw BihLaw.Patterns

/-- An establishment and one day's intake of raw milk. -/
structure Situation where
  /-- on the territory of the Federation (čl. 1) -/
  inFederation : Bool
  /-- the examination and control is one prescribed by the acts named in čl. 3 -/
  prescribed : Bool
  /-- an examination and control in the establishment is carried out (čl. 11 st. 1) -/
  controlInEstablishment : Bool
  /-- milk is worked ("obradu") in the establishment -/
  milkWorked : Bool
  /-- milk is processed ("preradu") in the establishment -/
  milkProcessed : Bool
  /-- litres of raw milk received in the day -/
  litres : Nat
  /-- the establishment is one of smaller capacity, a craft establishment (čl. 11 st. 2, čl. 2) -/
  craft : Bool
  /-- the day's intake is the first quantity of milk received in the week (čl. 11 st. 2) -/
  firstOfWeek : Bool
  deriving Repr, DecidableEq

/-- The rate charged per litre, in ten-thousandths of a KM. -/
structure Rate where
  val : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The conditions of čl. 11 st. 1 other than the class, with čl. 1 and čl. 3: a prescribed examination and
control in an establishment for working and processing milk, in the Federation. -/
def covered (s : Situation) : Bool :=
  s.inFederation && s.prescribed && s.controlInEstablishment && s.milkWorked && s.milkProcessed

/-- čl. 11 st. 2: in a craft establishment the first quantity of milk received in the week is charged
10,00 KM, not the rate of st. 1 ("a za svaku narednu naknada propisana u stavu 1."). -/
def craftFirstOfWeek : Exception Situation :=
  { source := src "čl. 11 st. 2", holds := fun s => s.craft = true ∧ s.firstOfWeek = true }

/-- čl. 11 st. 1 tač. 1: "plaća se naknada po litri zaprimljenog sirovog mlijeka u toku dana i to: 1. do
10.000 litara 0,004 KM". Condition: `covered`, and a day's intake up to 10.000 litres (inclusive); exception:
st. 2. Outcome: 0,004 KM per litre. -/
def point1 : Norm Situation Rate :=
  { source := src "čl. 11 st. 1 tač. 1", enacted := 20110811,
    scope := fun s => covered s = true ∧ s.litres ≤ 10000,
    exceptions := [craftFirstOfWeek],
    deontic := .duty fun _ c => c = ⟨40⟩ }

/-- čl. 11 st. 1 tač. 2: "2. od 10.000 do 50.000 litara 0,0015 KM". Condition: `covered`, and a day's
intake from 10.000 to 50.000 litres (both inclusive); exception: st. 2. Outcome: 0,0015 KM per litre. -/
def point2 : Norm Situation Rate :=
  { source := src "čl. 11 st. 1 tač. 2", enacted := 20110811,
    scope := fun s => covered s = true ∧ 10000 ≤ s.litres ∧ s.litres ≤ 50000,
    exceptions := [craftFirstOfWeek],
    deontic := .duty fun _ c => c = ⟨15⟩ }

/-- An establishment working and processing milk in the Federation, not a craft one, receiving `l` litres
on a day that is not its first intake of the week. -/
def day (l : Nat) : Situation :=
  { inFederation := true, prescribed := true, controlInEstablishment := true, milkWorked := true,
    milkProcessed := true, litres := l, craft := false, firstOfWeek := false }

/-- The witness: a day of exactly 10.000 litres. -/
def witness : Situation := day 10000

theorem not_defeated (l : Nat) : ∀ e ∈ [craftFirstOfWeek], ¬ e.holds (day l) := by
  intro e he h
  simp only [List.mem_singleton] at he
  subst he
  have hc : (day l).craft = true := h.1
  simp [day] at hc

theorem collide : Collide point1 point2 witness :=
  ⟨⟨⟨rfl, by decide⟩, not_defeated 10000⟩, ⟨⟨rfl, by decide, by decide⟩, not_defeated 10000⟩,
    fun c h => absurd (h.1.symm.trans h.2) (by decide)⟩

/-- An establishment working and processing milk in the Federation, not a craft one, that receives exactly
10.000 litres of raw milk in a day: point 1 ("do 10.000 litara") fixes 0,004 KM per litre, point 2 ("od
10.000 do 50.000 litara") 0,0015 KM. Same act, classes that cross, no clause ordering them: genuine, on the
class reading. -/
theorem conflict : GenuineConflict point1 point2 :=
  genuine_of_one_act collide rfl
    (t₁ := day 5000) (t₂ := day 20000)
    ⟨rfl, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the first intake of the week in a craft establishment is defeated by st. 2 in both points. -/
theorem craft_first_defeated (s : Situation) (hc : s.craft = true) (hf : s.firstOfWeek = true) :
    ¬ point1.applies s ∧ ¬ point2.applies s :=
  ⟨fun h => h.2 craftFirstOfWeek (List.mem_singleton.mpr rfl) ⟨hc, hf⟩,
   fun h => h.2 craftFirstOfWeek (List.mem_singleton.mpr rfl) ⟨hc, hf⟩⟩

/-- Control: below 10.000 litres only point 1 applies. -/
theorem no_collide_below (s : Situation) (h : s.litres < 10000) : ¬ Collide point1 point2 s := by
  intro hc
  have hb : 10000 ≤ s.litres := hc.2.1.1.2.1
  omega

/-- čl. 4 st. 1 and čl. 21 st. 2 multiply the charge by the same factor whichever point fixes it: scaled
alike, the two rates stay different. -/
theorem adjusted_rates_differ (p : Nat) (hp : 0 < p) : 40 * p ≠ 15 * p := by omega

/-! ### The graduated reading (control)

Read as graduated bands over a continuous quantity, point 1 charges the part of the day's intake up to
10.000 litres and point 2 the part between 10.000 and 50.000 litres. The act charges per litre instead
(below). -/

/-- The part of a day's intake point 1 charges on the graduated reading. -/
def gradPart1 (l : Nat) : Nat := min l 10000

/-- The part point 2 charges on the graduated reading. -/
def gradPart2 (l : Nat) : Nat := min l 50000 - min l 10000

/-- On the graduated reading the two parts split the intake up to 50.000 litres: every litre is charged
once. -/
theorem graduated_parts_split (l : Nat) : gradPart1 l + gradPart2 l = min l 50000 := by
  unfold gradPart1 gradPart2
  omega

/-- … and on a day of exactly 10.000 litres point 2 charges nothing: no collision on that reading. -/
theorem graduated_part2_at_10000l : gradPart2 10000 = 0 := by decide

/-! ### The graduated reading counted in litres (added after the comparison, MH-723) -/

/-- One litre of a day's intake: the `index`-th, counted from 1. -/
structure Litre where
  day : Situation
  index : Nat
  deriving Repr, DecidableEq

/-- čl. 11 st. 1 tač. 1, graduated: the litres up to the 10.000th are charged 0,004 KM each. -/
def gradPoint1 : Norm Litre Rate :=
  { source := src "čl. 11 st. 1 tač. 1", enacted := 20110811,
    scope := fun l => covered l.day = true ∧ 1 ≤ l.index ∧ l.index ≤ l.day.litres ∧ l.index ≤ 10000,
    deontic := .duty fun _ c => c = ⟨40⟩ }

/-- čl. 11 st. 1 tač. 2, graduated: the litres from the 10.000th to the 50.000th are charged 0,0015 KM each. -/
def gradPoint2 : Norm Litre Rate :=
  { source := src "čl. 11 st. 1 tač. 2", enacted := 20110811,
    scope := fun l => covered l.day = true ∧ 1 ≤ l.index ∧ l.index ≤ l.day.litres ∧
      10000 ≤ l.index ∧ l.index ≤ 50000,
    deontic := .duty fun _ c => c = ⟨15⟩ }

/-- On a day of exactly 10.000 litres, the 10.000th litre is charged 0,004 KM under point 1 and 0,0015 KM
under point 2: the graduated reading counted in litres collides too. -/
theorem graduated_litre_collide : Collide gradPoint1 gradPoint2 ⟨day 10000, 10000⟩ :=
  ⟨⟨⟨rfl, by decide, by decide, by decide⟩, fun e he => by cases he⟩,
   ⟨⟨rfl, by decide, by decide, by decide, by decide⟩, fun e he => by cases he⟩,
   fun c h => absurd (h.1.symm.trans h.2) (by decide)⟩

end BihLaw.Findings.Bih0637CrossCheck
