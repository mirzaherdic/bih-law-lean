import BihLaw.Defeasible

/-!
# BIH-3277, cross-check (MH-2413): founding of the municipal courts in the Posavina canton

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Situation: a court of first or second instance that exists for an area of the Federation. Conduct: the legal act by which it is founded. A court is founded
once, by one act, so the conduct is that act (`FoundedBy`). The Federation's constitution leaves the question open: 'Općinski sudovi se osnivaju
zakonom' (čl. VI.7 tač. 2) does not say whose law; čl. V.11 only says that cantons have courts.

No clause settles the pair. Čl. 80 st. 2 of the courts law ('U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj
Zakon') speaks of other laws, not of a cantonal constitution, and st. 4 orders the cantonal legislatures to align 'svoje zakone i druge propise': an order to
lawmakers. Čl. V.4 of the Federation's constitution binds the cantonal constitutions to that constitution, not to the Federation's laws.

Čl. 48 of the canton's constitution ('Sudovi se osnivaju zakonom') names no legislator and stands under the heading of the canton's judiciary. Čl. 70 st. 1 is
special for the municipal courts and names the canton's law, so čl. 48 does not widen it.
-/

namespace BihLaw.Findings.Bih3277CrossCheck

/-- The courts of čl. 1 of the courts law. -/
inductive Kind where
  | municipal
  | cantonal
  | supreme
  deriving Repr, DecidableEq

structure Court where
  kind : Kind
  /-- The court's area lies in the Posavina canton. -/
  inCanton : Bool
  /-- The canton has transferred the founding of courts to the federal authorities by a law of its own (čl. 17 of its constitution). -/
  transferred : Bool
  deriving Repr

/-- The act that founds the court. -/
inductive FoundedBy where
  /-- 'zakon Županije' -/
  | cantonalLaw
  /-- the Federation's Zakon o sudovima -/
  | courtsLaw
  | other
  deriving Repr, DecidableEq

def constitution (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution, act := "Ustav Županije Posavske"
    gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)"
    article := article }

def courtsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := article }

/-- Čl. 70 st. 1: 'Općinski sudovi osnivaju se zakonom Županije.'
Condition encoded: a municipal court of this canton.
Exception: čl. 17, 'Županija može, sukladno Ustavu Federacije, zakonom prenijeti dio svojih ovlasti … na federalnu vlast'. Whether it reaches the founding of
courts is not said; it is written as an exception in favour of the courts law. No such law of the canton is in `corpus/`. -/
def byCantonalLaw : Norm Court FoundedBy :=
  { source := constitution "čl. 70 st. 1"
    enacted := 19960410
    scope := fun s => s.kind = .municipal ∧ s.inCanton = true
    exceptions := [{ source := constitution "čl. 17", holds := fun s => s.transferred = true }]
    deontic := .duty fun _ c => c = .cantonalLaw }

/-- Čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.' The courts are those of čl. 1: municipal, cantonal and the Supreme Court, so the rule holds for every
`Court`. Čl. 22 st. 2 names the municipal court of the canton: 'Općinski sud u Posavskom kantonu je Općinski sud u Orašju'. In force since 12. 7. 2005 (čl. 81). -/
def byCourtsLaw : Norm Court FoundedBy :=
  { source := courtsLaw "čl. 4, čl. 22 st. 2"
    enacted := 20050712
    scope := fun _ => True
    deontic := .duty fun _ c => c = .courtsLaw }

theorem unsettled : ¬ Settled byCantonalLaw byCourtsLaw ∧ ¬ Settled byCourtsLaw byCantonalLaw :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every court the canton's rule covers is a case of the collision, unless the canton gave the matter to the Federation. -/
theorem genuine_at (s : Court) (h : byCantonalLaw.scope s) (ht : s.transferred = false) :
    GenuineConflictAt byCantonalLaw byCourtsLaw s := by
  refine ⟨⟨⟨h, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ hc => FoundedBy.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled⟩
  intro e he hh
  simp only [byCantonalLaw, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (ht.symm.trans hh)

/-- The Općinski sud u Orašju (čl. 22 st. 2). -/
def municipalCourt : Court := { kind := .municipal, inCanton := true, transferred := false }

/-- **The conflict.** The municipal court in Orašje is to be founded by a law of the canton (čl. 70 st. 1) and is founded by the courts law (čl. 4, 22 st. 2). -/
theorem conflict : GenuineConflict byCantonalLaw byCourtsLaw :=
  ⟨municipalCourt, genuine_at _ ⟨rfl, rfl⟩ rfl⟩

/-- Control: the cantonal court is outside čl. 70 st. 1. Čl. 48 asks only for a law, not for a law of the canton. -/
theorem cantonal_court_not_covered (s : Court) (h : s.kind = .cantonal) : ¬ byCantonalLaw.applies s :=
  fun ha => Kind.noConfusion (h.symm.trans ha.1.1)

/-- Control: where the canton has transferred the matter, its rule asks for nothing and nothing collides. -/
theorem no_collision_if_transferred (s : Court) (h : s.transferred = true) : ¬ Collide byCantonalLaw byCourtsLaw s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The two rules if a court could be founded by both laws together. Conduct: whether a cantonal law founds it, whether the courts law does. -/
def byCantonalLawToo : Norm Court (Bool × Bool) := { byCantonalLaw with deontic := .duty fun _ c => c.1 = true }

def byCourtsLawToo : Norm Court (Bool × Bool) := { byCourtsLaw with deontic := .duty fun _ c => c.2 = true }

/-- Control, the reading not taken: a cantonal law that repeats the courts law would then honour both. Čl. 4 leaves no room for it: the courts law founds and
abolishes the courts, so the cantonal law would found nothing. -/
theorem no_collision_if_two_acts (s : Court) : ¬ Collide byCantonalLawToo byCourtsLawToo s :=
  fun hc => hc.2.2 (true, true) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3277CrossCheck
