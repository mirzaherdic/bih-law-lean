import BihLaw.Defeasible

/-!
# BIH-4262, second formalization (MH-3949)

Written from the claim and the articles alone. The Posavina law on officials' property orders proceedings for a breach to be
started within 30 days of learning of it, at the latest five years after the breach (čl. 22 st. 1). The FBiH misdemeanour law
forbids starting them two or three years after the misdemeanour, by the amount of the prescribed fine (čl. 50).

Times are whole days after the breach. A year is counted in favour of no conflict: 365 days for the cantonal five years, 366 for
the federal periods, so leap days cannot make the collision.

Controls: the cantonal five years as an outer limit that orders nothing, and čl. 21 st. 3 ('u skladu sa Zakonom o prekršajima')
read as bringing in čl. 50. On either reading nothing collides.
-/

namespace BihLaw.Findings.Bih4262CrossCheck

/-- The misdemeanours of čl. 21, by the fine prescribed for each. -/
inductive Breach where
  /-- St. 1 a: late yearly declaration, 1.000 to 2.500 KM. -/
  | lateYearly
  /-- St. 1 b, c, d: no declaration on taking office, on request, after office, 2.000 to 5.000 KM. -/
  | notDeclared
  /-- St. 2: st. 1 a repeated, 3.000 to 6.000 KM. -/
  | repeatedLateYearly
  deriving Repr, DecidableEq

/-- Highest prescribed fine in KM. -/
def Breach.maxFine : Breach → Nat
  | .lateYearly => 2500
  | .notDeclared => 5000
  | .repeatedLateYearly => 6000

/-- An office-holder's breach of the law, of which the Office learns. -/
structure Situation where
  breach : Breach
  /-- The breach has the features of a crime: then čl. 21 st. 4 and čl. 22 st. 2 apply, not the fines. -/
  isCrime : Bool
  /-- Days from the breach to the day the Office learns of it ('od dana saznanja'). -/
  learnedAt : Nat
  /-- Day of the last procedural act that interrupted the limitation, if any (Zakon o prekršajima čl. 52 st. 2). -/
  interruptedAt : Option Nat
  deriving Repr, DecidableEq

/-- What the Office does: nothing, or it starts misdemeanour proceedings (an order or a request, Zakon o prekršajima čl. 53
st. 1) on a day counted from the breach. -/
inductive Conduct where
  | none
  | start (day : Nat)
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 10/26", article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- Čl. 22 st. 1: "Postupak za utvrđivanje odgovornosti zbog kršenja ovog Zakona obvezno se pokreće u roku od 30 dana od dana
saznanja o slučajevima kršenja ovog Zakona, a najkasnije u roku od pet godina od dana kršenja ovog Zakona." The Office starts
them (čl. 6 st. 1, čl. 21 st. 3). -/
def mustStart : Norm Situation Conduct :=
  { source := cantonSource "čl. 22 st. 1"
    scope := fun s => s.isCrime = false ∧ s.learnedAt ≤ 5 * 365
    deontic := .duty fun s c => ∃ d, c = .start d ∧ s.learnedAt ≤ d ∧ d ≤ s.learnedAt + 30 ∧ d ≤ 5 * 365 }

/-- The period of čl. 50: two years for a prescribed fine 'do 3.000,00 KM' (item 1), three for a higher one (item 2). The five
years of item 3 are for taxes, customs, finance, labour, safety at work, environment and concessions; a declaration of property by
an office-holder is in none of these fields. -/
def period (s : Situation) : Nat := if s.breach.maxFine ≤ 3000 then 2 * 366 else 3 * 366

/-- The last day on which proceedings may be started: the period from the breach (čl. 52 st. 1), or from the interruption (st. 2, 3),
but never later than twice the period (st. 3). -/
def lastDay (s : Situation) : Nat :=
  match s.interruptedAt with
  | none => period s
  | some i => min (i + period s) (2 * period s)

/-- Čl. 50: "Prekršajni postupak ne može se pokrenuti ni voditi za: 1) prekršaje za koje je propisana novčana kazna u iznosu do
3.000,00 KM kad prođu dvije godine …; 2) … u iznosu većem od 3.000,00 KM kad prođu tri godine od dana kada je prekršaj izvršen".
Misdemeanours may be laid down by cantonal laws too (čl. 12 st. 1), so the article governs them. -/
def noStartAfterLimitation : Norm Situation Conduct :=
  { source := fbihSource "čl. 50"
    scope := fun s => s.isCrime = false
    deontic := .duty fun s c => ∀ d, c = .start d → d ≤ lastDay s }

/-- Whatever the breach and the interruptions, the two collide once the federal time is over and the cantonal five years are not. -/
theorem collide_of_late (s : Situation) (hc : s.isCrime = false) (h5 : s.learnedAt ≤ 5 * 365) (hl : lastDay s < s.learnedAt) :
    Collide mustStart noStartAfterLimitation s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, h5⟩, Norm.applies_of_no_exceptions rfl hc, ?_⟩
  intro c ⟨⟨d, hd, h1, _⟩, h2⟩
  have := h2 d hd
  omega

/-- An office-holder who took office and filed no declaration (fine 2.000 to 5.000 KM). The Office learns of it four years later;
nothing was done before. -/
def witness : Situation := { breach := .notDeclared, isCrime := false, learnedAt := 1461, interruptedAt := none }

/-- **BIH-4262.** The cantonal law orders the Office to start proceedings within 30 days; the federal law has barred them for a
year. The laws are of two legal orders and neither gives way in words, so no rule settles the pair. -/
theorem conflict : GenuineConflict mustStart noStartAfterLimitation :=
  ⟨witness, collide_of_late witness rfl (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a late yearly declaration found after two and a half years (fine up to 2.500 KM). -/
theorem conflict_late_yearly :
    GenuineConflictAt mustStart noStartAfterLimitation ⟨.lateYearly, false, 913, none⟩ :=
  ⟨collide_of_late _ rfl (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 22 st. 1 as an outer limit that orders nothing. Then doing nothing keeps both. Not taken: 'obvezno se pokreće'. -/
def outerLimitOnly : Norm Situation Conduct :=
  { mustStart with deontic := .duty fun _ c => ∀ d, c = .start d → d ≤ 5 * 365 }

theorem no_conflict_if_outer_limit_only : ¬ GenuineConflict outerLimitOnly noStartAfterLimitation := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h .none ⟨fun _ e => (nomatch e), fun _ e => (nomatch e)⟩

/-- Control: čl. 21 st. 3, "Ured pokreće prekršajni postupak za prekršaje iz ovog članka, u skladu sa Zakonom o prekršajima
Federacije Bosne i Hercegovine", read as taking over čl. 50. The duty to start then ends with the federal time. -/
def mustStartWithinFederalTime : Norm Situation Conduct :=
  { mustStart with
    exceptions := [{ source := cantonSource "čl. 21 st. 3", holds := fun s => lastDay s < s.learnedAt }] }

theorem no_conflict_if_reference_takes_in_limitation :
    ¬ GenuineConflict mustStartWithinFederalTime noStartAfterLimitation := by
  intro ⟨s, ⟨ha, _, h⟩, _⟩
  have hl : ¬ lastDay s < s.learnedAt := ha.2 _ (List.mem_singleton.2 rfl)
  have h5 : s.learnedAt ≤ 5 * 365 := ha.1.2
  refine h (.start s.learnedAt) ⟨⟨s.learnedAt, rfl, Nat.le_refl _, by omega, h5⟩, ?_⟩
  intro d e
  cases e
  omega

/-- On that reading the five years still do something: after an interruption the federal time can outlast them. -/
theorem five_years_not_empty : 5 * 365 < lastDay ⟨.notDeclared, false, 1800, some 1000⟩ := by decide

end BihLaw.Findings.Bih4262CrossCheck
