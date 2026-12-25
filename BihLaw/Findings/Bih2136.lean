import BihLaw.Defeasible

/-!
# BIH-2136: a foreign child's family shut out from the release from kindergarten costs (Kanton Sarajevo social protection law čl. 6, 162 st. 2) vs equal conditions for all children (state framework law on preschool education čl. 3, 6)

Formalized in MH-1576; the twin of BIH-2104.

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, amendments to 13/25 applied in `corpus/`):
* čl. 6: 'Prava po ovom zakonu ne mogu ostvariti osobe koje nisu državljani Bosne i Hercegovine, ukoliko ovim zakonom nije drugačije propisano.' The
  exceptions are čl. 132 st. 3 (child allowance), 148a st. 1 and 156 st. 2 (mothers); none is for čl. 162.
* čl. 7 st. 1: a year of residence ('prebivalište') in the canton, for citizens and foreigners alike. čl. 8: not whoever has 'isto pravo' already.
* čl. 162 st. 2: 'Pravo na oslobađanje troškova boravka djece u predškolskoj ustanovi mogu ostvariti porodice: … djece sa invaliditetom …'

Okvirni zakon o predškolskom odgoju i obrazovanju u BiH (88/07):
* čl. 3: the competent authorities, those of the cantons included, and the institutions 'obavezni su primjenjivati i poštivati principe i norme utvrđene
  ovim zakonom i osigurati odgoj i obrazovanje pod jednakim uvjetima za svu djecu.'
* čl. 6 st. 1: 'Svako dijete ima jednako pravo pristupa i jednake mogućnosti učešća … bez diskriminacije na bilo kojoj osnovi.' St. 2: 'Jednak pristup i
  jednake mogućnosti podrazumijevaju osiguranje jednakih uvjeta i prilika za sve, za početak i nastavak daljnjeg odgoja i obrazovanja.'
* čl. 1 st. 2: 'Principi, ciljevi i standardi utvrđeni ovim zakonom … ne mogu se smanjivati.'
* čl. 44: 'Nadležno tijelo za socijalnu zaštitu, u skladu s odgovarajućim zakonima … kantona …, sufinansira dio troškova za: … c) djecu invalida'.

**The reading the result rests on** (`Reading`), the same as for BIH-2104: equal conditions reach what public authorities bear of the price (`.price`). If
they cover only enrolment and the programme (`.accessOnly`), or if čl. 44 leaves it to the cantons who is helped with the price (`.leftToCantons`), nothing
collides (`no_collision_otherwise`). For the first: čl. 6 st. 2 sets no limit to the conditions; čl. 44 is itself part of the framework law, puts the
price among its matters and names the children by their position, none by citizenship; and čl. 1 st. 2 forbids the cantons to lower the principles.

**A justified difference.** The state Zakon o zabrani diskriminacije čl. 5 tač. e allows measures 'zasnovane na državljanstvu na način predviđen zakonom'
with a legitimate aim and in proportion, and here, unlike in BIH-2104, a law makes the difference. The norm below is the framework law's duty of equal
conditions, which has no such reservation.

**The canton's own preschool law** (čl. 3, 7) says the same, but its čl. 58 has the social ministry share the costs 'saglasno' the social protection law,
and the two laws are of one order and rank. The theorem is about the state law only.
-/

namespace BihLaw.Findings.Bih2136

/-- Two families whose children attend a kindergarten in Kanton Sarajevo. Each field but the last two holds for both. -/
structure TwoFamilies where
  preschoolAge : Bool
  /-- a ground of čl. 162 st. 2, such as a child with a disability -/
  ground : Bool
  /-- a year of residence in the canton before the request (čl. 7 st. 1) -/
  resident : Bool
  /-- no 'isto pravo' under other regulations (čl. 8) -/
  noSameRight : Bool
  /-- both ask to be released from the costs -/
  requested : Bool
  /-- the first child and its parents are citizens of BiH -/
  firstCitizens : Bool
  /-- the second child and its parents are foreign nationals without the citizenship of BiH -/
  secondForeign : Bool
  deriving Repr

/-- Who is released from the costs of the stay. -/
structure Released where
  first : Bool
  second : Bool
  deriving Repr

def cantonLaw : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 6, čl. 162 st. 2" }

def frameworkLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article := "čl. 3, čl. 6 st. 1 i 2" }

/-- What equal conditions reach. -/
inductive Reading where
  /-- also the part of the price public authorities bear -/
  | price
  /-- enrolment and the programme only -/
  | accessOnly
  /-- not the choice of the children helped with the price, which čl. 44 leaves to the cantons -/
  | leftToCantons
  deriving Repr, DecidableEq

/-- Čl. 162 st. 2 with čl. 6, 7 and 8 (quoted above). Conditions: those of the right for both families, the first of citizens, the second of
foreigners. Compliant: the first is released, the second refused. -/
def release : Norm TwoFamilies Released :=
  { source := cantonLaw
    scope := fun s => s.preschoolAge = true ∧ s.ground = true ∧ s.resident = true ∧ s.noSameRight = true ∧ s.requested = true ∧
      s.firstCitizens = true ∧ s.secondForeign = true
    deontic := .duty fun _ c => c.first = true ∧ c.second = false }

/-- Framework law čl. 3 and čl. 6 (quoted above). Conditions: children of preschool age; none of citizenship. Compliant, on `.price`: two families
otherwise in the same position are treated alike in the price. On the other readings the duty says nothing about it. The norm speaks of two families in
the same position, so it takes `ground` to hold for both. -/
def equalConditions (r : Reading) : Norm TwoFamilies Released :=
  { source := frameworkLaw
    scope := fun s => s.preschoolAge = true
    deontic := .duty fun _ c => r = .price → c.first = c.second }

/-- Two children with the same disability. The second child and its parents are foreigners with permanent residence, over a year in the canton. -/
def witness : TwoFamilies := ⟨true, true, true, true, true, true, true⟩

theorem collide : Collide release (equalConditions .price) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c h
  have h3 : c.first = c.second := h.2 rfl
  exact Bool.noConfusion (h.1.1.symm.trans (h3.trans h.1.2))

/-- The witness in words: the canton owes the release to the family of citizens and must refuse it to the foreign family, whose child has the same
disability. The state law has the canton secure education under equal conditions for all children. Two legal orders, neither norm yields. -/
theorem conflict : GenuineConflict release (equalConditions .price) :=
  ⟨witness, collide, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other readings: nothing collides. -/
theorem no_collision_otherwise (r : Reading) (hr : r ≠ .price) (s : TwoFamilies) : ¬ Collide release (equalConditions r) s :=
  fun h => h.2.2 ⟨true, false⟩ ⟨⟨rfl, rfl⟩, fun h' => absurd h' hr⟩

/-- Control: a canton that released both, or neither, would treat them alike. -/
theorem equal_if_same (s : TwoFamilies) (b : Bool) : ∃ f, (equalConditions .price).deontic = .duty f ∧ f s ⟨b, b⟩ :=
  ⟨_, rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih2136
