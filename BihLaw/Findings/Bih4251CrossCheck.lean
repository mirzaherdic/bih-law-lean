import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4251, cross-check (MH-3948)

Second formalization, written without reading `BihLaw.Findings.Bih4251` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal law** (Službene novine Kantona Sarajevo 18/19, 12/22):

* čl. 22 st. 1: "Postupak za primjenu sankcija koji se odnosi na kršenje ovog zakona obavezno se pokreće u roku od 30 dana od
  dana saznanja o slučajevima kršenja ovog zakona, a najkasnije u roku od pet godina od dana kršenja ovog zakona."
* čl. 21 st. 1: fines of 1.000 to 3.000 KM for not declaring; st. 2: 3.000 to 6.000 KM for a repeated breach of the yearly
  declaration; st. 3: "Ured pokreće prekršajni postupak za prekršaje iz ovog člana, u skladu sa Zakonom o prekršajima".

**Federal law.** Zakon o prekršajima čl. 50: "Prekršajni postupak ne može se pokrenuti ni voditi za: 1) prekršaje za koje je
propisana novčana kazna u iznosu do 3.000,00 KM kad prođu dvije godine …; 2) … u iznosu većem od 3.000,00 KM kad prođu tri godine
od dana kada je prekršaj izvršen, ako ovim zakonom nije drugačije propisano; 3) prekršaje u oblasti poreza, carina, finansija,
rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina". Čl. 52 st. 2, 3: an act of the body or the court to
prosecute interrupts the time, which ends at the latest after twice as long. Čl. 113 st. 2: this law applies where another law in
the Federation is contrary to it.

*Readings.*

* "Obavezno se pokreće" is an order to start, and "najkasnije" its outer end. `no_collision_if_outer_limit_only` is the reading on
  which the five years order nothing.
* Čl. 21 st. 3 sends to the Zakon o prekršajima for starting proceedings. It names no limitation, and čl. 22, headed
  "Zastarijevanje", has a rule of its own. Read as bringing in čl. 50, it takes the
  misdemeanours barred there out of čl. 22, and nothing collides: `no_collision_if_reference`.
* Declaring property is no matter of "finansije" in tač. 3: it serves the integrity of public office (čl. 3). If it were one, the
  two periods would be equal: `no_collision_if_finance`.
* A breach not known before has had no act of prosecution, so čl. 52 does not help; it is an exception here.
* Čl. 20a (false data, prison) is a criminal offence and outside čl. 50.

*After the comparison with the first module (MH-3948).* The blind version (the commit before) said that čl. 21 st. 3, read as bringing
in čl. 50, leaves nothing of čl. 22 st. 1. That is too strong: the 30 days stay, and since 12/22 the five years also fit the offence of
čl. 20a. So no words decide whether the reference reaches limitation, and the finding stays a candidate. No definition or proof was changed.
-/

namespace BihLaw.Findings.Bih4251CrossCheck

open BihLaw

inductive Conduct where
  | start
  | doNotStart
  deriving Repr, DecidableEq

/-- The Office learns of a breach and decides within the 30 days whether to start proceedings. -/
structure Situation where
  /-- a misdemeanour of čl. 21 of the cantonal law -/
  misdemeanour : Bool
  /-- the Office knows of the breach, and the 30 days run -/
  knownWithin30Days : Bool
  /-- the highest fine laid down for it, in KM -/
  highestFine : Nat
  /-- full years since the breach, during the whole of the 30 days -/
  yearsPassed : Nat
  /-- "u oblasti poreza, carina, finansija, rada, …" (čl. 50 tač. 3) -/
  specialField : Bool
  /-- earlier acts of prosecution interrupted the time and it has not run out again (čl. 52) -/
  interruptedStillOpen : Bool
  deriving Repr, DecidableEq

def lawKS (gazette article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := gazette, article := article }

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- "obavezno se pokreće u roku od 30 dana od dana saznanja …, a najkasnije u roku od pet godina od dana kršenja". -/
def mustStart : Norm Situation Conduct :=
  { source := lawKS "Službene novine Kantona Sarajevo 18/19, 12/22" "čl. 22 st. 1",
    enacted := 20190511,
    scope := fun s => s.misdemeanour = true ∧ s.knownWithin30Days = true ∧ s.yearsPassed < 5,
    deontic := .duty fun _ c => c = .start }

/-- Čl. 50: the years after which proceedings may not be started. -/
def limitation (s : Situation) : Nat :=
  if s.specialField = true then 5 else if s.highestFine ≤ 3000 then 2 else 3

/-- Čl. 52 st. 2 and 3. -/
def interruption : Exception Situation :=
  { source := zp "čl. 52 st. 2, 3", holds := fun s => s.interruptedStillOpen = true }

/-- "Prekršajni postupak ne može se pokrenuti ni voditi …"; čl. 113 st. 2 gives this law priority over contrary laws. -/
def mayNotStart : Norm Situation Conduct :=
  { source := zp "čl. 50 tač. 1, 2, čl. 113 st. 2",
    enacted := 20140814,
    scope := fun s => s.misdemeanour = true ∧ limitation s ≤ s.yearsPassed,
    exceptions := [interruption],
    overrides := fun src => src.rank = .law,
    deontic := .duty fun _ c => c = .doNotStart }

theorem collide_of (s : Situation) (hm : s.misdemeanour = true) (hk : s.knownWithin30Days = true)
    (h5 : s.yearsPassed < 5) (hl : limitation s ≤ s.yearsPassed) (hi : s.interruptedStillOpen = false) :
    Collide mustStart mayNotStart s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hk, h5⟩, ⟨⟨hm, hl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [mayNotStart, List.mem_singleton] at he
    subst he
    simp [interruption, hi]
  · intro c ⟨h1, h2⟩
    have h1' : c = Conduct.start := h1
    have h2' : c = Conduct.doNotStart := h2
    rw [h1'] at h2'
    cases h2'

theorem unsettled : ¬ Settled mustStart mayNotStart ∧ ¬ Settled mayNotStart mustStart :=
  unsettled_of_order_ne (by simp [mustStart, mayNotStart, lawKS, zp]) (fun h => h) (fun h => h)

/-- An office-holder did not declare property on taking office; the Office learns of it after two full years. -/
def witness : Situation :=
  { misdemeanour := true, knownWithin30Days := true, highestFine := 3000, yearsPassed := 2,
    specialField := false, interruptedStillOpen := false }

/-- A repeated breach of the yearly declaration (čl. 21 st. 2, to 6.000 KM), found after three full years. -/
def witnessRepeated : Situation := { witness with highestFine := 6000, yearsPassed := 3 }

/-- The witness: the Office learns in the third year after the breach that an official did not declare property on taking office
(1.000 to 3.000 KM). Čl. 22 st. 1 has it start proceedings within 30 days, since five years have not passed; čl. 50 tač. 1 of the
federal law forbids starting them, since two years have. Nothing had interrupted the time. -/
theorem conflict : GenuineConflict mustStart mayNotStart :=
  ⟨witness, collide_of witness rfl rfl (by decide) (by decide) rfl, unsettled⟩

theorem collide_repeated : Collide mustStart mayNotStart witnessRepeated :=
  collide_of witnessRepeated rfl rfl (by decide) (by decide) rfl

/-- Control: čl. 22 st. 1 as an outer limit only, which orders nothing. -/
def outerLimitOnly : Norm Situation Conduct :=
  { mustStart with deontic := .duty fun s c => 5 ≤ s.yearsPassed → c = .doNotStart }

theorem no_collision_if_outer_limit_only (s : Situation) : ¬ Collide outerLimitOnly mayNotStart s :=
  fun h => h.2.2 .doNotStart ⟨fun _ => rfl, rfl⟩

/-- Control: čl. 21 st. 3 read as bringing in čl. 50, as an exception of čl. 22 st. 1. -/
def mustStartWithReference : Norm Situation Conduct :=
  { mustStart with
    exceptions := [{ source := lawKS "Službene novine Kantona Sarajevo 18/19, 12/22" "čl. 21 st. 3",
                     holds := fun s => mayNotStart.applies s }] }

theorem no_collision_if_reference (s : Situation) : ¬ Collide mustStartWithReference mayNotStart s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1

/-- Control: if declaring property belonged to the fields of čl. 50 tač. 3. -/
theorem no_collision_if_finance (s : Situation) (hf : s.specialField = true) :
    ¬ Collide mustStart mayNotStart s := by
  intro h
  have h1 : s.yearsPassed < 5 := h.1.1.2.2
  have h2 : limitation s ≤ s.yearsPassed := h.2.1.1.2
  simp [limitation, hf] at h2
  omega

end BihLaw.Findings.Bih4251CrossCheck
