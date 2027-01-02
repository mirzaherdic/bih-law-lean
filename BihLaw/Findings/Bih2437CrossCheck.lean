import BihLaw.Defeasible

/-!
# BIH-2437, cross-check (MH-2276)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Read: Zakon o prostornom uređenju of Srednjobosanski kanton, čl. 88–95, 112–120;
Zakon o građevinskom zemljištu FBiH (67/05), čl. 63, 73–75 as they stood before the judgment U-64/17, and čl. 1–10, 62–97.

**Claim.** Who lays down how the fee for the use of building land is paid in an area important for the Canton: the
Government of the Canton, or the municipal council.

## Readings

* *One fee.* Cantonal čl. 92 st. 1 speaks of the 'naknade za korištenje građevinskog zemljišta (rente)' 'u skladu s važećim
  Zakonom o građevinskom zemljištu Federacije'; st. 6 calls it 'naknade za upotrebu građevinskog zemljišta'. Both are the
  fee of federal čl. 73.
* *'A za područja značajna za Kanton – Vlada Kantona'* sets the Government against the council ('utvrđuje općinsko vijeće,
  a …'): in those areas the Government decides in the council's place. If both could decide, two equal regulations would
  honour both laws (`no_collision_if_both_may_set`).
* *The reference of st. 1.* If 'u skladu s važećim Zakonom o građevinskom zemljištu' also governs who sets the manner of
  payment, the council keeps the fee for use and the Government only the fee for development and the fee for benefits; st. 6
  would keep a field of its own (`no_collision_if_reference`, `reference_leaves_field`). Against it: the words stand in
  another paragraph, on where the money comes from, and st. 6 names the fee for use expressly. So the theorem reads the
  reference as one on the sources of the money; an inference, not a clause, with the other reading as a control.
* *'Uvjeti' and 'rokovi'.* Both articles name the manner of payment ('način'); the collision rests on that word alone.
* *Area.* 'Područja značajna za Kanton' is taken in the sense of the law's own plans (čl. 17 st. 1 tač. d: the spatial plan
  of an area with special features, 'za područja od značaja za Kanton'), so a fact the plan shows.
* *Time.* Čl. 73 fell with the judgment U-64/17 (94/18 of 23. 11. 2018).
-/

namespace BihLaw.Findings.Bih2437CrossCheck

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

inductive Naknada where
  | uredjenje
  | koristenje
  | pogodnost
  deriving DecidableEq, Repr

/-- A fee on building land whose manner of payment has to be laid down. -/
structure Slucaj where
  /-- Day, `YYYYMMDD`. -/
  dan : Nat
  naknada : Naknada
  /-- The land is building land in an urban area (heading of the cantonal chapter; federal čl. 2, 73). -/
  gradjevinsko : Bool
  /-- The area is one of importance for the Canton (cantonal čl. 92 st. 6, 17 st. 1 tač. d). -/
  znacajnoZaKanton : Bool
  /-- The council's decision introduces the duty to pay the fee for use there (federal čl. 73 st. 1). -/
  uvedena : Bool

/-- The manner of payment each body lays down for this fee (numbered), if it lays one down. -/
structure Uredjenje where
  vijece : Option Nat
  vlada : Option Nat

/-- Cantonal čl. 92 st. 6: "Način i uvjete plaćanja troškova uređenja i opremanja građevinskog zemljišta, naknade za upotrebu
građevinskog zemljišta i naknade za pogodnost korištenja građevinskog zemljišta utvrđuje općinsko vijeće, a za područja
značajna za Kanton – Vlada Kantona svojim propisom." The law was published in September 2014 (issue without a day) and is in
force from the eighth day after; the scope starts on 1. 11. 2014, after the last possible day. -/
def vladaUtvrdjuje : Norm Slucaj Uredjenje :=
  { source := sbk "čl. 92 st. 1, 6",
    scope := fun s => 20141101 ≤ s.dan ∧ s.gradjevinsko = true ∧ s.znacajnoZaKanton = true,
    deontic := .duty fun _ u => u.vlada.isSome = true ∧ u.vijece = none }

/-- Federal čl. 73 st. 3: "Odlukom iz stava 1. ovog člana određuju se i način i rokovi plaćanja naknade za korišćenje
gradskog građevinskog zemljišta."; st. 1: "Odlukom općinskog vijeća kojom se uvodi obaveza plaćanja naknade za korišćenje
gradskog građevinskog zemljišta (renta) …" -/
def vijeceOdredjuje : Norm Slucaj Uredjenje :=
  { source := fed "čl. 73 st. 1, 3",
    enacted := 20030516,
    scope := fun s => 20051130 ≤ s.dan ∧ s.dan < 20181123 ∧ s.naknada = .koristenje ∧ s.gradjevinsko = true ∧
      s.uvedena = true,
    deontic := .duty fun _ u => u.vijece.isSome = true }

def witness : Slucaj :=
  { dan := 20170601, naknada := .koristenje, gradjevinsko := true, znacajnoZaKanton := true, uvedena := true }

/-- In June 2017 a municipality of the canton introduces the fee for use, also for an area the canton's plan treats as
important for the Canton. The federal law has the council's decision lay down how it is paid; the cantonal law takes that
from the council for such an area and gives it to the Government. -/
theorem conflict : GenuineConflict vladaUtvrdjuje vijeceOdredjuje := by
  refine ⟨witness, ⟨⟨by simp [vladaUtvrdjuje, witness], by simp [vladaUtvrdjuje]⟩,
    ⟨by simp [vijeceOdredjuje, witness], by simp [vijeceOdredjuje]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [vladaUtvrdjuje, vijeceOdredjuje, sbk, fed]) (fun h => h) (fun h => h)⟩
  intro u ⟨h1, h2⟩
  simp [h1.2] at h2

/-! ## Controls: the readings not followed -/

/-- The cantonal norm if it does not shut the council out, only asks that the two regulations agree. -/
def vladaTakodjer : Norm Slucaj Uredjenje :=
  { vladaUtvrdjuje with deontic := .duty fun _ u => u.vlada.isSome = true ∧ (u.vijece = none ∨ u.vijece = u.vlada) }

theorem no_collision_if_both_may_set (s : Slucaj) : ¬ Collide vladaTakodjer vijeceOdredjuje s := by
  intro ⟨_, _, h⟩
  exact h ⟨some 1, some 1⟩ ⟨⟨rfl, Or.inr rfl⟩, rfl⟩

/-- The cantonal norm if st. 1 leaves the fee for use to the federal law. -/
def vladaUzUpucivanje : Norm Slucaj Uredjenje :=
  { vladaUtvrdjuje with exceptions := [{ source := sbk "čl. 92 st. 1", holds := vijeceOdredjuje.applies }] }

theorem no_collision_if_reference (s : Slucaj) : ¬ Collide vladaUzUpucivanje vijeceOdredjuje s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_cons_self ..) hb

/-- Under that reading st. 6 still gives the Government the fee for development. -/
theorem reference_leaves_field : vladaUzUpucivanje.applies { witness with naknada := .uredjenje } :=
  ⟨by simp [vladaUzUpucivanje, vladaUtvrdjuje, witness],
   by simp [vladaUzUpucivanje, vijeceOdredjuje, Norm.applies, witness]⟩

theorem no_collision_after_judgment (s : Slucaj) (h : 20181123 ≤ s.dan) :
    ¬ Collide vladaUtvrdjuje vijeceOdredjuje s := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2.1 (Nat.not_lt.2 h)

end BihLaw.Findings.Bih2437CrossCheck
